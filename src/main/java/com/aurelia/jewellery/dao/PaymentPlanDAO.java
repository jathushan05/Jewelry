package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.PaymentPlan;
import com.aurelia.jewellery.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class PaymentPlanDAO {

    private PaymentPlan mapRow(ResultSet rs) throws SQLException {
        PaymentPlan p = new PaymentPlan();
        p.setId(rs.getInt("id"));
        p.setPlanCode(rs.getString("plan_code"));
        p.setCustomerId(rs.getInt("customer_id"));
        p.setCustomerName(rs.getString("customer_name"));
        p.setCustomerCode(rs.getString("customer_code"));
        p.setAreaName(rs.getString("area_name"));
        p.setGoldId(rs.getInt("gold_id"));
        p.setGoldCode(rs.getString("gold_code"));
        p.setGoldType(rs.getString("gold_type"));
        p.setGoldModel(rs.getString("gold_model"));
        p.setGoldWeight(rs.getBigDecimal("gold_weight"));
        p.setPricePerGram(rs.getBigDecimal("price_per_gram"));
        p.setMonthlyPaymentAmount(rs.getBigDecimal("monthly_payment_amount"));
        p.setNumberOfMonths(rs.getInt("number_of_months"));
        p.setStartDate(rs.getDate("start_date"));
        p.setEndDate(rs.getDate("end_date"));
        BigDecimal principal = rs.getBigDecimal("principal_amount");
        BigDecimal interest = rs.getBigDecimal("interest_amount");
        BigDecimal total = rs.getBigDecimal("total_payable_amount");
        p.setPrincipalAmount(principal != null && principal.compareTo(BigDecimal.ZERO) > 0 ? principal : total);
        p.setInterestAmount(interest != null ? interest : BigDecimal.ZERO);
        p.setTotalPayableAmount(total);
        p.setPaidAmount(rs.getBigDecimal("paid_amount"));
        p.setRemainingBalance(rs.getBigDecimal("remaining_balance"));
        p.setPaymentStatus(rs.getString("payment_status"));
        int createdBy = rs.getInt("created_by");
        p.setCreatedBy(rs.wasNull() ? null : createdBy);
        p.setCreatedAt(rs.getTimestamp("created_at"));

        boolean termFinished = p.getEndDate() != null && !p.getEndDate().toLocalDate().isAfter(LocalDate.now());
        p.setTermFinished(termFinished);
        boolean isOverdue = "OVERDUE".equalsIgnoreCase(p.getPaymentStatus())
                || (p.getRemainingBalance().compareTo(BigDecimal.ZERO) > 0
                && !"CANCELLED".equalsIgnoreCase(p.getPaymentStatus())
                && p.getEndDate() != null
                && p.getEndDate().toLocalDate().isBefore(LocalDate.now()));
        p.setOverdue(isOverdue);
        return p;
    }

    private static final String BASE_SELECT =
            "SELECT p.*, c.full_name AS customer_name, c.customer_code, a.area_name, "
            + "g.gold_code, g.gold_type, g.gold_model, g.gold_weight, g.price_per_gram "
            + "FROM payment_plans p "
            + "JOIN customers c ON p.customer_id = c.id "
            + "JOIN areas a ON c.area_id = a.id "
            + "JOIN gold_details g ON p.gold_id = g.id ";

    public void refreshOverdueStatuses() throws SQLException {
        String markOverdueSql = "UPDATE payment_plans SET payment_status = 'OVERDUE' "
                + "WHERE remaining_balance > 0 AND payment_status = 'ACTIVE' AND end_date < CURDATE()";
        String markCompletedSql = "UPDATE payment_plans SET payment_status = 'COMPLETED' "
                + "WHERE remaining_balance = 0 AND payment_status IN ('ACTIVE', 'OVERDUE')";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps1 = conn.prepareStatement(markOverdueSql)) {
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = conn.prepareStatement(markCompletedSql)) {
                ps2.executeUpdate();
            }
        }
    }

    public List<PaymentPlan> findAll(String search, String status, boolean overdueOnly) throws SQLException {
        refreshOverdueStatuses();
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(" AND (p.plan_code LIKE ? OR c.full_name LIKE ? OR c.customer_code LIKE ? OR g.gold_code LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (overdueOnly) {
            sql.append(" AND p.remaining_balance > 0 AND (p.payment_status = 'OVERDUE' OR p.end_date < CURDATE()) AND p.payment_status <> 'CANCELLED'");
        } else if (status != null && !status.isBlank()) {
            sql.append(" AND p.payment_status = ?");
            params.add(status.trim());
        }
        sql.append(" ORDER BY p.id DESC");

        List<PaymentPlan> list = new ArrayList<>();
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

    public List<PaymentPlan> findOpenPlans() throws SQLException {
        refreshOverdueStatuses();
        String sql = BASE_SELECT
                + "WHERE p.remaining_balance > 0 AND p.payment_status IN ('ACTIVE', 'OVERDUE') "
                + "ORDER BY c.full_name ASC, p.id DESC";
        List<PaymentPlan> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<PaymentPlan> findTermFinishedPlans() throws SQLException {
        refreshOverdueStatuses();
        String sql = BASE_SELECT
                + "WHERE p.end_date <= CURDATE() AND p.payment_status <> 'CANCELLED' "
                + "ORDER BY p.remaining_balance DESC, p.end_date DESC";
        List<PaymentPlan> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<PaymentPlan> findByCustomerId(int customerId) throws SQLException {
        refreshOverdueStatuses();
        String sql = BASE_SELECT + "WHERE p.customer_id = ? ORDER BY p.id DESC";
        List<PaymentPlan> list = new ArrayList<>();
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

    public PaymentPlan findById(int id) throws SQLException {
        refreshOverdueStatuses();
        String sql = BASE_SELECT + "WHERE p.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public int insert(PaymentPlan plan) throws SQLException {
        String insertSql = "INSERT INTO payment_plans (plan_code, customer_id, gold_id, monthly_payment_amount, "
                + "number_of_months, start_date, end_date, principal_amount, interest_amount, total_payable_amount, paid_amount, remaining_balance, payment_status, created_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String codeSql = "UPDATE payment_plans SET plan_code = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 8));
                ps.setInt(2, plan.getCustomerId());
                ps.setInt(3, plan.getGoldId());
                ps.setBigDecimal(4, plan.getMonthlyPaymentAmount());
                ps.setInt(5, plan.getNumberOfMonths());
                ps.setDate(6, plan.getStartDate());
                ps.setDate(7, plan.getEndDate());
                ps.setBigDecimal(8, plan.getPrincipalAmount());
                ps.setBigDecimal(9, plan.getInterestAmount());
                ps.setBigDecimal(10, plan.getTotalPayableAmount());
                ps.setBigDecimal(11, plan.getPaidAmount());
                ps.setBigDecimal(12, plan.getRemainingBalance());
                ps.setString(13, plan.getPaymentStatus());
                if (plan.getCreatedBy() != null) {
                    ps.setInt(14, plan.getCreatedBy());
                } else {
                    ps.setNull(14, Types.INTEGER);
                }
                ps.executeUpdate();

                int id;
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to retrieve generated plan ID.");
                    }
                    id = keys.getInt(1);
                }
                String code = String.format("PLN-%04d", id);
                try (PreparedStatement codePs = conn.prepareStatement(codeSql)) {
                    codePs.setString(1, code);
                    codePs.setInt(2, id);
                    codePs.executeUpdate();
                }
                conn.commit();
                plan.setId(id);
                plan.setPlanCode(code);
                return id;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void update(PaymentPlan plan) throws SQLException {
        String sql = "UPDATE payment_plans SET customer_id = ?, gold_id = ?, monthly_payment_amount = ?, "
                + "number_of_months = ?, start_date = ?, end_date = ?, principal_amount = ?, interest_amount = ?, "
                + "total_payable_amount = ?, remaining_balance = ?, payment_status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plan.getCustomerId());
            ps.setInt(2, plan.getGoldId());
            ps.setBigDecimal(3, plan.getMonthlyPaymentAmount());
            ps.setInt(4, plan.getNumberOfMonths());
            ps.setDate(5, plan.getStartDate());
            ps.setDate(6, plan.getEndDate());
            ps.setBigDecimal(7, plan.getPrincipalAmount());
            ps.setBigDecimal(8, plan.getInterestAmount());
            ps.setBigDecimal(9, plan.getTotalPayableAmount());
            ps.setBigDecimal(10, plan.getRemainingBalance());
            ps.setString(11, plan.getPaymentStatus());
            ps.setInt(12, plan.getId());
            ps.executeUpdate();
        }
    }

    public boolean existsForGold(int goldId, Integer excludePlanId) throws SQLException {
        String sql = excludePlanId == null
                ? "SELECT COUNT(*) FROM payment_plans WHERE gold_id = ? AND payment_status <> 'CANCELLED'"
                : "SELECT COUNT(*) FROM payment_plans WHERE gold_id = ? AND payment_status <> 'CANCELLED' AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, goldId);
            if (excludePlanId != null) {
                ps.setInt(2, excludePlanId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public boolean hasTransactions(int planId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM transactions WHERE payment_plan_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, planId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM payment_plans WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }
}
