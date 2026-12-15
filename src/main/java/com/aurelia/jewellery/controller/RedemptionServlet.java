package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PawnRedemption;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.InterestCalculatorUtil;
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

@WebServlet("/redemption")
public class RedemptionServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String query = req.getParameter("query");
        String pawnIdParam = req.getParameter("pawnId");
        String redemptionDateStr = req.getParameter("redemptionDate");
        LocalDate evalDate = ValidationUtil.isBlank(redemptionDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(redemptionDateStr, "Redemption Date");

        try {
            User currentUser = (User) req.getSession(false).getAttribute("currentUser");
            pawnService.autoHandoverFullyPaidPawns(currentUser != null ? currentUser.getId() : null);

            PawnAgreement pawn = null;
            if (!ValidationUtil.isBlank(pawnIdParam)) {
                pawn = pawnService.getPawnById(ValidationUtil.parsePositiveInt(pawnIdParam, "Pawn ID"));
            } else if (!ValidationUtil.isBlank(query)) {
                pawn = pawnService.findPawnForRedemption(query);
                if (pawn == null) {
                    req.setAttribute("error", "No pawn agreement found for Ticket / NIC / Phone: " + query);
                }
            }

            if (pawn != null) {
                InterestCalculatorUtil.InterestBreakdown breakdown = InterestCalculatorUtil.calculate(pawn, evalDate);
                PawnRedemption redemption = pawnService.getRedemptionByPawn(pawn.getId());
                req.setAttribute("pawn", pawn);
                req.setAttribute("breakdown", breakdown);
                req.setAttribute("redemption", redemption);
                req.setAttribute("repayments", pawnService.getRepaymentsByPawn(pawn.getId()));
            }
            req.setAttribute("repayId", req.getParameter("repayId"));
            req.setAttribute("paidJustNow", "1".equals(req.getParameter("paid")));
            req.setAttribute("query", query);
            req.setAttribute("redemptionDate", evalDate.toString());
            loadHandoverLists(req);
            req.getRequestDispatcher("/WEB-INF/views/redemption/index.jsp").forward(req, resp);
        } catch (IllegalArgumentException ex) {
            req.setAttribute("error", ex.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/redemption/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Redemption lookup failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");
        String pawnIdParam = req.getParameter("pawnId");
        try {
            int pawnId = ValidationUtil.parsePositiveInt(pawnIdParam, "Pawn ID");
            BigDecimal paymentAmount = ValidationUtil.parseNonNegativeDecimal(req.getParameter("paymentAmount"), "Settlement Payment");
            boolean confirmed = "true".equalsIgnoreCase(req.getParameter("handoverConfirmed"))
                    || "on".equalsIgnoreCase(req.getParameter("handoverConfirmed"));

            pawnService.redeemPawn(
                    pawnId,
                    req.getParameter("redemptionDate"),
                    paymentAmount,
                    req.getParameter("paymentMethod"),
                    req.getParameter("referenceNumber"),
                    currentUser != null ? currentUser.getId() : null,
                    req.getParameter("receivedByName"),
                    req.getParameter("confirmationNotes"),
                    confirmed
            );
            FlashUtil.setSuccess(req, "Gold redemption completed and handed over.");
            resp.sendRedirect(req.getContextPath() + "/redemption?pawnId=" + pawnId);
        } catch (IllegalArgumentException ex) {
            try {
                loadHandoverLists(req);
                int pawnId = Integer.parseInt(pawnIdParam);
                PawnAgreement pawn = pawnService.getPawnById(pawnId);
                req.setAttribute("pawn", pawn);
                if (pawn != null) {
                    LocalDate evalDate = ValidationUtil.isBlank(req.getParameter("redemptionDate"))
                            ? LocalDate.now() : LocalDate.parse(req.getParameter("redemptionDate"));
                    req.setAttribute("breakdown", InterestCalculatorUtil.calculate(pawn, evalDate));
                    req.setAttribute("redemptionDate", evalDate.toString());
                }
            } catch (Exception ignored) {
            }
            req.setAttribute("error", ex.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/redemption/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Redemption processing failed.", ex);
        }
    }

    private void loadHandoverLists(HttpServletRequest req) throws SQLException {
        req.setAttribute("handoverHistory", pawnService.getAllRedemptions());
    }
}
