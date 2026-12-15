package com.aurelia.jewellery.controller;

import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.service.StaffService;
import com.aurelia.jewellery.util.FlashUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/staff")
public class StaffServlet extends HttpServlet {

    private final StaffService staffService = new StaffService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> req.getRequestDispatcher("/WEB-INF/views/staff/form.jsp").forward(req, resp);
                case "edit" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Staff ID");
                    User staff = staffService.getStaffById(id);
                    if (staff == null) {
                        FlashUtil.setError(req, "Staff account not found.");
                        resp.sendRedirect(req.getContextPath() + "/staff");
                        return;
                    }
                    req.setAttribute("staff", staff);
                    req.getRequestDispatcher("/WEB-INF/views/staff/form.jsp").forward(req, resp);
                }
                default -> {
                    String search = req.getParameter("search");
                    String role = req.getParameter("role");
                    String status = req.getParameter("status");
                    req.setAttribute("staffList", staffService.searchStaff(search, role, status));
                    req.setAttribute("search", search);
                    req.setAttribute("selectedRole", role);
                    req.setAttribute("selectedStatus", status);
                    req.getRequestDispatcher("/WEB-INF/views/staff/list.jsp").forward(req, resp);
                }
            }
        } catch (IllegalArgumentException ex) {
            FlashUtil.setError(req, ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/staff");
        } catch (SQLException ex) {
            throw new ServletException("Staff database operation failed.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        User actingAdmin = (User) req.getSession(false).getAttribute("currentUser");
        int adminId = actingAdmin != null ? actingAdmin.getId() : 0;

        try {
            switch (action) {
                case "create" -> {
                    staffService.createStaff(
                            req.getParameter("fullName"),
                            req.getParameter("username"),
                            req.getParameter("email"),
                            req.getParameter("phone"),
                            req.getParameter("password"),
                            req.getParameter("role"),
                            req.getParameter("status")
                    );
                    FlashUtil.setSuccess(req, "Staff account created successfully.");
                    resp.sendRedirect(req.getContextPath() + "/staff");
                }
                case "update" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Staff ID");
                    staffService.updateStaff(
                            id, adminId,
                            req.getParameter("fullName"),
                            req.getParameter("username"),
                            req.getParameter("email"),
                            req.getParameter("phone"),
                            req.getParameter("password"),
                            req.getParameter("role"),
                            req.getParameter("status")
                    );
                    FlashUtil.setSuccess(req, "Staff account updated successfully.");
                    resp.sendRedirect(req.getContextPath() + "/staff");
                }
                case "toggleStatus" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Staff ID");
                    staffService.toggleStatus(id, adminId);
                    FlashUtil.setSuccess(req, "Staff account status updated.");
                    resp.sendRedirect(req.getContextPath() + "/staff");
                }
                case "delete" -> {
                    int id = ValidationUtil.parsePositiveInt(req.getParameter("id"), "Staff ID");
                    staffService.deleteStaff(id, adminId);
                    FlashUtil.setSuccess(req, "Staff account deleted successfully.");
                    resp.sendRedirect(req.getContextPath() + "/staff");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/staff");
            }
        } catch (IllegalArgumentException ex) {
            if ("create".equals(action) || "update".equals(action)) {
                req.setAttribute("error", ex.getMessage());
                User draft = new User();
                if (!ValidationUtil.isBlank(req.getParameter("id"))) {
                    draft.setId(Integer.parseInt(req.getParameter("id")));
                }
                draft.setFullName(req.getParameter("fullName"));
                draft.setUsername(req.getParameter("username"));
                draft.setEmail(req.getParameter("email"));
                draft.setPhone(req.getParameter("phone"));
                draft.setRole(req.getParameter("role"));
                draft.setStatus(req.getParameter("status"));
                req.setAttribute("staff", draft);
                req.getRequestDispatcher("/WEB-INF/views/staff/form.jsp").forward(req, resp);
            } else {
                FlashUtil.setError(req, ex.getMessage());
                resp.sendRedirect(req.getContextPath() + "/staff");
            }
        } catch (SQLException ex) {
            throw new ServletException("Staff operation failed.", ex);
        }
    }
}
