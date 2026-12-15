package com.aurelia.jewellery.controller;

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

@WebServlet("/interest-config")
public class InterestConfigServlet extends HttpServlet {

    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("config", pawnService.getInterestConfig());
            req.getRequestDispatcher("/WEB-INF/views/pawns/interest_config.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load interest configuration.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            BigDecimal rate = ValidationUtil.parsePositiveDecimal(req.getParameter("defaultInterestRate"), "Interest Rate");
            int minMonths = Integer.parseInt(ValidationUtil.requireNonBlank(req.getParameter("minInterestMonths"), "Minimum Interest Months"));
            int graceDays = Integer.parseInt(ValidationUtil.requireNonBlank(req.getParameter("gracePeriodDays"), "Grace Period Days"));
            BigDecimal lateFee = ValidationUtil.parseNonNegativeDecimal(req.getParameter("lateFeeRate"), "Late Fee Rate");

            pawnService.updateInterestConfig(
                    rate,
                    req.getParameter("interestRateType"),
                    req.getParameter("calculationMethod"),
                    minMonths,
                    graceDays,
                    req.getParameter("dayCountConvention"),
                    req.getParameter("roundingRule"),
                    lateFee
            );
            FlashUtil.setSuccess(req, "Interest calculation engine configuration saved. Existing pawn agreements retain their original terms.");
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Failed to save interest configuration.", ex);
        }
        resp.sendRedirect(req.getContextPath() + "/interest-config");
    }
}
