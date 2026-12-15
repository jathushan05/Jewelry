package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.PawnLegalAction;
import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class PawnLegalDAO {

    public List<PawnLegalAction> findByPawnId(int pawnId) throws SQLException {
        String sql = "SELECT la.*, pa.pawn_ticket_number, u.full_name AS changed_by_name "
                + "FROM pawn_legal_actions la "
                + "JOIN pawn_agreements pa ON la.pawn_id = pa.id "
                + "LEFT JOIN users u ON la.changed_by = u.id "
                + "WHERE la.pawn_id = ? ORDER BY la.created_at DESC, la.id DESC";
        List<PawnLegalAction> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pawnId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<PawnLegalAction> findRecent(int limit) throws SQLException {
        String sql = "SELECT la.*, pa.pawn_ticket_number, u.full_name AS changed_by_name "
                + "FROM pawn_legal_actions la "
                + "JOIN pawn_agreements pa ON la.pawn_id = pa.id "
                + "LEFT JOIN users u ON la.changed_by = u.id "
                + "WHERE la.new_status NOT IN ('REDEEMED', 'CLOSED_AFTER_SETTLEMENT') "
                + "ORDER BY la.created_at DESC, la.id DESC LIMIT ?";
        List<PawnLegalAction> list = new ArrayList<>();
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

    public void recordLegalAction(PawnLegalAction action) throws SQLException {
        String lockSql = "SELECT pawn_status FROM pawn_agreements WHERE id = ? FOR UPDATE";
        String insertSql = "INSERT INTO pawn_legal_actions (pawn_id, previous_status, new_status, notice_date, notice_type, "
                + "notice_reference, notice_delivery_status, legal_review_status, auction_approved, auction_date, auction_amount, "
                + "settlement_details, action_notes, changed_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String updatePawnSql = "UPDATE pawn_agreements SET pawn_status = ? WHERE id = ?";
        String updateCustodySql = "UPDATE gold_custody SET packet_status = ?, released_by = ?, handover_date = CURDATE() WHERE pawn_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String prevStatus;
                try (PreparedStatement lockPs = conn.prepareStatement(lockSql)) {
                    lockPs.setInt(1, action.getPawnId());
                    try (ResultSet rs = lockPs.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Pawn agreement not found.");
                        }
                        prevStatus = rs.getString("pawn_status");
                    }
                }

                if ("REDEEMED".equals(prevStatus) || "AUCTIONED".equals(prevStatus)
                        || "SHOP_OWNED".equals(prevStatus)) {
                    throw new IllegalArgumentException("Cannot alter legal status of an already closed pledge (" + prevStatus + ").");
                }
                if ("AUCTIONED".equals(action.getNewStatus()) && !action.isAuctionApproved()) {
                    throw new IllegalArgumentException("Admin auction approval is required before marking a pledge as AUCTIONED.");
                }

                try (PreparedStatement insPs = conn.prepareStatement(insertSql)) {
                    insPs.setInt(1, action.getPawnId());
                    insPs.setString(2, prevStatus);
                    insPs.setString(3, action.getNewStatus());
                    if (action.getNoticeDate() != null) {
                        insPs.setDate(4, action.getNoticeDate());
                    } else {
                        insPs.setNull(4, Types.DATE);
                    }
                    insPs.setString(5, action.getNoticeType());
                    insPs.setString(6, action.getNoticeReference());
                    insPs.setString(7, action.getNoticeDeliveryStatus());
                    insPs.setString(8, action.getLegalReviewStatus());
                    insPs.setBoolean(9, action.isAuctionApproved());
                    if (action.getAuctionDate() != null) {
                        insPs.setDate(10, action.getAuctionDate());
                    } else {
                        insPs.setNull(10, Types.DATE);
                    }
                    if (action.getAuctionAmount() != null) {
                        insPs.setBigDecimal(11, action.getAuctionAmount());
                    } else {
                        insPs.setNull(11, Types.DECIMAL);
                    }
                    insPs.setString(12, action.getSettlementDetails());
                    insPs.setString(13, action.getActionNotes());
                    if (action.getChangedBy() != null) {
                        insPs.setInt(14, action.getChangedBy());
                    } else {
                        insPs.setNull(14, Types.INTEGER);
                    }
                    insPs.executeUpdate();
                }

                try (PreparedStatement updPs = conn.prepareStatement(updatePawnSql)) {
                    updPs.setString(1, action.getNewStatus());
                    updPs.setInt(2, action.getPawnId());
                    updPs.executeUpdate();
                }

                if ("AUCTIONED".equals(action.getNewStatus())) {
                    try (PreparedStatement cPs = conn.prepareStatement(updateCustodySql)) {
                        cPs.setString(1, "AUCTION_DISPOSED");
                        if (action.getChangedBy() != null) {
                            cPs.setInt(2, action.getChangedBy());
                        } else {
                            cPs.setNull(2, Types.INTEGER);
                        }
                        cPs.setInt(3, action.getPawnId());
                        cPs.executeUpdate();
                    }
                } else if ("CLOSED_AFTER_SETTLEMENT".equals(action.getNewStatus())) {
                    try (PreparedStatement cPs = conn.prepareStatement(updateCustodySql)) {
                        cPs.setString(1, "RELEASED");
                        if (action.getChangedBy() != null) {
                            cPs.setInt(2, action.getChangedBy());
                        } else {
                            cPs.setNull(2, Types.INTEGER);
                        }
                        cPs.setInt(3, action.getPawnId());
                        cPs.executeUpdate();
                    }
                }

                conn.commit();
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                if (ex instanceof RuntimeException runEx) {
                    throw runEx;
                }
                throw new SQLException("Legal action failed", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    private PawnLegalAction mapRow(ResultSet rs) throws SQLException {
        PawnLegalAction a = new PawnLegalAction();
        a.setId(rs.getInt("id"));
        a.setPawnId(rs.getInt("pawn_id"));
        a.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
        a.setPreviousStatus(rs.getString("previous_status"));
        a.setNewStatus(rs.getString("new_status"));
        a.setNoticeDate(rs.getDate("notice_date"));
        a.setNoticeType(rs.getString("notice_type"));
        a.setNoticeReference(rs.getString("notice_reference"));
        a.setNoticeDeliveryStatus(rs.getString("notice_delivery_status"));
        a.setLegalReviewStatus(rs.getString("legal_review_status"));
        a.setAuctionApproved(rs.getBoolean("auction_approved"));
        a.setAuctionDate(rs.getDate("auction_date"));
        a.setAuctionAmount(rs.getBigDecimal("auction_amount"));
        a.setSettlementDetails(rs.getString("settlement_details"));
        a.setActionNotes(rs.getString("action_notes"));
        int changedBy = rs.getInt("changed_by");
        a.setChangedBy(rs.wasNull() ? null : changedBy);
        a.setChangedByName(rs.getString("changed_by_name"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        return a;
    }
}
