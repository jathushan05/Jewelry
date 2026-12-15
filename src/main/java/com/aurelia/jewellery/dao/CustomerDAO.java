package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.Customer;
import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class CustomerDAO {

    private Customer mapRow(ResultSet rs) throws SQLException {
        Customer c = new Customer();
        c.setId(rs.getInt("id"));
        c.setCustomerCode(rs.getString("customer_code"));
        c.setFullName(rs.getString("full_name"));
        c.setNicNumber(rs.getString("nic_number"));
        c.setContactNumber(rs.getString("contact_number"));
        c.setAddress(rs.getString("address"));
        c.setAreaId(rs.getInt("area_id"));
        c.setAreaName(rs.getString("area_name"));
        c.setRegistrationDate(rs.getDate("registration_date"));
        int createdBy = rs.getInt("created_by");
        c.setCreatedBy(rs.wasNull() ? null : createdBy);
        c.setCreatedByName(rs.getString("created_by_name"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        return c;
    }

    public List<Customer> findAll(String search, Integer areaId) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT c.*, a.area_name, u.full_name AS created_by_name "
                + "FROM customers c "
                + "JOIN areas a ON c.area_id = a.id "
                + "LEFT JOIN users u ON c.created_by = u.id "
                + "WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (c.full_name LIKE ? OR c.nic_number LIKE ? OR c.contact_number LIKE ? OR c.customer_code LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (areaId != null && areaId > 0) {
            sql.append(" AND c.area_id = ?");
            params.add(areaId);
        }
        sql.append(" ORDER BY c.id DESC");

        List<Customer> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Customer> findRecent(int limit) throws SQLException {
        String sql = "SELECT c.*, a.area_name, u.full_name AS created_by_name "
                + "FROM customers c "
                + "JOIN areas a ON c.area_id = a.id "
                + "LEFT JOIN users u ON c.created_by = u.id "
                + "ORDER BY c.registration_date DESC, c.id DESC LIMIT ?";
        List<Customer> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Customer findById(int id) throws SQLException {
        String sql = "SELECT c.*, a.area_name, u.full_name AS created_by_name "
                + "FROM customers c "
                + "JOIN areas a ON c.area_id = a.id "
                + "LEFT JOIN users u ON c.created_by = u.id "
                + "WHERE c.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean existsByNic(String nicNumber, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT COUNT(*) FROM customers WHERE LOWER(nic_number) = LOWER(?)"
                : "SELECT COUNT(*) FROM customers WHERE LOWER(nic_number) = LOWER(?) AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nicNumber);
            if (excludeId != null) {
                ps.setInt(2, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public int insert(Customer customer) throws SQLException {
        String insertSql = "INSERT INTO customers (customer_code, full_name, nic_number, contact_number, address, area_id, registration_date, created_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        String codeSql = "UPDATE customers SET customer_code = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 8));
                ps.setString(2, customer.getFullName());
                ps.setString(3, customer.getNicNumber());
                ps.setString(4, customer.getContactNumber());
                ps.setString(5, customer.getAddress());
                ps.setInt(6, customer.getAreaId());
                ps.setDate(7, customer.getRegistrationDate());
                if (customer.getCreatedBy() != null) {
                    ps.setInt(8, customer.getCreatedBy());
                } else {
                    ps.setNull(8, Types.INTEGER);
                }
                ps.executeUpdate();

                int id;
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to obtain generated customer ID.");
                    }
                    id = keys.getInt(1);
                }
                String code = String.format("CUS-%04d", id);
                try (PreparedStatement codePs = conn.prepareStatement(codeSql)) {
                    codePs.setString(1, code);
                    codePs.setInt(2, id);
                    codePs.executeUpdate();
                }
                conn.commit();
                customer.setId(id);
                customer.setCustomerCode(code);
                return id;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void update(Customer customer) throws SQLException {
        String sql = "UPDATE customers SET full_name = ?, nic_number = ?, contact_number = ?, address = ?, area_id = ?, registration_date = ? "
                + "WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, customer.getFullName());
            ps.setString(2, customer.getNicNumber());
            ps.setString(3, customer.getContactNumber());
            ps.setString(4, customer.getAddress());
            ps.setInt(5, customer.getAreaId());
            ps.setDate(6, customer.getRegistrationDate());
            ps.setInt(7, customer.getId());
            ps.executeUpdate();
        }
    }

    public boolean hasLinkedRecords(int customerId) throws SQLException {
        String sql = "SELECT (SELECT COUNT(*) FROM gold_details WHERE customer_id = ?) + "
                + "(SELECT COUNT(*) FROM payment_plans WHERE customer_id = ?) + "
                + "(SELECT COUNT(*) FROM transactions WHERE customer_id = ?) AS cnt";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setInt(2, customerId);
            ps.setInt(3, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt("cnt") > 0;
            }
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM customers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }
}
