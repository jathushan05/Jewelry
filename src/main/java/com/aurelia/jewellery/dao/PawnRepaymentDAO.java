package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PawnRepayment;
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

public class PawnRepaymentDAO {

    private static final String BASE_SELECT =
            "SELECT r.*, pa.pawn_ticket_number, pa.pawn_date, c.full_name AS customer_name, c.customer_code, u.full_name AS received_by_name "
            + "FROM pawn_repayments r "
            + "JOIN pawn_agreements pa ON r.pawn_id = pa.id "
            + "JOIN customers c ON r.customer_id = c.id "
            + "LEFT JOIN users u ON r.received_by = u.id ";

    private PawnRepayment mapRow(ResultSet rs) throws SQLException {
        PawnRepayment r = new PawnRepayment();
        r.setId(rs.getInt("id"));
        r.setReceiptNumber(rs.getString("receipt_number"));
        r.setPawnId(rs.getInt("pawn_id"));
        r.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
        r.setCustomerId(rs.getInt("customer_id"));
        r.setCustomerName(rs.getString("customer_name"));
        r.setCustomerCode(rs.getString("customer_code"));
        r.setPawnDate(rs.getDate("pawn_date"));
        r.setPaymentDate(rs.getDate("payment_date"));
        r.setPaymentType(rs.getString("payment_type"));
        r.setPrincipalPaid(rs.getBigDecimal("principal_paid"));
        r.setInterestPaid(rs.getBigDecimal("interest_paid"));
        r.setLateCharges(rs.getBigDecimal("late_charges"));
        r.setTotalAmountPaid(rs.getBigDecimal("total_amount_paid"));
        r.setPaymentMethod(rs.getString("payment_method"));
        r.setReferenceNumber(rs.getString("reference_number"));
        r.setRemarks(rs.getString("remarks"));
        int recBy = rs.getInt("received_by");
        r.setReceivedBy(rs.wasNull() ? null : recBy);
        r.setReceivedByName(rs.getString("received_by_name"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        return r;
    }

    public List<PawnRepayment> findAll(String search, String fromDate, String toDate) throws SQLException {
        return findAll(search, fromDate, toDate, null);
    }

    public List<PawnRepayment> findAll(String search, String fromDate, String toDate, String sortBy) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (r.receipt_number LIKE ? OR pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR c.nic_number LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (fromDate != null && !fromDate.isBlank()) {
            sql.append(" AND r.payment_date >= ?");
            params.add(Date.valueOf(fromDate.trim()));
        }
        if (toDate != null && !toDate.isBlank()) {
            sql.append(" AND r.payment_date <= ?");
            params.add(Date.valueOf(toDate.trim()));
        }
        String order = "date_asc".equalsIgnoreCase(sortBy)
                ? "r.payment_date ASC, r.id ASC"
                : "r.payment_date DESC, r.id DESC";
        sql.append(" ORDER BY ").append(order);

        List<PawnRepayment> list = new ArrayList<>();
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

    public List<PawnRepayment> findByPawnId(int pawnId) throws SQLException {
        String sql = BASE_SELECT + "WHERE r.pawn_id = ? ORDER BY r.payment_date DESC, r.id DESC";
        List<PawnRepayment> list = new ArrayList<>();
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

    public PawnRepayment findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE r.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /**
     * Records a pawn repayment inside an atomic JDBC transaction with row-level locking.
     * Prevents overpayment against outstanding principal + outstanding interest + late charges.
     */
    public int recordRepayment(PawnRepayment repayment) throws SQLException {
        String lockSql = "SELECT * FROM pawn_agreements WHERE id = ? FOR UPDATE";
        String insertSql = "INSERT INTO pawn_repayments (receipt_number, pawn_id, customer_id, payment_date, payment_type, "
                + "principal_paid, interest_paid, late_charges, total_amount_paid, payment_method, reference_number, remarks, received_by, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String updateReceiptSql = "UPDATE pawn_repayments SET receipt_number = ? WHERE id = ?";
        String updatePawnSql = "UPDATE pawn_agreements SET outstanding_principal = ?, interest_paid = ?, late_charges_paid = ?, "
                + "due_date = ?, pawn_status = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                PawnAgreement pawn = new PawnAgreement();
                try (PreparedStatement lockPs = conn.prepareStatement(lockSql)) {
                    lockPs.setInt(1, repayment.getPawnId());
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
                        try {
                            BigDecimal fm7 = rs.getBigDecimal("first_month_7d_rate");
                            pawn.setFirstMonth7dRate(fm7 != null ? fm7 : new BigDecimal("1.00"));
                            pawn.setUseFirstMonthRule(rs.getBoolean("use_first_month_rule"));
                            pawn.setSlabRatesJson(rs.getString("slab_rates"));
                        } catch (SQLException ignored) {
                            pawn.setFirstMonth7dRate(new BigDecimal("1.00"));
                            pawn.setUseFirstMonthRule(true);
                        }
                        pawn.setInterestRateType(rs.getString("interest_rate_type"));
                        pawn.setInterestMethod(rs.getString("interest_method"));
                        pawn.setDayCountConvention(rs.getString("day_count_convention"));
                        pawn.setMinInterestMonths(rs.getInt("min_interest_months"));
                        pawn.setGracePeriodDays(rs.getInt("grace_period_days"));
                        pawn.setRoundingRule(rs.getString("rounding_rule"));
                        pawn.setLateFeeRate(rs.getBigDecimal("late_fee_rate"));
                        pawn.setLoanDurationMonths(rs.getInt("loan_duration_months"));
                        pawn.setInterestPaid(rs.getBigDecimal("interest_paid"));
                        pawn.setLateChargesPaid(rs.getBigDecimal("late_charges_paid"));
                        pawn.setPawnStatus(rs.getString("pawn_status"));
                    }
                }

                if ("REDEEMED".equals(pawn.getPawnStatus()) || "AUCTIONED".equals(pawn.getPawnStatus())
                        || "CLOSED_AFTER_SETTLEMENT".equals(pawn.getPawnStatus())
                        || "SHOP_OWNED".equals(pawn.getPawnStatus())) {
                    throw new IllegalArgumentException("This pawn agreement is already closed (" + pawn.getPawnStatus() + ").");
                }

                LocalDate payDate = repayment.getPaymentDate().toLocalDate();
                InterestCalculatorUtil.InterestBreakdown bd = InterestCalculatorUtil.calculate(pawn, payDate);

                if (repayment.getPrincipalPaid().compareTo(pawn.getOutstandingPrincipal()) > 0) {
                    throw new IllegalArgumentException("Principal payment (" + repayment.getPrincipalPaid()
                            + ") cannot exceed outstanding principal (" + pawn.getOutstandingPrincipal() + ").");
                }
                BigDecimal maxPrincipalAndInterest = pawn.getOutstandingPrincipal().add(bd.outstandingInterest());
                if (repayment.getPrincipalPaid().add(repayment.getInterestPaid()).compareTo(maxPrincipalAndInterest) > 0) {
                    throw new IllegalArgumentException("Principal + interest payment cannot exceed outstanding principal + interest (" + maxPrincipalAndInterest + ").");
                }

                repayment.setCustomerId(pawn.getCustomerId());

                int repayId;
                try (PreparedStatement insPs = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                    insPs.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 10));
                    insPs.setInt(2, repayment.getPawnId());
                    insPs.setInt(3, pawn.getCustomerId());
                    insPs.setDate(4, repayment.getPaymentDate());
                    insPs.setString(5, repayment.getPaymentType());
                    insPs.setBigDecimal(6, repayment.getPrincipalPaid());
                    insPs.setBigDecimal(7, repayment.getInterestPaid());
                    insPs.setBigDecimal(8, repayment.getLateCharges());
                    insPs.setBigDecimal(9, repayment.getTotalAmountPaid());
                    insPs.setString(10, repayment.getPaymentMethod());
                    insPs.setString(11, repayment.getReferenceNumber());
                    insPs.setString(12, repayment.getRemarks());
                    if (repayment.getReceivedBy() != null) {
                        insPs.setInt(13, repayment.getReceivedBy());
                    } else {
                        insPs.setNull(13, Types.INTEGER);
                    }
                    // Save the exact date AND time the payment was recorded
                    java.sql.Timestamp paidAt = java.sql.Timestamp.from(java.time.Instant.now());
                    insPs.setTimestamp(14, paidAt);
                    repayment.setCreatedAt(paidAt);
                    insPs.executeUpdate();
                    try (ResultSet keys = insPs.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Failed to retrieve repayment ID.");
                        }
                        repayId = keys.getInt(1);
                    }
                }

                String receiptNum = String.format("PRP-%d-%04d", payDate.getYear(), repayId);
                try (PreparedStatement recPs = conn.prepareStatement(updateReceiptSql)) {
                    recPs.setString(1, receiptNum);
                    recPs.setInt(2, repayId);
                    recPs.executeUpdate();
                }

                BigDecimal newPrincipal = pawn.getOutstandingPrincipal().subtract(repayment.getPrincipalPaid()).max(BigDecimal.ZERO);
                BigDecimal newInterestPaid = pawn.getInterestPaid().add(repayment.getInterestPaid());
                BigDecimal newLatePaid = pawn.getLateChargesPaid().add(repayment.getLateCharges());

                Date newDueDate = pawn.getDueDate();
                if ("RENEWAL".equalsIgnoreCase(repayment.getPaymentType())) {
                    newDueDate = Date.valueOf(pawn.getDueDate().toLocalDate().plusMonths(pawn.getLoanDurationMonths()));
                }

                String newStatus = pawn.getPawnStatus();
                boolean fullySettled = newPrincipal.compareTo(BigDecimal.ZERO) == 0
                        && bd.outstandingInterest().subtract(repayment.getInterestPaid()).compareTo(BigDecimal.ZERO) <= 0;
                if (fullySettled || "FULL".equalsIgnoreCase(repayment.getPaymentType())) {
                    newStatus = "REDEEMED";
                } else if ("ACTIVE".equals(newStatus) || "DUE_SOON".equals(newStatus)) {
                    newStatus = "PARTIALLY_PAID";
                }

                try (PreparedStatement updPs = conn.prepareStatement(updatePawnSql)) {
                    updPs.setBigDecimal(1, newPrincipal);
                    updPs.setBigDecimal(2, newInterestPaid);
                    updPs.setBigDecimal(3, newLatePaid);
                    updPs.setDate(4, newDueDate);
                    updPs.setString(5, newStatus);
                    updPs.setInt(6, pawn.getId());
                    updPs.executeUpdate();
                }

                if ("REDEEMED".equals(newStatus)) {
                    String custName = "Customer";
                    try (PreparedStatement cPs = conn.prepareStatement("SELECT full_name FROM customers WHERE id = ?")) {
                        cPs.setInt(1, pawn.getCustomerId());
                        try (ResultSet cRs = cPs.executeQuery()) {
                            if (cRs.next()) {
                                custName = cRs.getString("full_name");
                            }
                        }
                    }

                    String custodySql = "UPDATE gold_custody SET packet_status = 'RELEASED', released_by = ?, handover_date = ? WHERE pawn_id = ?";
                    try (PreparedStatement gcPs = conn.prepareStatement(custodySql)) {
                        if (repayment.getReceivedBy() != null) {
                            gcPs.setInt(1, repayment.getReceivedBy());
                        } else {
                            gcPs.setNull(1, Types.INTEGER);
                        }
                        gcPs.setDate(2, repayment.getPaymentDate());
                        gcPs.setInt(3, pawn.getId());
                        gcPs.executeUpdate();
                    }

                    String redempSql = "INSERT INTO pawn_redemptions (pawn_id, redemption_date, final_principal_paid, final_interest_paid, "
                            + "total_settlement, handed_over_by, received_by_name, confirmation_notes, handover_confirmed, created_at) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?, 'Full repayment paid & gold handed over', TRUE, ?) "
                            + "ON DUPLICATE KEY UPDATE redemption_date = VALUES(redemption_date), final_principal_paid = VALUES(final_principal_paid), "
                            + "final_interest_paid = VALUES(final_interest_paid), total_settlement = VALUES(total_settlement), "
                            + "handed_over_by = VALUES(handed_over_by), received_by_name = VALUES(received_by_name)";
                    try (PreparedStatement rdPs = conn.prepareStatement(redempSql)) {
                        rdPs.setInt(1, pawn.getId());
                        rdPs.setDate(2, repayment.getPaymentDate());
                        rdPs.setBigDecimal(3, repayment.getPrincipalPaid());
                        rdPs.setBigDecimal(4, repayment.getInterestPaid().add(repayment.getLateCharges()));
                        rdPs.setBigDecimal(5, repayment.getTotalAmountPaid());
                        if (repayment.getReceivedBy() != null) {
                            rdPs.setInt(6, repayment.getReceivedBy());
                        } else {
                            rdPs.setNull(6, Types.INTEGER);
                        }
                        rdPs.setString(7, custName);
                        rdPs.setTimestamp(8, repayment.getCreatedAt());
                        rdPs.executeUpdate();
                    }

                }

                conn.commit();
                repayment.setId(repayId);
                repayment.setReceiptNumber(receiptNum);
                return repayId;
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                if (ex instanceof RuntimeException runEx) {
                    throw runEx;
                }
                throw new SQLException("Repayment failed", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}
