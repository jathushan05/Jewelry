package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.Transaction;
import com.aurelia.jewellery.util.DBConnection;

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

public class TransactionDAO {

    private Transaction mapRow(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setId(rs.getInt("id"));
        t.setReceiptNumber(rs.getString("receipt_number"));
        t.setCustomerId(rs.getInt("customer_id"));
        t.setCustomerName(rs.getString("customer_name"));
        t.setCustomerCode(rs.getString("customer_code"));
        t.setCustomerContact(rs.getString("contact_number"));
        t.setAreaName(rs.getString("area_name"));
        t.setPaymentPlanId(rs.getInt("payment_plan_id"));
        t.setPlanCode(rs.getString("plan_code"));
        t.setPlanTotalAmount(rs.getBigDecimal("total_payable_amount"));
        t.setPlanRemainingAfter(rs.getBigDecimal("remaining_balance"));
        t.setPaymentDate(rs.getDate("payment_date"));
        t.setAmount(rs.getBigDecimal("amount"));
        t.setPaymentMethod(rs.getString("payment_method"));
        t.setReferenceNumber(rs.getString("reference_number"));
        t.setRemarks(rs.getString("remarks"));
        int recordedBy = rs.getInt("recorded_by");
        t.setRecordedBy(rs.wasNull() ? null : recordedBy);
        t.setRecordedByName(rs.getString("recorded_by_name"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        return t;
    }

    private static final String BASE_SELECT =
            "SELECT t.*, c.full_name AS customer_name, c.customer_code, c.contact_number, a.area_name, "
            + "p.plan_code, p.total_payable_amount, p.remaining_balance, u.full_name AS recorded_by_name "
            + "FROM transactions t "
            + "JOIN customers c ON t.customer_id = c.id "
            + "JOIN areas a ON c.area_id = a.id "
            + "JOIN payment_plans p ON t.payment_plan_id = p.id "
            + "LEFT JOIN users u ON t.recorded_by = u.id ";

    public List<Transaction> findAll(String search, String method, String fromDate, String toDate) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (t.receipt_number LIKE ? OR c.full_name LIKE ? OR c.customer_code LIKE ? OR p.plan_code LIKE ? OR t.reference_number LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (method != null && !method.isBlank()) {
            sql.append(" AND t.payment_method = ?");
            params.add(method.trim());
        }
        if (fromDate != null && !fromDate.isBlank()) {
            sql.append(" AND t.payment_date >= ?");
            params.add(Date.valueOf(fromDate.trim()));
        }
        if (toDate != null && !toDate.isBlank()) {
            sql.append(" AND t.payment_date <= ?");
            params.add(Date.valueOf(toDate.trim()));
        }
        sql.append(" ORDER BY t.payment_date DESC, t.id DESC");

        List<Transaction> list = new ArrayList<>();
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

    public List<Transaction> findRecent(int limit) throws SQLException {
        String sql = BASE_SELECT + "ORDER BY t.payment_date DESC, t.id DESC LIMIT ?";
        List<Transaction> list = new ArrayList<>();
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

    public List<Transaction> findByCustomerId(int customerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE t.customer_id = ? ORDER BY t.payment_date DESC, t.id DESC";
        List<Transaction> list = new ArrayList<>();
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

    public Transaction findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE t.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /**
     * Records a payment inside an atomic database transaction with row-level locking
     * so concurrent requests cannot overpay a payment plan.
     */
    public int recordPaymentTransaction(Transaction txn) throws SQLException {
        String lockPlanSql = "SELECT id, customer_id, total_payable_amount, paid_amount, remaining_balance, payment_status, end_date "
                + "FROM payment_plans WHERE id = ? FOR UPDATE";
        String insertTxnSql = "INSERT INTO transactions (receipt_number, customer_id, payment_plan_id, payment_date, amount, payment_method, reference_number, remarks, recorded_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String updateReceiptSql = "UPDATE transactions SET receipt_number = ? WHERE id = ?";
        String updatePlanSql = "UPDATE payment_plans SET paid_amount = ?, remaining_balance = ?, payment_status = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int planCustomerId;
                BigDecimal totalPayable;
                BigDecimal paidAmount;
                BigDecimal remainingBalance;
                String currentStatus;
                Date endDate;

                try (PreparedStatement lockPs = conn.prepareStatement(lockPlanSql)) {
                    lockPs.setInt(1, txn.getPaymentPlanId());
                    try (ResultSet rs = lockPs.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Selected payment plan was not found.");
                        }
                        planCustomerId = rs.getInt("customer_id");
                        totalPayable = rs.getBigDecimal("total_payable_amount");
                        paidAmount = rs.getBigDecimal("paid_amount");
                        remainingBalance = rs.getBigDecimal("remaining_balance");
                        currentStatus = rs.getString("payment_status");
                        endDate = rs.getDate("end_date");
                    }
                }

                if ("CANCELLED".equalsIgnoreCase(currentStatus)) {
                    throw new IllegalArgumentException("Cannot record payment for a cancelled payment plan.");
                }
                if (remainingBalance.compareTo(BigDecimal.ZERO) <= 0) {
                    throw new IllegalArgumentException("This payment plan is already fully settled.");
                }
                if (txn.getAmount().compareTo(remainingBalance) > 0) {
                    throw new IllegalArgumentException("Payment amount cannot exceed the remaining balance of " + remainingBalance + ".");
                }

                txn.setCustomerId(planCustomerId);

                int txnId;
                try (PreparedStatement insertPs = conn.prepareStatement(insertTxnSql, Statement.RETURN_GENERATED_KEYS)) {
                    insertPs.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 12));
                    insertPs.setInt(2, planCustomerId);
                    insertPs.setInt(3, txn.getPaymentPlanId());
                    insertPs.setDate(4, txn.getPaymentDate());
                    insertPs.setBigDecimal(5, txn.getAmount());
                    insertPs.setString(6, txn.getPaymentMethod());
                    insertPs.setString(7, txn.getReferenceNumber());
                    insertPs.setString(8, txn.getRemarks());
                    if (txn.getRecordedBy() != null) {
                        insertPs.setInt(9, txn.getRecordedBy());
                    } else {
                        insertPs.setNull(9, Types.INTEGER);
                    }
                    insertPs.executeUpdate();

                    try (ResultSet keys = insertPs.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Failed to retrieve generated transaction ID.");
                        }
                        txnId = keys.getInt(1);
                    }
                }

                int year = txn.getPaymentDate() != null ? txn.getPaymentDate().toLocalDate().getYear() : LocalDate.now().getYear();
                String receiptNumber = String.format("RCP-%d-%04d", year, txnId);
                try (PreparedStatement receiptPs = conn.prepareStatement(updateReceiptSql)) {
                    receiptPs.setString(1, receiptNumber);
                    receiptPs.setInt(2, txnId);
                    receiptPs.executeUpdate();
                }

                BigDecimal newPaid = paidAmount.add(txn.getAmount());
                BigDecimal newRemaining = totalPayable.subtract(newPaid);
                if (newRemaining.compareTo(BigDecimal.ZERO) < 0) {
                    newRemaining = BigDecimal.ZERO;
                }
                String newStatus;
                if (newRemaining.compareTo(BigDecimal.ZERO) == 0) {
                    newStatus = "COMPLETED";
                } else if (endDate != null && endDate.toLocalDate().isBefore(LocalDate.now())) {
                    newStatus = "OVERDUE";
                } else {
                    newStatus = "ACTIVE";
                }

                try (PreparedStatement planPs = conn.prepareStatement(updatePlanSql)) {
                    planPs.setBigDecimal(1, newPaid);
                    planPs.setBigDecimal(2, newRemaining);
                    planPs.setString(3, newStatus);
                    planPs.setInt(4, txn.getPaymentPlanId());
                    planPs.executeUpdate();
                }

                conn.commit();
                txn.setId(txnId);
                txn.setReceiptNumber(receiptNumber);
                return txnId;
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                if (ex instanceof RuntimeException runEx) {
                    throw runEx;
                }
                throw new SQLException("Transaction failed", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}
