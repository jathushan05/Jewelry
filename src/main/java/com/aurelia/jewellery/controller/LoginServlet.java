package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/login", "/admin-login", "/staff-login"})
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        String servletPath = req.getServletPath();
        String defaultPortal = "/staff-login".equals(servletPath) ? "STAFF" : "ADMIN";
        if (req.getParameter("role") != null) {
            defaultPortal = "STAFF".equalsIgnoreCase(req.getParameter("role")) ? "STAFF" : "ADMIN";
        }
        req.setAttribute("selectedRole", defaultPortal);
        req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String portalRole = req.getParameter("portalRole");

        try {
            User user = authService.authenticate(username, password, portalRole);
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = req.getSession(true);
            newSession.setMaxInactiveInterval(60 * 60);
            newSession.setAttribute("currentUser", user);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (IllegalArgumentException ex) {
            req.setAttribute("error", ex.getMessage());
            req.setAttribute("usernameValue", username);
            req.setAttribute("selectedRole", portalRole != null ? portalRole : "ADMIN");
            req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
        } catch (SQLException ex) {
            req.setAttribute("error", "Database connection error: " + ex.getMessage());
            req.setAttribute("usernameValue", username);
            req.setAttribute("selectedRole", portalRole != null ? portalRole : "ADMIN");
            req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
        }
    }
}
