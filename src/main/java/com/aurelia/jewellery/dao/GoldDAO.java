package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class GoldDAO {

    private GoldDetail mapRow(ResultSet rs) throws SQLException {
        GoldDetail g = new GoldDetail();
        g.setId(rs.getInt("id"));
        g.setGoldCode(rs.getString("gold_code"));
        g.setCustomerId(rs.getInt("customer_id"));
        g.setCustomerName(rs.getString("customer_name"));
        g.setCustomerCode(rs.getString("customer_code"));
        g.setGoldType(rs.getString("gold_type"));
        g.setGoldModel(rs.getString("gold_model"));
        g.setGoldWeight(rs.getBigDecimal("gold_weight"));
        g.setPricePerGram(rs.getBigDecimal("price_per_gram"));
        int tp = rs.getInt("time_period");
        g.setTimePeriod(rs.wasNull() ? 6 : tp);
        g.setStartDate(rs.getDate("start_date"));
        g.setTotalGoldPrice(rs.getBigDecimal("total_gold_price"));
        g.setNotes(rs.getString("notes"));
        g.setCreatedAt(rs.getTimestamp("created_at"));
        return g;
    }

    public List<GoldDetail> findAll(String search, String goldType) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT g.*, c.full_name AS customer_name, c.customer_code "
                + "FROM gold_details g "
                + "JOIN customers c ON g.customer_id = c.id "
                + "WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (g.gold_code LIKE ? OR c.full_name LIKE ? OR c.customer_code LIKE ? OR g.gold_model LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (goldType != null && !goldType.isBlank()) {
            sql.append(" AND g.gold_type = ?");
            params.add(goldType.trim());
        }
        sql.append(" ORDER BY g.id DESC");

        List<GoldDetail> list = new ArrayList<>();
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

    public List<GoldDetail> findAvailableForPlan(Integer includeGoldId) throws SQLException {
        String sql = includeGoldId == null
                ? "SELECT g.*, c.full_name AS customer_name, c.customer_code "
                  + "FROM gold_details g JOIN customers c ON g.customer_id = c.id "
                  + "WHERE NOT EXISTS (SELECT 1 FROM payment_plans p WHERE p.gold_id = g.id AND p.payment_status <> 'CANCELLED') "
                  + "ORDER BY g.id DESC"
                : "SELECT g.*, c.full_name AS customer_name, c.customer_code "
                  + "FROM gold_details g JOIN customers c ON g.customer_id = c.id "
                  + "WHERE NOT EXISTS (SELECT 1 FROM payment_plans p WHERE p.gold_id = g.id AND p.payment_status <> 'CANCELLED') "
                  + "OR g.id = ? ORDER BY g.id DESC";
        List<GoldDetail> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (includeGoldId != null) {
                ps.setInt(1, includeGoldId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<GoldDetail> findByCustomerId(int customerId) throws SQLException {
        String sql = "SELECT g.*, c.full_name AS customer_name, c.customer_code "
                + "FROM gold_details g "
                + "JOIN customers c ON g.customer_id = c.id "
                + "WHERE g.customer_id = ? ORDER BY g.id DESC";
        List<GoldDetail> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public GoldDetail findById(int id) throws SQLException {
        String sql = "SELECT g.*, c.full_name AS customer_name, c.customer_code "
                + "FROM gold_details g "
                + "JOIN customers c ON g.customer_id = c.id "
                + "WHERE g.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public int insert(GoldDetail gold) throws SQLException {
        String insertSql = "INSERT INTO gold_details (gold_code, customer_id, gold_type, gold_model, gold_weight, price_per_gram, time_period, start_date, total_gold_price, notes) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String codeSql = "UPDATE gold_details SET gold_code = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 8));
                ps.setInt(2, gold.getCustomerId());
                ps.setString(3, gold.getGoldType());
                ps.setString(4, gold.getGoldModel());
                ps.setBigDecimal(5, gold.getGoldWeight());
                ps.setBigDecimal(6, gold.getPricePerGram());
                ps.setInt(7, gold.getTimePeriod());
                ps.setDate(8, gold.getStartDate());
                ps.setBigDecimal(9, gold.getTotalGoldPrice());
                ps.setString(10, gold.getNotes());
                ps.executeUpdate();

                int id;
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to retrieve generated gold ID.");
                    }
                    id = keys.getInt(1);
                }
                String code = String.format("GLD-%04d", id);
                try (PreparedStatement codePs = conn.prepareStatement(codeSql)) {
                    codePs.setString(1, code);
                    codePs.setInt(2, id);
                    codePs.executeUpdate();
                }
                conn.commit();
                gold.setId(id);
                gold.setGoldCode(code);
                return id;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void update(GoldDetail gold) throws SQLException {
        String sql = "UPDATE gold_details SET customer_id = ?, gold_type = ?, gold_model = ?, gold_weight = ?, "
                + "price_per_gram = ?, time_period = ?, start_date = ?, total_gold_price = ?, notes = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, gold.getCustomerId());
            ps.setString(2, gold.getGoldType());
            ps.setString(3, gold.getGoldModel());
            ps.setBigDecimal(4, gold.getGoldWeight());
            ps.setBigDecimal(5, gold.getPricePerGram());
            ps.setInt(6, gold.getTimePeriod());
            ps.setDate(7, gold.getStartDate());
            ps.setBigDecimal(8, gold.getTotalGoldPrice());
            ps.setString(9, gold.getNotes());
            ps.setInt(10, gold.getId());
            ps.executeUpdate();
        }
    }

    public boolean hasPaymentPlans(int goldId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM payment_plans WHERE gold_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, goldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM gold_details WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }
}
