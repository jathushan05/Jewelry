package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.Area;
import com.aurelia.jewellery.model.AreaAnalytics;
import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class AreaDAO {

    public List<Area> findAll() throws SQLException {
        String sql = "SELECT a.*, COUNT(c.id) AS customer_count "
                + "FROM areas a LEFT JOIN customers c ON c.area_id = a.id "
                + "GROUP BY a.id ORDER BY a.area_name ASC";
        List<Area> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Area area = new Area();
                area.setId(rs.getInt("id"));
                area.setAreaName(rs.getString("area_name"));
                area.setDescription(rs.getString("description"));
                area.setCreatedAt(rs.getTimestamp("created_at"));
                area.setCustomerCount(rs.getInt("customer_count"));
                list.add(area);
            }
        }
        return list;
    }

    public Area findById(int id) throws SQLException {
        String sql = "SELECT a.*, COUNT(c.id) AS customer_count "
                + "FROM areas a LEFT JOIN customers c ON c.area_id = a.id "
                + "WHERE a.id = ? GROUP BY a.id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Area area = new Area();
                    area.setId(rs.getInt("id"));
                    area.setAreaName(rs.getString("area_name"));
                    area.setDescription(rs.getString("description"));
                    area.setCreatedAt(rs.getTimestamp("created_at"));
                    area.setCustomerCount(rs.getInt("customer_count"));
                    return area;
                }
                return null;
            }
        }
    }

    public boolean existsByName(String areaName, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT COUNT(*) FROM areas WHERE LOWER(area_name) = LOWER(?)"
                : "SELECT COUNT(*) FROM areas WHERE LOWER(area_name) = LOWER(?) AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, areaName);
            if (excludeId != null) {
                ps.setInt(2, excludeId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public int insert(Area area) throws SQLException {
        String sql = "INSERT INTO areas (area_name, description) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, area.getAreaName());
            ps.setString(2, area.getDescription());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    area.setId(id);
                    return id;
                }
            }
        }
        return 0;
    }

    public void update(Area area) throws SQLException {
        String sql = "UPDATE areas SET area_name = ?, description = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, area.getAreaName());
            ps.setString(2, area.getDescription());
            ps.setInt(3, area.getId());
            ps.executeUpdate();
        }
    }

    public int countCustomersByArea(int areaId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM customers WHERE area_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, areaId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM areas WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public List<AreaAnalytics> getAreaAnalytics() throws SQLException {
        String sql = "SELECT a.id AS area_id, a.area_name, a.description, "
                + "COUNT(DISTINCT c.id) AS customer_count, "
                + "COALESCE(SUM(t.amount), 0) AS total_revenue, "
                + "COALESCE(SUM(CASE WHEN YEAR(t.payment_date) = YEAR(CURDATE()) "
                + "AND MONTH(t.payment_date) = MONTH(CURDATE()) THEN t.amount ELSE 0 END), 0) AS monthly_revenue, "
                + "COUNT(t.id) AS transaction_count "
                + "FROM areas a "
                + "LEFT JOIN customers c ON c.area_id = a.id "
                + "LEFT JOIN transactions t ON t.customer_id = c.id "
                + "GROUP BY a.id, a.area_name, a.description "
                + "ORDER BY total_revenue DESC, customer_count DESC, a.area_name ASC";
        List<AreaAnalytics> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                AreaAnalytics aa = new AreaAnalytics();
                aa.setAreaId(rs.getInt("area_id"));
                aa.setAreaName(rs.getString("area_name"));
                aa.setDescription(rs.getString("description"));
                aa.setCustomerCount(rs.getInt("customer_count"));
                aa.setTotalRevenue(rs.getBigDecimal("total_revenue"));
                aa.setMonthlyRevenue(rs.getBigDecimal("monthly_revenue"));
                aa.setTransactionCount(rs.getInt("transaction_count"));
                list.add(aa);
            }
        }
        return list;
    }
}
