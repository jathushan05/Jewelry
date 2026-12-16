package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.AuthService;
import com.aurelia.jewellery.service.SettingsService;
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

@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {

    private final SettingsService settingsService = new SettingsService();
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("settings", settingsService.getSettings());
            req.getRequestDispatcher("/WEB-INF/views/settings/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load settings.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        try {
            if ("password".equals(action)) {
                authService.changeOwnPassword(
                        currentUser.getId(),
                        req.getParameter("currentPassword"),
                        req.getParameter("newPassword"),
                        req.getParameter("confirmPassword")
                );
                FlashUtil.setSuccess(req, "Your password has been updated.");
            } else if ("shop".equals(action)) {
                BigDecimal rate24k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate24k"), "24K Gold Rate");
                BigDecimal rate22k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate22k"), "22K Gold Rate");
                BigDecimal rate18k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate18k"), "18K Gold Rate");
                BigDecimal pawn24k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate24k"), "Pawn 24K Gold Rate");
                BigDecimal pawn22k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate22k"), "Pawn 22K Gold Rate");
                BigDecimal pawn18k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate18k"), "Pawn 18K Gold Rate");

                settingsService.updateSettings(
                        req.getParameter("shopName"),
                        req.getParameter("shopTagline"),
                        req.getParameter("shopAddress"),
                        req.getParameter("shopPhone"),
                        req.getParameter("shopEmail"),
                        req.getParameter("currencySymbol"),
                        rate24k, rate22k, rate18k,
                        pawn24k, pawn22k, pawn18k,
                        req.getParameter("customKarats")
                );
                FlashUtil.setSuccess(req, "Shop settings and daily gold rates updated.");
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Settings update failed.", ex);
        }
        resp.sendRedirect(req.getContextPath() + "/settings");
    }
}
