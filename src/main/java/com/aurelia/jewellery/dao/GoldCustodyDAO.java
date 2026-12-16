package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.GoldCustody;
import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class GoldCustodyDAO {

    private static final String BASE_SELECT =
            "SELECT gc.*, pa.pawn_ticket_number, pa.pawn_status, pa.loan_amount, pa.due_date, pa.customer_id, pa.gold_id, "
            + "g.gold_type, g.gold_model, g.gold_code, "
            + "c.full_name AS customer_name, c.customer_code, "
            + "u1.full_name AS received_by_name, u2.full_name AS released_by_name "
            + "FROM gold_custody gc "
            + "JOIN pawn_agreements pa ON gc.pawn_id = pa.id "
            + "JOIN gold_details g ON pa.gold_id = g.id "
            + "JOIN customers c ON pa.customer_id = c.id "
            + "LEFT JOIN users u1 ON gc.received_by = u1.id "
            + "LEFT JOIN users u2 ON gc.released_by = u2.id ";

    public List<GoldCustody> findAll(String search, String status) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (gc.packet_number LIKE ? OR pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR gc.locker_number LIKE ? OR gc.storage_location LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (status != null && !status.isBlank()) {
            sql.append(" AND gc.packet_status = ?");
            params.add(status.trim());
        }
        sql.append(" ORDER BY gc.id DESC");

        List<GoldCustody> list = new ArrayList<>();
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

    public List<GoldCustody> findShopOwned(String search) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT)
                .append("WHERE (gc.packet_status = 'SHOP_OWNED' OR pa.pawn_status IN ('SHOP_OWNED', 'AUCTIONED')) ");
        List<Object> params = new ArrayList<>();
        if (search != null && !search.isBlank()) {
            sql.append("AND (gc.packet_number LIKE ? OR pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR g.gold_code LIKE ?) ");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        sql.append("ORDER BY gc.id DESC");
        List<GoldCustody> list = new ArrayList<>();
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

    public GoldCustody findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE gc.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public GoldCustody findByPawnId(int pawnId) throws SQLException {
        String sql = BASE_SELECT + "WHERE gc.pawn_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pawnId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void updateLocationAndPhoto(int id, String storageLocation, String lockerNumber, String goldDescription, String photoPath) throws SQLException {
        String sql = photoPath != null && !photoPath.isBlank()
                ? "UPDATE gold_custody SET storage_location = ?, locker_number = ?, gold_description = ?, gold_photo_path = ? WHERE id = ?"
                : "UPDATE gold_custody SET storage_location = ?, locker_number = ?, gold_description = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, storageLocation);
            ps.setString(2, lockerNumber);
            ps.setString(3, goldDescription);
            if (photoPath != null && !photoPath.isBlank()) {
                ps.setString(4, photoPath);
                ps.setInt(5, id);
            } else {
                ps.setInt(4, id);
            }
            ps.executeUpdate();
        }
    }

    private GoldCustody mapRow(ResultSet rs) throws SQLException {
        GoldCustody gc = new GoldCustody();
        gc.setId(rs.getInt("id"));
        gc.setPacketNumber(rs.getString("packet_number"));
        gc.setPawnId(rs.getInt("pawn_id"));
        gc.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
        gc.setPawnStatus(rs.getString("pawn_status"));
        gc.setCustomerId(rs.getInt("customer_id"));
        gc.setCustomerName(rs.getString("customer_name"));
        gc.setCustomerCode(rs.getString("customer_code"));
        gc.setGoldId(rs.getInt("gold_id"));
        gc.setGoldDescription(rs.getString("gold_description"));
        gc.setGoldPhotoPath(rs.getString("gold_photo_path"));
        gc.setGoldWeight(rs.getBigDecimal("gold_weight"));
        gc.setStorageLocation(rs.getString("storage_location"));
        gc.setLockerNumber(rs.getString("locker_number"));
        gc.setPacketStatus(rs.getString("packet_status"));
        int rec = rs.getInt("received_by");
        gc.setReceivedBy(rs.wasNull() ? null : rec);
        gc.setReceivedByName(rs.getString("received_by_name"));
        int rel = rs.getInt("released_by");
        gc.setReleasedBy(rs.wasNull() ? null : rel);
        gc.setReleasedByName(rs.getString("released_by_name"));
        gc.setHandoverDate(rs.getDate("handover_date"));
        gc.setCreatedAt(rs.getTimestamp("created_at"));
        gc.setGoldType(rs.getString("gold_type"));
        gc.setGoldModel(rs.getString("gold_model"));
        gc.setGoldCode(rs.getString("gold_code"));
        gc.setLoanAmount(rs.getBigDecimal("loan_amount"));
        gc.setDueDate(rs.getDate("due_date"));
        return gc;
    }
}
