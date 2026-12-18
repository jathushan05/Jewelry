package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.UserDAO;
import com.aurelia.jewellery.model.User;
import com.aurelia.jewellery.util.PasswordUtil;
import com.aurelia.jewellery.util.ValidationUtil;

import java.sql.SQLException;

public class AuthService {

    private final UserDAO userDAO = new UserDAO();

    public User authenticate(String username, String password, String loginPortalRole) throws SQLException {
        String cleanUser = ValidationUtil.requireNonBlank(username, "Username");
        String cleanPass = ValidationUtil.requireNonBlank(password, "Password");

        User user = userDAO.findByUsername(cleanUser);
        if (user == null || !PasswordUtil.verifyPassword(cleanPass, user.getPasswordHash())) {
            throw new IllegalArgumentException("Invalid username or password.");
        }
        if (!user.isActive()) {
            throw new IllegalArgumentException("Your account is deactivated. Please contact an administrator.");
        }
        if (loginPortalRole != null && !loginPortalRole.isBlank()
                && !user.getRole().equalsIgnoreCase(loginPortalRole.trim())) {
            throw new IllegalArgumentException("This account is registered as " + user.getRole()
                    + ". Please use the " + user.getRole() + " login tab.");
        }
        return user;
    }

    public void changeOwnPassword(int userId, String currentPassword, String newPassword, String confirmPassword) throws SQLException {
        ValidationUtil.requireNonBlank(currentPassword, "Current password");
        String next = ValidationUtil.requireNonBlank(newPassword, "New password");
        if (next.length() < 6) {
            throw new IllegalArgumentException("New password must be at least 6 characters.");
        }
        if (!next.equals(confirmPassword)) {
            throw new IllegalArgumentException("New password and confirmation do not match.");
        }
        User user = userDAO.findById(userId);
        if (user == null) {
            throw new IllegalArgumentException("User account not found.");
        }
        if (!PasswordUtil.verifyPassword(currentPassword, user.getPasswordHash())) {
            throw new IllegalArgumentException("Current password is incorrect.");
        }
        userDAO.updatePassword(userId, PasswordUtil.hashPassword(next));
    }

    public User updateOwnProfile(int userId, String fullName, String username, String email, String phone,
                                 String profilePhoto, boolean updatePhoto) throws SQLException {
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanUser = ValidationUtil.requireNonBlank(username, "Username");
        String cleanEmail = ValidationUtil.trimOrEmpty(email);
        String cleanPhone = ValidationUtil.trimOrEmpty(phone);

        if (userDAO.existsByUsername(cleanUser, userId)) {
            throw new IllegalArgumentException("Username '" + cleanUser + "' is already taken.");
        }
        if (!cleanEmail.isEmpty() && userDAO.existsByEmail(cleanEmail, userId)) {
            throw new IllegalArgumentException("Email '" + cleanEmail + "' is already in use.");
        }
        userDAO.updateProfile(userId, cleanName, cleanUser, cleanEmail, cleanPhone, profilePhoto, updatePhoto);
        return userDAO.findById(userId);
    }
}
