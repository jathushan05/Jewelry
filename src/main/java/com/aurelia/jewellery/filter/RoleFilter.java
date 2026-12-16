package com.aurelia.jewellery.filter;

import com.aurelia.jewellery.model.User;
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
import java.util.Set;

/**
 * Enforces role-based authorization across Admin-only modules and write actions.
 */
@WebFilter(urlPatterns = {"/gold", "/areas", "/staff", "/reports", "/customers", "/payment-plans", "/settings", "/interest-config", "/overdue-pawns", "/pawns", "/today-stats"})
public class RoleFilter implements Filter {

    private static final Set<String> ADMIN_ONLY_MODULES = Set.of("/gold", "/areas", "/staff", "/reports", "/interest-config");

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        if (currentUser.isAdmin()) {
            chain.doFilter(request, response);
            return;
        }

        String path = req.getRequestURI().substring(req.getContextPath().length());
        String action = req.getParameter("action");

        if (ADMIN_ONLY_MODULES.contains(path)) {
            denyAccess(req, resp, "Administrator privileges are required to access that module.");
            return;
        }

        if ("/customers".equals(path) && "delete".equalsIgnoreCase(action)) {
            denyAccess(req, resp, "Only administrators are permitted to delete customer records.");
            return;
        }

        if ("/payment-plans".equals(path) && "POST".equalsIgnoreCase(req.getMethod())) {
            denyAccess(req, resp, "Only administrators can create, update, or delete payment plans.");
            return;
        }

        if ("/payment-plans".equals(path) && ("new".equalsIgnoreCase(action) || "edit".equalsIgnoreCase(action))) {
            denyAccess(req, resp, "Only administrators can modify payment plans.");
            return;
        }

        if ("/settings".equals(path) && "POST".equalsIgnoreCase(req.getMethod())
                && "shop".equalsIgnoreCase(action)) {
            denyAccess(req, resp, "Only administrators can update shop configuration and gold rates.");
            return;
        }

        if ("/overdue-pawns".equals(path) && "POST".equalsIgnoreCase(req.getMethod())) {
            denyAccess(req, resp, "Only authorized administrators can finalize overdue pledges as shop-owned.");
            return;
        }

        if ("/pawns".equals(path) && ("edit".equalsIgnoreCase(action) || "update".equalsIgnoreCase(action) || "delete".equalsIgnoreCase(action))) {
            denyAccess(req, resp, "Only administrators can edit or delete pawn agreements.");
            return;
        }

        chain.doFilter(request, response);
    }

    private void denyAccess(HttpServletRequest req, HttpServletResponse resp, String message) throws IOException {
        FlashUtil.setError(req, message);
        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }
}
