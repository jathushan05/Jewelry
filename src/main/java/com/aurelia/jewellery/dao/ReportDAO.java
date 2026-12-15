package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class ReportDAO {

    public List<Map<String, Object>> getDailyRevenueReport(String fromDate, String toDate) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT t.payment_date AS report_date, COUNT(*) AS txn_count, "
                + "COUNT(DISTINCT t.customer_id) AS customer_count, COALESCE(SUM(t.amount), 0) AS total_amount "
                + "FROM transactions t WHERE 1=1");
        List<Object> params = appendDateFilter(sql, fromDate, toDate);
        sql.append(" GROUP BY t.payment_date ORDER BY t.payment_date DESC");
        return executeMapQuery(sql.toString(), params, rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("date", rs.getDate("report_date").toString());
            m.put("transactions", rs.getInt("txn_count"));
            m.put("customers", rs.getInt("customer_count"));
            m.put("totalAmount", rs.getBigDecimal("total_amount"));
            return m;
        });
    }

    public List<Map<String, Object>> getMonthlyRevenueReport(String fromDate, String toDate) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT DATE_FORMAT(t.payment_date, '%Y-%m') AS month_key, "
                + "DATE_FORMAT(t.payment_date, '%M %Y') AS month_label, "
                + "COUNT(*) AS txn_count, COUNT(DISTINCT t.customer_id) AS customer_count, "
                + "COALESCE(SUM(t.amount), 0) AS total_amount "
                + "FROM transactions t WHERE 1=1");
        List<Object> params = appendDateFilter(sql, fromDate, toDate);
        sql.append(" GROUP BY month_key, month_label ORDER BY month_key DESC");
        return executeMapQuery(sql.toString(), params, rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("monthKey", rs.getString("month_key"));
            m.put("monthLabel", rs.getString("month_label"));
            m.put("transactions", rs.getInt("txn_count"));
            m.put("customers", rs.getInt("customer_count"));
            m.put("totalAmount", rs.getBigDecimal("total_amount"));
            return m;
        });
    }

    public List<Map<String, Object>> getYearlyRevenueReport() throws SQLException {
        String sql = "SELECT YEAR(t.payment_date) AS yr, COUNT(*) AS txn_count, "
                + "COUNT(DISTINCT t.customer_id) AS customer_count, "
                + "COALESCE(SUM(t.amount), 0) AS total_amount "
                + "FROM transactions t GROUP BY yr ORDER BY yr DESC";
        return executeMapQuery(sql, List.of(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("year", rs.getInt("yr"));
            m.put("transactions", rs.getInt("txn_count"));
            m.put("customers", rs.getInt("customer_count"));
            m.put("totalAmount", rs.getBigDecimal("total_amount"));
            return m;
        });
    }

    public List<Map<String, Object>> getCustomerReport() throws SQLException {
        String sql = "SELECT c.customer_code, c.full_name, c.nic_number, c.contact_number, a.area_name, c.registration_date, "
                + "COALESCE((SELECT SUM(g.total_gold_price) FROM gold_details g WHERE g.customer_id = c.id), 0) AS gold_value, "
                + "COALESCE((SELECT SUM(p.total_payable_amount) FROM payment_plans p WHERE p.customer_id = c.id AND p.payment_status <> 'CANCELLED'), 0) AS total_payable, "
                + "COALESCE((SELECT SUM(p.paid_amount) FROM payment_plans p WHERE p.customer_id = c.id AND p.payment_status <> 'CANCELLED'), 0) AS total_paid, "
                + "COALESCE((SELECT SUM(p.remaining_balance) FROM payment_plans p WHERE p.customer_id = c.id AND p.payment_status <> 'CANCELLED'), 0) AS balance "
                + "FROM customers c JOIN areas a ON c.area_id = a.id ORDER BY c.id DESC";
        return executeMapQuery(sql, List.of(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("customerCode", rs.getString("customer_code"));
            m.put("fullName", rs.getString("full_name"));
            m.put("nicNumber", rs.getString("nic_number"));
            m.put("contactNumber", rs.getString("contact_number"));
            m.put("areaName", rs.getString("area_name"));
            m.put("registrationDate", rs.getDate("registration_date").toString());
            m.put("goldValue", rs.getBigDecimal("gold_value"));
            m.put("totalPayable", rs.getBigDecimal("total_payable"));
            m.put("totalPaid", rs.getBigDecimal("total_paid"));
            m.put("balance", rs.getBigDecimal("balance"));
            return m;
        });
    }

    public List<Map<String, Object>> getAreaWiseReport() throws SQLException {
        String sql = "SELECT a.area_name, a.description, COUNT(DISTINCT c.id) AS customer_count, "
                + "COUNT(t.id) AS txn_count, "
                + "COALESCE(SUM(CASE WHEN YEAR(t.payment_date) = YEAR(CURDATE()) AND MONTH(t.payment_date) = MONTH(CURDATE()) THEN t.amount ELSE 0 END), 0) AS monthly_revenue, "
                + "COALESCE(SUM(t.amount), 0) AS total_revenue "
                + "FROM areas a LEFT JOIN customers c ON c.area_id = a.id LEFT JOIN transactions t ON t.customer_id = c.id "
                + "GROUP BY a.id, a.area_name, a.description ORDER BY total_revenue DESC";
        return executeMapQuery(sql, List.of(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("areaName", rs.getString("area_name"));
            m.put("description", rs.getString("description"));
            m.put("customers", rs.getInt("customer_count"));
            m.put("transactions", rs.getInt("txn_count"));
            m.put("monthlyRevenue", rs.getBigDecimal("monthly_revenue"));
            m.put("totalRevenue", rs.getBigDecimal("total_revenue"));
            return m;
        });
    }

    public List<Map<String, Object>> getGoldTypeReport() throws SQLException {
        String sql = "SELECT g.gold_type, COUNT(*) AS item_count, "
                + "COALESCE(SUM(g.gold_weight), 0) AS total_weight, "
                + "COALESCE(AVG(g.price_per_gram), 0) AS avg_rate, "
                + "COALESCE(AVG(g.time_period), 0) AS avg_period, "
                + "COALESCE(SUM(g.total_gold_price), 0) AS total_value "
                + "FROM gold_details g GROUP BY g.gold_type ORDER BY FIELD(g.gold_type, '24K', '22K', '18K')";
        return executeMapQuery(sql, List.of(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("goldType", rs.getString("gold_type"));
            m.put("itemCount", rs.getInt("item_count"));
            m.put("totalWeight", rs.getBigDecimal("total_weight"));
            m.put("avgRate", rs.getBigDecimal("avg_rate"));
            m.put("avgPeriod", rs.getBigDecimal("avg_period"));
            m.put("totalValue", rs.getBigDecimal("total_value"));
            return m;
        });
    }

    public List<Map<String, Object>> getPaymentHistoryReport(String fromDate, String toDate) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT t.receipt_number, t.payment_date, c.customer_code, c.full_name, p.plan_code, "
                + "t.payment_method, t.reference_number, t.amount, COALESCE(u.full_name, 'System') AS recorded_by "
                + "FROM transactions t "
                + "JOIN customers c ON t.customer_id = c.id "
                + "JOIN payment_plans p ON t.payment_plan_id = p.id "
                + "LEFT JOIN users u ON t.recorded_by = u.id WHERE 1=1");
        List<Object> params = appendDateFilter(sql, fromDate, toDate);
        sql.append(" ORDER BY t.payment_date DESC, t.id DESC");
        return executeMapQuery(sql.toString(), params, rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("receiptNumber", rs.getString("receipt_number"));
            m.put("paymentDate", rs.getDate("payment_date").toString());
            m.put("customerCode", rs.getString("customer_code"));
            m.put("customerName", rs.getString("full_name"));
            m.put("planCode", rs.getString("plan_code"));
            m.put("paymentMethod", rs.getString("payment_method"));
            m.put("referenceNumber", rs.getString("reference_number"));
            m.put("amount", rs.getBigDecimal("amount"));
            m.put("recordedBy", rs.getString("recorded_by"));
            return m;
        });
    }

    public List<Map<String, Object>> getPendingPaymentsReport() throws SQLException {
        String sql = "SELECT p.plan_code, c.customer_code, c.full_name, c.contact_number, a.area_name, "
                + "g.gold_code, g.gold_type, g.gold_model, p.monthly_payment_amount, p.total_payable_amount, "
                + "p.paid_amount, p.remaining_balance, p.end_date, p.payment_status "
                + "FROM payment_plans p "
                + "JOIN customers c ON p.customer_id = c.id "
                + "JOIN areas a ON c.area_id = a.id "
                + "JOIN gold_details g ON p.gold_id = g.id "
                + "WHERE p.remaining_balance > 0 AND p.payment_status IN ('ACTIVE', 'OVERDUE') "
                + "ORDER BY p.payment_status DESC, p.end_date ASC";
        return executeMapQuery(sql, List.of(), rs -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("planCode", rs.getString("plan_code"));
            m.put("customerCode", rs.getString("customer_code"));
            m.put("customerName", rs.getString("full_name"));
            m.put("contactNumber", rs.getString("contact_number"));
            m.put("areaName", rs.getString("area_name"));
            m.put("goldItem", rs.getString("gold_code") + " (" + rs.getString("gold_type") + " " + rs.getString("gold_model") + ")");
            m.put("monthlyAmount", rs.getBigDecimal("monthly_payment_amount"));
            m.put("totalPayable", rs.getBigDecimal("total_payable_amount"));
            m.put("paidAmount", rs.getBigDecimal("paid_amount"));
            m.put("remainingBalance", rs.getBigDecimal("remaining_balance"));
            m.put("endDate", rs.getDate("end_date").toString());
            m.put("status", rs.getString("payment_status"));
            return m;
        });
    }

    private List<Object> appendDateFilter(StringBuilder sql, String fromDate, String toDate) {
        List<Object> params = new ArrayList<>();
        if (fromDate != null && !fromDate.isBlank()) {
            sql.append(" AND t.payment_date >= ?");
            params.add(Date.valueOf(fromDate.trim()));
        }
        if (toDate != null && !toDate.isBlank()) {
            sql.append(" AND t.payment_date <= ?");
            params.add(Date.valueOf(toDate.trim()));
        }
        return params;
    }

    @FunctionalInterface
    private interface RowMapper {
        Map<String, Object> map(ResultSet rs) throws SQLException;
    }

    private List<Map<String, Object>> executeMapQuery(String sql, List<Object> params, RowMapper mapper) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapper.map(rs));
                }
            }
        }
        return list;
    }
}
