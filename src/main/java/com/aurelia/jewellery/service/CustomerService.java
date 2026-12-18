package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.AreaDAO;
import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.dao.ShopSettingsDAO;
import com.aurelia.jewellery.model.Customer;
import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.util.ValidationUtil;

import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

public class CustomerService {

    private final CustomerDAO customerDAO = new CustomerDAO();
    private final AreaDAO areaDAO = new AreaDAO();
    private final ShopSettingsDAO settingsDAO = new ShopSettingsDAO();

    public List<Customer> searchCustomers(String search, Integer areaId) throws SQLException {
        return customerDAO.findAll(search, areaId);
    }

    public Customer getCustomerById(int id) throws SQLException {
        return customerDAO.findById(id);
    }

    public int createCustomer(String fullName, String nicNumber, String contactNumber,
                              String address, int areaId, String regDateStr, Integer createdBy) throws SQLException {
        ShopSettings cfg = settingsDAO.getSettings();
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanNic = validateNic(nicNumber, cfg.isRequireNic());
        String cleanContact = validatePhone(contactNumber, cfg.isRequirePhone());
        String cleanAddress = cfg.isRequireAddress()
                ? ValidationUtil.requireNonBlank(address, "Address")
                : ValidationUtil.trimOrEmpty(address);
        LocalDate regDate = ValidationUtil.isBlank(regDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(regDateStr, "Registration Date");

        if (areaDAO.findById(areaId) == null) {
            throw new IllegalArgumentException("Selected area does not exist.");
        }
        if (cleanNic != null && customerDAO.existsByNic(cleanNic, null)) {
            throw new IllegalArgumentException("A customer with NIC '" + cleanNic + "' is already registered.");
        }

        Customer customer = new Customer();
        customer.setFullName(cleanName);
        customer.setNicNumber(cleanNic);
        customer.setContactNumber(cleanContact);
        customer.setAddress(cleanAddress);
        customer.setAreaId(areaId);
        customer.setRegistrationDate(Date.valueOf(regDate));
        customer.setCreatedBy(createdBy);
        return customerDAO.insert(customer);
    }

    public void updateCustomer(int id, String fullName, String nicNumber, String contactNumber,
                               String address, int areaId, String regDateStr) throws SQLException {
        if (customerDAO.findById(id) == null) {
            throw new IllegalArgumentException("Customer record not found.");
        }
        ShopSettings cfg = settingsDAO.getSettings();
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanNic = validateNic(nicNumber, cfg.isRequireNic());
        String cleanContact = validatePhone(contactNumber, cfg.isRequirePhone());
        String cleanAddress = cfg.isRequireAddress()
                ? ValidationUtil.requireNonBlank(address, "Address")
                : ValidationUtil.trimOrEmpty(address);
        LocalDate regDate = ValidationUtil.parseDate(regDateStr, "Registration Date");

        if (areaDAO.findById(areaId) == null) {
            throw new IllegalArgumentException("Selected area does not exist.");
        }
        if (cleanNic != null && customerDAO.existsByNic(cleanNic, id)) {
            throw new IllegalArgumentException("Another customer with NIC '" + cleanNic + "' already exists.");
        }

        Customer customer = new Customer();
        customer.setId(id);
        customer.setFullName(cleanName);
        customer.setNicNumber(cleanNic);
        customer.setContactNumber(cleanContact);
        customer.setAddress(cleanAddress);
        customer.setAreaId(areaId);
        customer.setRegistrationDate(Date.valueOf(regDate));
        customerDAO.update(customer);
    }

    public void deleteCustomer(int id) throws SQLException {
        if (customerDAO.findById(id) == null) {
            throw new IllegalArgumentException("Customer record not found.");
        }
        if (customerDAO.hasLinkedRecords(id)) {
            throw new IllegalArgumentException("Cannot delete customer because gold details, payment plans, or transactions are linked to this customer.");
        }
        customerDAO.delete(id);
    }

    private static String validateNic(String raw, boolean required) {
        String clean = raw == null ? "" : raw.trim();
        if (clean.isEmpty()) {
            if (required) {
                throw new IllegalArgumentException("NIC Number is required.");
            }
            return null;
        }
        if (!clean.matches("\\d+[vV]?")) {
            throw new IllegalArgumentException("NIC Number must contain only digits, optionally ending with V or v.");
        }
        return clean;
    }

    private static String validatePhone(String raw, boolean required) {
        String clean = raw == null ? "" : raw.trim();
        if (clean.isEmpty() || "+94".equals(clean)) {
            if (required) {
                throw new IllegalArgumentException("Contact Number is required.");
            }
            return "";
        }
        if (clean.startsWith("+94")) {
            clean = clean.substring(3).trim();
        } else if (clean.startsWith("94") && clean.length() == 11) {
            clean = clean.substring(2);
        }
        clean = clean.replaceAll("[\\s-]+", "");
        if (!clean.matches("\\d{9,10}")) {
            throw new IllegalArgumentException("Contact Number must be 9 or 10 digits (numbers only).");
        }
        if (clean.length() == 10 && clean.startsWith("0")) {
            clean = clean.substring(1);
        }
        return "+94" + clean;
    }
}
