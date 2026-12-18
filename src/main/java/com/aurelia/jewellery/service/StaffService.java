package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.UserDAO;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.util.PasswordUtil;
import com.aurelia.jewellery.util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.Set;

public class StaffService {

    private static final Set<String> VALID_ROLES = Set.of("ADMIN", "STAFF");
    private static final Set<String> VALID_STATUSES = Set.of("ACTIVE", "INACTIVE");

    private final UserDAO userDAO = new UserDAO();

    public List<User> searchStaff(String search, String role, String status) throws SQLException {
        return userDAO.findAll(search, role, status);
    }

    public User getStaffById(int id) throws SQLException {
        return userDAO.findById(id);
    }

    public int createStaff(String fullName, String username, String email, String phone,
                           String password, String role, String status) throws SQLException {
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanUsername = ValidationUtil.requireNonBlank(username, "Username");
        String cleanPass = ValidationUtil.requireNonBlank(password, "Password");
        if (cleanPass.length() < 6) {
            throw new IllegalArgumentException("Password must be at least 6 characters.");
        }
        String cleanRole = validateRole(role);
        String cleanStatus = validateStatus(status);
        String cleanEmail = ValidationUtil.isBlank(email) ? null : email.trim();

        if (userDAO.existsByUsername(cleanUsername, null)) {
            throw new IllegalArgumentException("Username '" + cleanUsername + "' is already taken.");
        }
        if (cleanEmail != null && userDAO.existsByEmail(cleanEmail, null)) {
            throw new IllegalArgumentException("Email '" + cleanEmail + "' is already registered.");
        }

        User user = new User();
        user.setFullName(cleanName);
        user.setUsername(cleanUsername);
        user.setEmail(cleanEmail);
        user.setPhone(validatePhone(phone));
        user.setPasswordHash(PasswordUtil.hashPassword(cleanPass));
        user.setRole(cleanRole);
        user.setStatus(cleanStatus);
        return userDAO.insert(user);
    }

    public void updateStaff(int id, int actingAdminId, String fullName, String username, String email,
                            String phone, String newPassword, String role, String status) throws SQLException {
        User existing = userDAO.findById(id);
        if (existing == null) {
            throw new IllegalArgumentException("Staff account not found.");
        }
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanUsername = ValidationUtil.requireNonBlank(username, "Username");
        String cleanRole = validateRole(role);
        String cleanStatus = validateStatus(status);
        String cleanEmail = ValidationUtil.isBlank(email) ? null : email.trim();

        if (id == actingAdminId && !"ACTIVE".equals(cleanStatus)) {
            throw new IllegalArgumentException("You cannot deactivate your own active admin account.");
        }
        if (id == actingAdminId && !"ADMIN".equals(cleanRole)) {
            throw new IllegalArgumentException("You cannot remove your own ADMIN role.");
        }
        if (userDAO.existsByUsername(cleanUsername, id)) {
            throw new IllegalArgumentException("Username '" + cleanUsername + "' is already used by another account.");
        }
        if (cleanEmail != null && userDAO.existsByEmail(cleanEmail, id)) {
            throw new IllegalArgumentException("Email '" + cleanEmail + "' is already used by another account.");
        }

        existing.setFullName(cleanName);
        existing.setUsername(cleanUsername);
        existing.setEmail(cleanEmail);
        existing.setPhone(validatePhone(phone));
        existing.setRole(cleanRole);
        existing.setStatus(cleanStatus);
        userDAO.update(existing);

        if (!ValidationUtil.isBlank(newPassword)) {
            if (newPassword.trim().length() < 6) {
                throw new IllegalArgumentException("New password must be at least 6 characters.");
            }
            userDAO.updatePassword(id, PasswordUtil.hashPassword(newPassword.trim()));
        }
    }

    public void toggleStatus(int id, int actingAdminId) throws SQLException {
        User user = userDAO.findById(id);
        if (user == null) {
            throw new IllegalArgumentException("Staff account not found.");
        }
        if (id == actingAdminId) {
            throw new IllegalArgumentException("You cannot deactivate your own account.");
        }
        String nextStatus = user.isActive() ? "INACTIVE" : "ACTIVE";
        userDAO.updateStatus(id, nextStatus);
    }

    public void deleteStaff(int id, int actingAdminId) throws SQLException {
        if (id == actingAdminId) {
            throw new IllegalArgumentException("You cannot delete your own account.");
        }
        if (userDAO.findById(id) == null) {
            throw new IllegalArgumentException("Staff account not found.");
        }
        if (userDAO.hasActivity(id)) {
            throw new IllegalArgumentException("Cannot delete staff account with historical customers, plans, or transactions. Deactivate instead.");
        }
        userDAO.delete(id);
    }

    private String validateRole(String role) {
        String clean = ValidationUtil.requireNonBlank(role, "Role").toUpperCase();
        if (!VALID_ROLES.contains(clean)) {
            throw new IllegalArgumentException("Role must be ADMIN or STAFF.");
        }
        return clean;
    }

    private String validateStatus(String status) {
        String clean = ValidationUtil.isBlank(status) ? "ACTIVE" : status.trim().toUpperCase();
        if (!VALID_STATUSES.contains(clean)) {
            throw new IllegalArgumentException("Status must be ACTIVE or INACTIVE.");
        }
        return clean;
    }

    private static String validatePhone(String raw) {
        String clean = raw == null ? "" : raw.trim();
        if (clean.isEmpty() || "+94".equals(clean)) {
            return "";
        }
        if (clean.startsWith("+94")) {
            clean = clean.substring(3).trim();
        } else if (clean.startsWith("94") && clean.length() == 11) {
            clean = clean.substring(2);
        }
        clean = clean.replaceAll("[\\s-]+", "");
        if (!clean.matches("\\d{9,10}")) {
            throw new IllegalArgumentException("Phone number must be 9 or 10 digits (numbers only).");
        }
        if (clean.length() == 10 && clean.startsWith("0")) {
            clean = clean.substring(1);
        }
        return "+94" + clean;
    }
}
