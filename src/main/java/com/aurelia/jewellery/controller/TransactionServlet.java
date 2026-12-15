package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.PaymentPlan;
import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.model.Transaction;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.PaymentPlanService;
import com.aurelia.jewellery.service.SettingsService;
import com.aurelia.jewellery.service.TransactionService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ReportExportUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/transactions")
public class TransactionServlet extends HttpServlet {

    private final TransactionService transactionService = new TransactionService();
    private final PaymentPlanService planService = new PaymentPlanService();
    private final SettingsService settingsService = new SettingsService();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> {
                    List<PaymentPlan> openPlans = planService.getOpenPlans();
                    req.setAttribute("openPlans", openPlans);
                    req.setAttribute("openPlansJson", gson.toJson(openPlans));
                    req.setAttribute("today", LocalDate.now().toString());
                    if (!ValidationUtil.isBlank(req.getParameter("planId"))) {
                        req.setAttribute("preselectedPlanId", Integer.parseInt(req.getParameter("planId")));
                    }
                    req.getRequestDispatcher("/WEB-INF/views/transactions/form.jsp").forward(req, resp);
                }
                case "receipt" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Transaction ID");
                    Transaction txn = transactionService.getTransactionById(id);
                    if (txn == null) {
                        FlashUtil.setError(req, "Transaction receipt not found.");
                        resp.sendRedirect(req.getContextPath() + "/transactions");
                        return;
                    }
                    req.setAttribute("txn", txn);
                    req.getRequestDispatcher("/WEB-INF/views/transactions/receipt.jsp").forward(req, resp);
                }
                case "receiptPdf" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Transaction ID");
                    Transaction txn = transactionService.getTransactionById(id);
                    if (txn == null) {
                        FlashUtil.setError(req, "Transaction receipt not found.");
                        resp.sendRedirect(req.getContextPath() + "/transactions");
                        return;
                    }
                    ShopSettings settings = settingsService.getSettings();
                    resp.setContentType("application/pdf");
                    resp.setHeader("Content-Disposition",
                            "attachment; filename=\"receipt-" + txn.getReceiptNumber() + ".pdf\"");
                    ReportExportUtil.writeReceiptPdf(txn, settings, resp.getOutputStream());
                }
                default -> {
                    String search = req.getParameter("search");
                    String method = req.getParameter("method");
                    String fromDate = req.getParameter("fromDate");
                    String toDate = req.getParameter("toDate");

                    req.setAttribute("transactions", transactionService.searchTransactions(search, method, fromDate, toDate));
                    req.setAttribute("overduePlans", planService.searchPlans(null, null, true));
                    req.setAttribute("openPlans", planService.getOpenPlans());
                    req.setAttribute("search", search);
                    req.setAttribute("selectedMethod", method);
                    req.setAttribute("fromDate", fromDate);
                    req.setAttribute("toDate", toDate);
                    req.getRequestDispatcher("/WEB-INF/views/transactions/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/transactions");
        } catch (SQLException ex) {
            throw new ServletException("Transaction operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        if (!"record".equals(action)) {
            resp.sendRedirect(req.getContextPath() + "/transactions");
            return;
        }

        try {
            int planId = ValidationUtil.parsePositiveInt(req.getParameter("paymentPlanId"), "Payment Plan");
            BigDecimal amount = ValidationUtil.parsePositiveDecimal(req.getParameter("amount"), "Payment Amount");

            int txnId = transactionService.recordPayment(
                    planId,
                    req.getParameter("paymentDate"),
                    amount,
                    req.getParameter("paymentMethod"),
                    req.getParameter("referenceNumber"),
                    req.getParameter("remarks"),
                    currentUser != null ? currentUser.getId() : null
            );
            FlashUtil.setSuccess(req, "Payment recorded successfully! Receipt generated.");
            resp.sendRedirect(req.getContextPath() + "/transactions?action=receipt&id=" + txnId);
        } catch (IllegalArgumentException ex) {
            try {
                List<PaymentPlan> openPlans = planService.getOpenPlans();
                req.setAttribute("openPlans", openPlans);
                req.setAttribute("openPlansJson", gson.toJson(openPlans));
            } catch (SQLException ignored) {
            }
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("today", LocalDate.now().toString());
            if (!ValidationUtil.isBlank(req.getParameter("paymentPlanId"))) {
                req.setAttribute("preselectedPlanId", req.getParameter("paymentPlanId"));
            }
            req.getRequestDispatcher("/WEB-INF/views/transactions/form.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to record payment transaction.", ex);
        }
    }
}
