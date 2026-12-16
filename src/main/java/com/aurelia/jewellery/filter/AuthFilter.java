package com.aurelia.jewellery.filter;

import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.PawnService;
import com.aurelia.jewellery.service.PaymentPlanService;
import com.aurelia.jewellery.service.SettingsService;
import com.aurelia.jewellery.util.FlashUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Set;

/**
 * Protects all application routes, enforces active session authentication,
 * prevents browser back-button caching of secure pages, and populates shared attributes.
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

    private static final Set<String> PUBLIC_PATHS = Set.of(
            "/login", "/admin-login", "/staff-login", "/logout", "/index.jsp"
    );

    private final SettingsService settingsService = new SettingsService();
    private final PaymentPlanService paymentPlanService = new PaymentPlanService();
    private final PawnService pawnService = new PawnService();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        String path = req.getRequestURI().substring(ctx.length());

        if (path.startsWith("/assets/") || PUBLIC_PATHS.contains(path) || path.isEmpty() || "/".equals(path)) {
            attachShopSettings(req);
            FlashUtil.consumeFlash(req);
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(ctx + "/login");
            return;
        }

        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        req.setAttribute("currentUser", currentUser);
        req.setAttribute("activePath", path);
        attachShopSettings(req);
        attachNotifications(req);
        FlashUtil.consumeFlash(req);

        chain.doFilter(request, response);
    }

    private void attachShopSettings(HttpServletRequest req) {
        try {
            ShopSettings settings = settingsService.getSettings();
            req.setAttribute("shopSettings", settings);
        } catch (SQLException ignored) {
            // If DB is not initialized yet, fallback gracefully in JSP
        }
    }

    private void attachNotifications(HttpServletRequest req) {
        try {
            req.setAttribute("termFinishedPlans", paymentPlanService.getTermFinishedPlans());
            java.util.List<com.aurelia.jewellery.model.PawnAgreement> dueSoon = pawnService.getDueWithinOneMonthPawns();
            req.setAttribute("dueSoonPawns", dueSoon);
            req.setAttribute("dayBeforePawns", dueSoon.stream()
                    .filter(p -> p.getDaysUntilDue() == 0 || p.getDaysUntilDue() == 1)
                    .toList());
            req.setAttribute("monthBeforePawns", dueSoon.stream()
                    .filter(p -> p.getDaysUntilDue() > 1)
                    .toList());
            req.setAttribute("overdueNotifPawns", dueSoon.stream()
                    .filter(p -> p.getDaysUntilDue() < 0)
                    .toList());
        } catch (SQLException ignored) {
            // Ignore if DB not ready
        }
    }
}
