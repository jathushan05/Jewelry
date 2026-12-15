package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PawnRedemption;
import com.aurelia.jewellery.util.DBConnection;
import com.aurelia.jewellery.util.InterestCalculatorUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class PawnRedemptionDAO {

    public List<PawnRedemption> findAllRedemptions() throws SQLException {
        String sql = "SELECT r.*, pa.pawn_ticket_number, pa.pawn_date, c.full_name AS customer_name, c.customer_code, "
                + "g.gold_code, g.gold_type, g.gold_model, g.gold_weight, u.full_name AS handed_over_by_name "
                + "FROM pawn_redemptions r "
                + "JOIN pawn_agreements pa ON r.pawn_id = pa.id "
                + "JOIN customers c ON pa.customer_id = c.id "
                + "JOIN gold_details g ON pa.gold_id = g.id "
                + "LEFT JOIN users u ON r.handed_over_by = u.id "
                + "ORDER BY r.redemption_date DESC, r.id DESC";
        List<PawnRedemption> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                PawnRedemption r = new PawnRedemption();
                r.setId(rs.getInt("id"));
                r.setPawnId(rs.getInt("pawn_id"));
                r.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
                r.setCustomerName(rs.getString("customer_name"));
                r.setCustomerCode(rs.getString("customer_code"));
                r.setGoldCode(rs.getString("gold_code"));
                r.setGoldType(rs.getString("gold_type"));
                r.setGoldModel(rs.getString("gold_model"));
                r.setGoldWeight(rs.getBigDecimal("gold_weight"));
                r.setPawnDate(rs.getDate("pawn_date"));
                r.setRedemptionDate(rs.getDate("redemption_date"));
                r.setFinalPrincipalPaid(rs.getBigDecimal("final_principal_paid"));
                r.setFinalInterestPaid(rs.getBigDecimal("final_interest_paid"));
                r.setTotalSettlement(rs.getBigDecimal("total_settlement"));
                int handedBy = rs.getInt("handed_over_by");
                r.setHandedOverBy(rs.wasNull() ? null : handedBy);
                r.setHandedOverByName(rs.getString("handed_over_by_name"));
                r.setReceivedByName(rs.getString("received_by_name"));
                r.setConfirmationNotes(rs.getString("confirmation_notes"));
                r.setHandoverConfirmed(rs.getBoolean("handover_confirmed"));
                r.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(r);
            }
        }
        return list;
    }

    public PawnRedemption findByPawnId(int pawnId) throws SQLException {
        String sql = "SELECT r.*, pa.pawn_ticket_number, u.full_name AS handed_over_by_name "
                + "FROM pawn_redemptions r "
                + "JOIN pawn_agreements pa ON r.pawn_id = pa.id "
                + "LEFT JOIN users u ON r.handed_over_by = u.id "
                + "WHERE r.pawn_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pawnId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                PawnRedemption r = new PawnRedemption();
                r.setId(rs.getInt("id"));
                r.setPawnId(rs.getInt("pawn_id"));
                r.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
                r.setRedemptionDate(rs.getDate("redemption_date"));
                r.setFinalPrincipalPaid(rs.getBigDecimal("final_principal_paid"));
                r.setFinalInterestPaid(rs.getBigDecimal("final_interest_paid"));
                r.setTotalSettlement(rs.getBigDecimal("total_settlement"));
                int handedBy = rs.getInt("handed_over_by");
                r.setHandedOverBy(rs.wasNull() ? null : handedBy);
                r.setHandedOverByName(rs.getString("handed_over_by_name"));
                r.setReceivedByName(rs.getString("received_by_name"));
                r.setConfirmationNotes(rs.getString("confirmation_notes"));
                r.setHandoverConfirmed(rs.getBoolean("handover_confirmed"));
                r.setCreatedAt(rs.getTimestamp("created_at"));
                return r;
            }
        }
    }

    /**
     * Removes gold handover/redemption for a pawn while leaving repayment receipts unchanged.
     * Gold returns to shop custody. The pawn stays closed as REDEEMED.
     */
    public void deleteGoldRedemptionByPawnId(int pawnId) throws SQLException {
        String deleteSql = "DELETE FROM pawn_redemptions WHERE pawn_id = ?";
        String custodySql = "UPDATE gold_custody SET packet_status = 'IN_CUSTODY', handover_date = NULL, released_by = NULL WHERE pawn_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int deleted;
                try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                    ps.setInt(1, pawnId);
                    deleted = ps.executeUpdate();
                }
                if (deleted == 0) {
                    throw new IllegalArgumentException("No gold redemption record exists for this repayment.");
                }
                try (PreparedStatement gc = conn.prepareStatement(custodySql)) {
                    gc.setInt(1, pawnId);
                    gc.executeUpdate();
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
                throw new SQLException("Unable to delete gold redemption.", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void closePawnAlreadyRedeemed(int pawnId, Integer staffId) throws SQLException {
        String updatePawnSql = "UPDATE pawn_agreements SET pawn_status = 'REDEEMED', outstanding_principal = 0.00 "
                + "WHERE id = ? AND pawn_status NOT IN ('REDEEMED', 'CLOSED_AFTER_SETTLEMENT', 'AUCTIONED', 'SHOP_OWNED')";
        String updateCustodySql = "UPDATE gold_custody SET packet_status = 'RELEASED', released_by = ?, handover_date = CURDATE() "
                + "WHERE pawn_id = ? AND packet_status <> 'RELEASED'";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(updatePawnSql)) {
                ps.setInt(1, pawnId);
                ps.executeUpdate();
            }
            try (PreparedStatement gc = conn.prepareStatement(updateCustodySql)) {
                if (staffId != null) {
                    gc.setInt(1, staffId);
                } else {
                    gc.setNull(1, Types.INTEGER);
                }
                gc.setInt(2, pawnId);
                gc.executeUpdate();
            }
        }
    }

    /**
     * Atomically verifies full settlement, records final payment if needed,
     * confirms gold handover, marks pawn REDEEMED, and releases gold custody.
     */
    public int redeemPawn(int pawnId, Date redemptionDate, BigDecimal paymentAmount,
                          String paymentMethod, String referenceNumber,
                          Integer handedOverBy, String receivedByName,
                          String confirmationNotes, boolean handoverConfirmed) throws SQLException {
        if (!handoverConfirmed) {
            throw new IllegalArgumentException("Gold handover confirmation checkbox must be checked before completing redemption.");
        }

        String lockSql = "SELECT * FROM pawn_agreements WHERE id = ? FOR UPDATE";
        String insertRepaySql = "INSERT INTO pawn_repayments (receipt_number, pawn_id, customer_id, payment_date, payment_type, "
                + "principal_paid, interest_paid, late_charges, total_amount_paid, payment_method, reference_number, remarks, received_by, created_at) "
                + "VALUES (?, ?, ?, ?, 'FULL', ?, ?, ?, ?, ?, ?, 'Final redemption settlement', ?, ?)";
        String updateReceiptSql = "UPDATE pawn_repayments SET receipt_number = ? WHERE id = ?";
        String insertRedempSql = "INSERT INTO pawn_redemptions (pawn_id, redemption_date, final_principal_paid, final_interest_paid, "
                + "total_settlement, handed_over_by, received_by_name, confirmation_notes, handover_confirmed, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, TRUE, ?)";
        String updatePawnSql = "UPDATE pawn_agreements SET outstanding_principal = 0.00, interest_paid = ?, late_charges_paid = ?, pawn_status = 'REDEEMED' WHERE id = ?";
        String updateCustodySql = "UPDATE gold_custody SET packet_status = 'RELEASED', released_by = ?, handover_date = ? WHERE pawn_id = ?";

        final java.sql.Timestamp nowTs = java.sql.Timestamp.from(java.time.Instant.now());
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                PawnAgreement pawn = new PawnAgreement();
                try (PreparedStatement lockPs = conn.prepareStatement(lockSql)) {
                    lockPs.setInt(1, pawnId);
                    try (ResultSet rs = lockPs.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Pawn agreement not found.");
                        }
                        pawn.setId(rs.getInt("id"));
                        pawn.setCustomerId(rs.getInt("customer_id"));
                        pawn.setPawnDate(rs.getDate("pawn_date"));
                        pawn.setDueDate(rs.getDate("due_date"));
                        pawn.setLoanAmount(rs.getBigDecimal("loan_amount"));
                        pawn.setOutstandingPrincipal(rs.getBigDecimal("outstanding_principal"));
                        pawn.setInterestRate(rs.getBigDecimal("interest_rate"));
                        pawn.setInterestRateType(rs.getString("interest_rate_type"));
                        pawn.setInterestMethod(rs.getString("interest_method"));
                        pawn.setDayCountConvention(rs.getString("day_count_convention"));
                        pawn.setMinInterestMonths(rs.getInt("min_interest_months"));
                        pawn.setGracePeriodDays(rs.getInt("grace_period_days"));
                        pawn.setRoundingRule(rs.getString("rounding_rule"));
                        pawn.setLateFeeRate(rs.getBigDecimal("late_fee_rate"));
                        pawn.setInterestPaid(rs.getBigDecimal("interest_paid"));
                        pawn.setLateChargesPaid(rs.getBigDecimal("late_charges_paid"));
                        pawn.setPawnStatus(rs.getString("pawn_status"));
                    }
                }

                if ("REDEEMED".equals(pawn.getPawnStatus()) || "AUCTIONED".equals(pawn.getPawnStatus())
                        || "SHOP_OWNED".equals(pawn.getPawnStatus())) {
                    throw new IllegalArgumentException("This pledge is already " + pawn.getPawnStatus() + ".");
                }

                LocalDate rDate = redemptionDate.toLocalDate();
                InterestCalculatorUtil.InterestBreakdown bd = InterestCalculatorUtil.calculate(pawn, rDate);
                BigDecimal totalDue = bd.totalRedemptionDue();
                BigDecimal paidNow = paymentAmount != null ? paymentAmount : BigDecimal.ZERO;

                if (totalDue.compareTo(BigDecimal.ZERO) > 0 && paidNow.compareTo(totalDue) != 0) {
                    throw new IllegalArgumentException("Final payment must equal the exact outstanding redemption amount of "
                            + totalDue + " so the balance becomes zero.");
                }

                BigDecimal finalPrincipal = bd.principal();
                BigDecimal finalInterestAndLate = bd.outstandingInterest().add(bd.lateChargesDue());

                if (paidNow.compareTo(BigDecimal.ZERO) > 0) {
                    int repayId;
                    try (PreparedStatement repPs = conn.prepareStatement(insertRepaySql, Statement.RETURN_GENERATED_KEYS)) {
                        repPs.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 10));
                        repPs.setInt(2, pawnId);
                        repPs.setInt(3, pawn.getCustomerId());
                        repPs.setDate(4, redemptionDate);
                        repPs.setBigDecimal(5, finalPrincipal);
                        repPs.setBigDecimal(6, bd.outstandingInterest());
                        repPs.setBigDecimal(7, bd.lateChargesDue());
                        repPs.setBigDecimal(8, paidNow);
                        repPs.setString(9, paymentMethod != null && !paymentMethod.isBlank() ? paymentMethod : "CASH");
                        repPs.setString(10, referenceNumber);
                        if (handedOverBy != null) {
                            repPs.setInt(11, handedOverBy);
                        } else {
                            repPs.setNull(11, Types.INTEGER);
                        }
                        repPs.setTimestamp(12, nowTs);
                        repPs.executeUpdate();
                        try (ResultSet keys = repPs.getGeneratedKeys()) {
                            if (!keys.next()) {
                                throw new SQLException("Failed to record final repayment.");
                            }
                            repayId = keys.getInt(1);
                        }
                    }
                    String receiptNum = String.format("PRP-%d-%04d", rDate.getYear(), repayId);
                    try (PreparedStatement rUpd = conn.prepareStatement(updateReceiptSql)) {
                        rUpd.setString(1, receiptNum);
                        rUpd.setInt(2, repayId);
                        rUpd.executeUpdate();
                    }
                }

                int redempId;
                try (PreparedStatement insRed = conn.prepareStatement(insertRedempSql, Statement.RETURN_GENERATED_KEYS)) {
                    insRed.setInt(1, pawnId);
                    insRed.setDate(2, redemptionDate);
                    insRed.setBigDecimal(3, finalPrincipal);
                    insRed.setBigDecimal(4, finalInterestAndLate);
                    insRed.setBigDecimal(5, paidNow);
                    if (handedOverBy != null) {
                        insRed.setInt(6, handedOverBy);
                    } else {
                        insRed.setNull(6, Types.INTEGER);
                    }
                    insRed.setString(7, receivedByName);
                    insRed.setString(8, confirmationNotes);
                    insRed.setTimestamp(9, nowTs);
                    insRed.executeUpdate();
                    try (ResultSet keys = insRed.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Failed to record redemption.");
                        }
                        redempId = keys.getInt(1);
                    }
                }

                try (PreparedStatement updPawn = conn.prepareStatement(updatePawnSql)) {
                    updPawn.setBigDecimal(1, pawn.getInterestPaid().add(bd.outstandingInterest()));
                    updPawn.setBigDecimal(2, pawn.getLateChargesPaid().add(bd.lateChargesDue()));
                    updPawn.setInt(3, pawnId);
                    updPawn.executeUpdate();
                }

                try (PreparedStatement updCust = conn.prepareStatement(updateCustodySql)) {
                    if (handedOverBy != null) {
                        updCust.setInt(1, handedOverBy);
                    } else {
                        updCust.setNull(1, Types.INTEGER);
                    }
                    updCust.setDate(2, redemptionDate);
                    updCust.setInt(3, pawnId);
                    updCust.executeUpdate();
                }

                conn.commit();
                return redempId;
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                if (ex instanceof RuntimeException runEx) {
                    throw runEx;
                }
                throw new SQLException("Redemption failed", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}
