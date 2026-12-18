package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PawnRepayment;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.PawnService;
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

@WebServlet("/repayments")
public class PawnRepaymentServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();
    private final Gson gson = new GsonBuilder().setDateFormat("yyyy-MM-dd").create();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> {
                    List<PawnAgreement> openPawns = pawnService.getOpenPawns();
                    req.setAttribute("openPawns", openPawns);
                    req.setAttribute("openPawnsJson", gson.toJson(openPawns));
                    req.setAttribute("interestConfig", pawnService.getInterestConfig());
                    req.setAttribute("today", LocalDate.now().toString());
                    if (!ValidationUtil.isBlank(req.getParameter("pawnId"))) {
                        req.setAttribute("preselectedPawnId", Integer.parseInt(req.getParameter("pawnId")));
                    }
                    req.getRequestDispatcher("/WEB-INF/views/repayments/form.jsp").forward(req, resp);
                }
                case "receipt" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Repayment ID");
                    PawnRepayment repayment = pawnService.getRepaymentById(id);
                    if (repayment == null) {
                        FlashUtil.setError(req, "Repayment receipt not found.");
                        resp.sendRedirect(req.getContextPath() + "/repayments");
                        return;
                    }
                    req.setAttribute("repayment", repayment);
                    req.setAttribute("pawn", pawnService.getPawnById(repayment.getPawnId()));
                    req.getRequestDispatcher("/WEB-INF/views/repayments/receipt.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String fromDate = req.getParameter("fromDate");
                    String toDate = req.getParameter("toDate");
                    String sortBy = req.getParameter("sortBy");
                    req.setAttribute("repayments", pawnService.searchRepayments(search, fromDate, toDate, sortBy));
                    req.setAttribute("sortBy", sortBy);
                    req.setAttribute("search", search);
                    req.setAttribute("fromDate", fromDate);
                    req.setAttribute("toDate", toDate);
                    req.getRequestDispatcher("/WEB-INF/views/repayments/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/repayments");
        } catch (SQLException ex) {
            throw new ServletException("Repayment operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");
        if ("delete".equalsIgnoreCase(ValidationUtil.trimOrEmpty(req.getParameter("action")))) {
            try {
                int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Repayment ID");
                pawnService.deleteGoldRedemptionForRepayment(id);
                FlashUtil.setSuccess(req, "Gold redemption deleted. Repayment receipt was kept.");
            } catch (IllegalArgumentException ex) {
                FlashUtil.setError(req, ex.getMessage());
            } catch (SQLException ex) {
                throw new ServletException("Unable to delete gold redemption.", ex);
            }
            resp.sendRedirect(req.getContextPath() + "/repayments");
            return;
        }
        try {
            int pawnId = ValidationUtil.parsePositiveInt(req.getParameter("pawnId"), "Pawn Ticket");
            BigDecimal principalPaid = ValidationUtil.parseNonNegativeDecimal(req.getParameter("principalPaid"), "Principal Paid");
            BigDecimal interestPaid = ValidationUtil.parseNonNegativeDecimal(req.getParameter("interestPaid"), "Interest Paid");
            BigDecimal lateCharges = ValidationUtil.parseNonNegativeDecimal(req.getParameter("lateCharges"), "Late Charges");

            int repayId = pawnService.recordRepayment(
                    pawnId,
                    req.getParameter("paymentDate"),
                    "FULL",
                    principalPaid,
                    interestPaid,
                    lateCharges,
                    req.getParameter("paymentMethod"),
                    req.getParameter("referenceNumber"),
                    req.getParameter("remarks"),
                    currentUser != null ? currentUser.getId() : null
            );
            FlashUtil.setSuccess(req, "Full payment paid. Gold handover recorded automatically.");
            resp.sendRedirect(req.getContextPath() + "/repayments?action=receipt&id=" + repayId);
        } catch (IllegalArgumentException ex) {
            try {
                List<PawnAgreement> openPawns = pawnService.getOpenPawns();
                req.setAttribute("openPawns", openPawns);
                req.setAttribute("openPawnsJson", gson.toJson(openPawns));
                req.setAttribute("interestConfig", pawnService.getInterestConfig());
            } catch (SQLException ignored) {
            }
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("today", LocalDate.now().toString());
            req.setAttribute("preselectedPawnId", req.getParameter("pawnId"));
            req.getRequestDispatcher("/WEB-INF/views/repayments/form.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to record repayment.", ex);
        }
    }
}
