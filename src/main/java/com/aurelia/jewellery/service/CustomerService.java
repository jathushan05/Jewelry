package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.AreaDAO;
import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.model.Customer;
import com.aurelia.jewellery.util.ValidationUtil;

import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

public class CustomerService {

    private final CustomerDAO customerDAO = new CustomerDAO();
    private final AreaDAO areaDAO = new AreaDAO();

    public List<Customer> searchCustomers(String search, Integer areaId) throws SQLException {
        return customerDAO.findAll(search, areaId);
    }

    public Customer getCustomerById(int id) throws SQLException {
        return customerDAO.findById(id);
    }

    public int createCustomer(String fullName, String nicNumber, String contactNumber,
                              String address, int areaId, String regDateStr, Integer createdBy) throws SQLException {
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanNic = ValidationUtil.requireNonBlank(nicNumber, "NIC Number");
        String cleanContact = ValidationUtil.requireNonBlank(contactNumber, "Contact Number");
        String cleanAddress = ValidationUtil.requireNonBlank(address, "Address");
        LocalDate regDate = ValidationUtil.isBlank(regDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(regDateStr, "Registration Date");

        if (areaDAO.findById(areaId) == null) {
            throw new IllegalArgumentException("Selected area does not exist.");
        }
        if (customerDAO.existsByNic(cleanNic, null)) {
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
        String cleanName = ValidationUtil.requireNonBlank(fullName, "Full Name");
        String cleanNic = ValidationUtil.requireNonBlank(nicNumber, "NIC Number");
        String cleanContact = ValidationUtil.requireNonBlank(contactNumber, "Contact Number");
        String cleanAddress = ValidationUtil.requireNonBlank(address, "Address");
        LocalDate regDate = ValidationUtil.parseDate(regDateStr, "Registration Date");

        if (areaDAO.findById(areaId) == null) {
            throw new IllegalArgumentException("Selected area does not exist.");
        }
        if (customerDAO.existsByNic(cleanNic, id)) {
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
}
