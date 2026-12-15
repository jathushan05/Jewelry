package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.model.PaymentPlan;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.CustomerService;
import com.aurelia.jewellery.service.GoldService;
import com.aurelia.jewellery.service.PaymentPlanService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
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

@WebServlet("/payment-plans")
public class PaymentPlanServlet extends HttpServlet {

    private final PaymentPlanService planService = new PaymentPlanService();
    private final CustomerService customerService = new CustomerService();
    private final GoldService goldService = new GoldService();
    private final Gson gson = new GsonBuilder().setDateFormat("yyyy-MM-dd").create();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> {
                    prepareFormAttributes(req, null);
                    req.setAttribute("today", LocalDate.now().toString());
                    req.getRequestDispatcher("/WEB-INF/views/payments/form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Payment Plan ID");
                    PaymentPlan plan = planService.getPlanById(id);
                    if (plan == null) {
                        FlashUtil.setError(req, "Payment plan not found.");
                        resp.sendRedirect(req.getContextPath() + "/payment-plans");
                        return;
                    }
                    prepareFormAttributes(req, plan.getGoldId());
                    req.setAttribute("plan", plan);
                    req.getRequestDispatcher("/WEB-INF/views/payments/form.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String status = req.getParameter("status");
                    boolean overdueOnly = "true".equalsIgnoreCase(req.getParameter("overdue"));
                    req.setAttribute("plans", planService.searchPlans(search, status, overdueOnly));
                    req.setAttribute("search", search);
                    req.setAttribute("selectedStatus", status);
                    req.setAttribute("overdueOnly", overdueOnly);
                    req.getRequestDispatcher("/WEB-INF/views/payments/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/payment-plans");
        } catch (SQLException ex) {
            throw new ServletException("Payment plan operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        try {
            switch (action) {
                case "create" -> {
                    int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
                    int goldId = ValidationUtil.parsePositiveInt(req.getParameter("goldId"), "Gold Item");
                    int months = ValidationUtil.parsePositiveInt(req.getParameter("numberOfMonths"), "Time Period (Months)");
                    String amountParam = !ValidationUtil.isBlank(req.getParameter("amount"))
                            ? req.getParameter("amount") : req.getParameter("totalPayableAmount");
                    BigDecimal amount = ValidationUtil.parsePositiveDecimal(amountParam, "Amount");
                    BigDecimal monthlyAmount = ValidationUtil.parsePositiveDecimal(req.getParameter("monthlyPaymentAmount"), "Monthly Payment Amount");

                    int createdPlanId = planService.createPlan(
                            customerId, goldId, months,
                            amount, monthlyAmount,
                            req.getParameter("startDate"),
                            req.getParameter("endDate"),
                            currentUser != null ? currentUser.getId() : null
                    );
                    FlashUtil.setSuccess(req, "Monthly payment plan created. Proceed to record payment.");
                    resp.sendRedirect(req.getContextPath() + "/transactions?action=new&planId=" + createdPlanId);
                }
                case "update" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Payment Plan ID");
                    int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
                    int goldId = ValidationUtil.parsePositiveInt(req.getParameter("goldId"), "Gold Item");
                    int months = ValidationUtil.parsePositiveInt(req.getParameter("numberOfMonths"), "Time Period (Months)");
                    String amountParam = !ValidationUtil.isBlank(req.getParameter("amount"))
                            ? req.getParameter("amount") : req.getParameter("totalPayableAmount");
                    BigDecimal amount = ValidationUtil.parsePositiveDecimal(amountParam, "Amount");
                    BigDecimal monthlyAmount = ValidationUtil.parsePositiveDecimal(req.getParameter("monthlyPaymentAmount"), "Monthly Payment Amount");

                    planService.updatePlan(
                            id, customerId, goldId, months,
                            amount, monthlyAmount,
                            req.getParameter("startDate"),
                            req.getParameter("endDate"),
                            req.getParameter("paymentStatus")
                    );
                    FlashUtil.setSuccess(req, "Payment plan updated successfully.");
                    resp.sendRedirect(req.getContextPath() + "/payment-plans");
                }
                case "delete" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Payment Plan ID");
                    planService.deletePlan(id);
                    FlashUtil.setSuccess(req, "Payment plan deleted successfully.");
                    resp.sendRedirect(req.getContextPath() + "/payment-plans");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/payment-plans");
            }
        } catch (IllegalArgumentException ex) {
            if ("create".equals(action) || "update".equals(action)) {
                try {
                    Integer includeGoldId = null;
                    if (!ValidationUtil.isBlank(req.getParameter("id"))) {
                        PaymentPlan existing = planService.getPlanById(Integer.parseInt(req.getParameter("id")));
                        req.setAttribute("plan", existing);
                        if (existing != null) {
                            includeGoldId = existing.getGoldId();
                        }
                    }
                    prepareFormAttributes(req, includeGoldId);
                } catch (SQLException ignored) {
                }
                req.setAttribute("error", ex.getMessage());
                req.setAttribute("today", LocalDate.now().toString());
                req.getRequestDispatcher("/WEB-INF/views/payments/form.jsp").forward(req, resp);
            } else {
                FlashUtil.setError(req, ex.getMessage());
                resp.sendRedirect(req.getContextPath() + "/payment-plans");
            }
        } catch (SQLException ex) {
            throw new ServletException("Payment plan operation failed.", ex);
        }
    }

    private void prepareFormAttributes(HttpServletRequest req, Integer includeGoldId) throws SQLException {
        req.setAttribute("customers", customerService.searchCustomers(null, null));
        List<GoldDetail> goldList = goldService.getAvailableGoldForPlan(includeGoldId);
        req.setAttribute("goldList", goldList);
        req.setAttribute("goldJson", gson.toJson(goldList));
    }
}
