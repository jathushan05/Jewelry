package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.CustomerService;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;

@WebServlet("/pawns")
public class PawnServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();
    private final CustomerService customerService = new CustomerService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> {
                    req.setAttribute("customers", customerService.searchCustomers(null, null));
                    req.setAttribute("today", LocalDate.now().toString());
                    if (!ValidationUtil.isBlank(req.getParameter("customerId"))) {
                        req.setAttribute("preselectedCustomerId", Integer.parseInt(req.getParameter("customerId")));
                    }
                    req.getRequestDispatcher("/WEB-INF/views/pawns/form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Pawn Agreement ID");
                    PawnAgreement pawn = pawnService.getPawnById(id);
                    if (pawn == null) {
                        FlashUtil.setError(req, "Pawn agreement not found.");
                        resp.sendRedirect(req.getContextPath() + "/pawns");
                        return;
                    }
                    req.setAttribute("pawn", pawn);
                    req.setAttribute("preselectedCustomerId", pawn.getCustomerId());
                    req.setAttribute("customers", customerService.searchCustomers(null, null));
                    req.getRequestDispatcher("/WEB-INF/views/pawns/form.jsp").forward(req, resp);
                }
                case "ticket" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Pawn Agreement ID");
                    PawnAgreement pawn = pawnService.getPawnById(id);
                    if (pawn == null) {
                        FlashUtil.setError(req, "Pawn agreement not found.");
                        resp.sendRedirect(req.getContextPath() + "/pawns");
                        return;
                    }
                    req.setAttribute("pawn", pawn);
                    req.setAttribute("repayments", pawnService.getRepaymentsByPawn(id));
                    req.getRequestDispatcher("/WEB-INF/views/pawns/ticket.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String status = req.getParameter("status");
                    String from = req.getParameter("fromDate");
                    String to = req.getParameter("toDate");
                    String sortBy = req.getParameter("sortBy");
                    String pawnType = "BANK".equalsIgnoreCase(req.getParameter("pawnType")) ? "BANK" : "SHOP";
                    req.setAttribute("pawns", pawnService.searchPawns(search, status, pawnType, from, to, sortBy));
                    req.setAttribute("fromDate", from);
                    req.setAttribute("toDate", to);
                    req.setAttribute("sortBy", sortBy);
                    req.setAttribute("selectedType", pawnType);
                    req.setAttribute("typeTotals", pawnService.getTotalsByPawnType(search, status, from, to));
                    req.setAttribute("search", search);
                    req.setAttribute("selectedStatus", status);
                    req.getRequestDispatcher("/WEB-INF/views/pawns/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/pawns");
        } catch (SQLException ex) {
            throw new ServletException("Pawn agreement operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        if ("delete".equals(action)) {
            try {
                int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Pawn Agreement ID");
                pawnService.deletePawnAgreement(id);
                FlashUtil.setSuccess(req, "Pawn agreement deleted successfully.");
            } catch (IllegalArgumentException ex) {
                FlashUtil.setError(req, ex.getMessage());
            } catch (SQLException ex) {
                throw new ServletException("Unable to delete pawn agreement.", ex);
            }
            resp.sendRedirect(req.getContextPath() + "/pawns");
            return;
        }

        if ("update".equals(action)) {
            try {
                int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Pawn Agreement ID");
                int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
                BigDecimal loanAmount = ValidationUtil.parsePositiveDecimal(req.getParameter("loanAmount"), "Loan Amount");
                int durationMonths = ValidationUtil.parsePositiveInt(req.getParameter("loanDurationMonths"), "Loan Duration (Months)");
                pawnService.updatePawnAgreement(
                        id,
                        req.getParameter("pawnType"),
                        req.getParameter("pawnTicketNumber"),
                        customerId,
                        req.getParameter("pawnDate"),
                        loanAmount,
                        durationMonths
                );
                FlashUtil.setSuccess(req, "Pawn agreement updated successfully.");
                resp.sendRedirect(req.getContextPath() + "/pawns?pawnType=" + req.getParameter("pawnType"));
            } catch (IllegalArgumentException ex) {
                FlashUtil.setError(req, ex.getMessage());
                resp.sendRedirect(req.getContextPath() + "/pawns?action=edit&id=" + req.getParameter("id"));
            } catch (SQLException ex) {
                throw new ServletException("Unable to update pawn agreement.", ex);
            }
            return;
        }

        if (!"create".equals(action)) {
            resp.sendRedirect(req.getContextPath() + "/pawns");
            return;
        }

        try {
            int customerId = ValidationUtil.parsePositiveInt(req.getParameter("customerId"), "Customer");
            BigDecimal goldWeight = ValidationUtil.parsePositiveDecimal(req.getParameter("goldWeight"), "Gold Weight");
            BigDecimal pricePerGram = ValidationUtil.parsePositiveDecimal(req.getParameter("pricePerGram"), "Price per Gram");
            BigDecimal loanAmount = ValidationUtil.parsePositiveDecimal(req.getParameter("loanAmount"), "Loan Amount");
            int durationMonths = ValidationUtil.parsePositiveInt(req.getParameter("loanDurationMonths"), "Loan Duration (Months)");

            String resolvedModel = "Other".equalsIgnoreCase(req.getParameter("goldModel"))
                    && !ValidationUtil.isBlank(req.getParameter("customGoldModel"))
                    ? req.getParameter("customGoldModel").trim()
                    : req.getParameter("goldModel");

            pawnService.createPawnAgreementWithNewGold(
                    req.getParameter("pawnType"),
                    req.getParameter("pawnTicketNumber"),
                    customerId,
                    req.getParameter("goldType"),
                    resolvedModel,
                    goldWeight,
                    pricePerGram,
                    req.getParameter("goldNotes"),
                    req.getParameter("pawnDate"),
                    loanAmount,
                    durationMonths,
                    currentUser != null ? currentUser.getId() : null
            );
            FlashUtil.setSuccess(req, "Pawn agreement created successfully.");
            String ticketParam = java.net.URLEncoder.encode(
                    ValidationUtil.trimOrEmpty(req.getParameter("pawnTicketNumber")),
                    java.nio.charset.StandardCharsets.UTF_8);
            resp.sendRedirect(req.getContextPath() + "/pawns?pawnType=" + req.getParameter("pawnType")
                    + "&created=1&ticket=" + ticketParam);
        } catch (IllegalArgumentException ex) {
            try {
                req.setAttribute("customers", customerService.searchCustomers(null, null));
            } catch (SQLException ignored) {
            }
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("today", LocalDate.now().toString());
            if (!ValidationUtil.isBlank(req.getParameter("customerId"))) {
                req.setAttribute("preselectedCustomerId", req.getParameter("customerId"));
            }
            req.getRequestDispatcher("/WEB-INF/views/pawns/form.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to create pawn agreement.", ex);
        }
    }
}
