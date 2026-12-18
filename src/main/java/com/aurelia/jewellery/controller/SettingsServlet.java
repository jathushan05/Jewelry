package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.AuthService;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.service.SettingsService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Base64;

@WebServlet("/settings")
@MultipartConfig(maxFileSize = 2 * 1024 * 1024, maxRequestSize = 3 * 1024 * 1024)
public class SettingsServlet extends HttpServlet {

    private final SettingsService settingsService = new SettingsService();
    private final AuthService authService = new AuthService();
    private final PawnService pawnService = new PawnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("settings", settingsService.getSettings());
            req.setAttribute("interestConfig", pawnService.getInterestConfig());
            req.getRequestDispatcher("/WEB-INF/views/settings/index.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load settings.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));
        User currentUser = (User) req.getSession(false).getAttribute("currentUser");

        try {
            if ("profile".equals(action)) {
                boolean removePhoto = "1".equals(req.getParameter("removePhoto"));
                String photoDataUri = null;
                boolean updatePhoto = removePhoto;

                if (!removePhoto && req.getContentType() != null
                        && req.getContentType().toLowerCase().startsWith("multipart/")) {
                    Part photoPart = req.getPart("profilePhoto");
                    if (photoPart != null && photoPart.getSize() > 0) {
                        String ct = photoPart.getContentType();
                        if (ct == null || (!ct.equalsIgnoreCase("image/jpeg") && !ct.equalsIgnoreCase("image/jpg")
                                && !ct.equalsIgnoreCase("image/png") && !ct.equalsIgnoreCase("image/webp"))) {
                            throw new IllegalArgumentException("Only JPG, PNG, or WEBP images are allowed for profile photo.");
                        }
                        byte[] bytes = photoPart.getInputStream().readAllBytes();
                        photoDataUri = "data:" + ct + ";base64," + Base64.getEncoder().encodeToString(bytes);
                        updatePhoto = true;
                    }
                }

                User updated = authService.updateOwnProfile(
                        currentUser.getId(),
                        req.getParameter("fullName"),
                        req.getParameter("username"),
                        req.getParameter("email"),
                        req.getParameter("phone"),
                        removePhoto ? null : photoDataUri,
                        updatePhoto
                );
                if (updated != null) {
                    req.getSession(false).setAttribute("currentUser", updated);
                }
                FlashUtil.setSuccess(req, "Profile details updated successfully.");
            } else if ("password".equals(action)) {
                authService.changeOwnPassword(
                        currentUser.getId(),
                        req.getParameter("currentPassword"),
                        req.getParameter("newPassword"),
                        req.getParameter("confirmPassword")
                );
                FlashUtil.setSuccess(req, "Your password has been updated.");
            } else if ("interest".equals(action)) {
                if (currentUser == null || !currentUser.isAdmin()) {
                    throw new IllegalArgumentException("Only administrators can update interest settings.");
                }
                BigDecimal rate = ValidationUtil.parsePositiveDecimal(req.getParameter("defaultInterestRate"), "Non-Overdue Interest Rate");
                BigDecimal fm7Rate = ValidationUtil.parseNonNegativeDecimal(req.getParameter("firstMonth7dRate"), "First Month (0-7d) Rate");
                boolean useFirstMonthRule = !"0".equals(req.getParameter("useFirstMonthRule"));
                int graceDays = Integer.parseInt(ValidationUtil.requireNonBlank(req.getParameter("gracePeriodDays"), "Grace Period Days"));
                BigDecimal lateFee = ValidationUtil.parseNonNegativeDecimal(req.getParameter("lateFeeRate"), "Overdue Interest Rate");
                pawnService.updateInterestConfig(
                        rate, fm7Rate, useFirstMonthRule, graceDays,
                        req.getParameter("roundingRule"), lateFee,
                        req.getParameter("amountRangesJson"),
                        req.getParameter("slabRatesJson")
                );
                if (isAjax) {
                    resp.setContentType("application/json;charset=UTF-8");
                    resp.getWriter().write("{\"ok\":true}");
                    return;
                }
                FlashUtil.setSuccess(req, "Interest Engine settings saved.");
            } else if ("shop".equals(action)) {
                BigDecimal rate24k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate24k"), "24K Gold Rate");
                BigDecimal rate22k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate22k"), "22K Gold Rate");
                BigDecimal rate18k = ValidationUtil.parsePositiveDecimal(req.getParameter("rate18k"), "18K Gold Rate");
                BigDecimal pawn24k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate24k"), "Pawn 24K Gold Rate");
                BigDecimal pawn22k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate22k"), "Pawn 22K Gold Rate");
                BigDecimal pawn18k = ValidationUtil.parsePositiveDecimal(req.getParameter("pawnRate18k"), "Pawn 18K Gold Rate");

                boolean requireNic = !"0".equals(req.getParameter("requireNic"));
                boolean requirePhone = !"0".equals(req.getParameter("requirePhone"));
                boolean requireAddress = !"0".equals(req.getParameter("requireAddress"));

                settingsService.updateSettings(
                        req.getParameter("shopName"),
                        req.getParameter("shopTagline"),
                        req.getParameter("shopAddress"),
                        req.getParameter("shopPhone"),
                        req.getParameter("shopEmail"),
                        req.getParameter("currencySymbol"),
                        rate24k, rate22k, rate18k,
                        pawn24k, pawn22k, pawn18k,
                        req.getParameter("customKarats"),
                        requireNic, requirePhone, requireAddress
                );
                if (isAjax) {
                    resp.setContentType("application/json;charset=UTF-8");
                    resp.getWriter().write("{\"ok\":true}");
                    return;
                }
                FlashUtil.setSuccess(req, "Shop settings and daily gold rates updated.");
            }
        } catch (IllegalArgumentException ex) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"ok\":false,\"error\":\"" + ex.getMessage().replace("\"", "'") + "\"}");
                return;
            }
            FlashUtil.setError(req, ex.getMessage());
        } catch (SQLException ex) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"ok\":false,\"error\":\"Database error saving settings.\"}");
                return;
            }
            throw new ServletException("Settings update failed.", ex);
        }
        resp.sendRedirect(req.getContextPath() + "/settings");
    }
}
