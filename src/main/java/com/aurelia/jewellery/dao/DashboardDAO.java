package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.DashboardStats;
import com.aurelia.jewellery.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class DashboardDAO {

    private final AreaDAO areaDAO = new AreaDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();
    private final PaymentPlanDAO paymentPlanDAO = new PaymentPlanDAO();

    public DashboardStats loadDashboardStats() throws SQLException {
        paymentPlanDAO.refreshOverdueStatuses();
        DashboardStats stats = new DashboardStats();

        try (Connection conn = DBConnection.getConnection()) {
            // Core KPIs
            String customerSql = "SELECT COUNT(*) AS cnt FROM customers";
            try (PreparedStatement ps = conn.prepareStatement(customerSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalCustomers(rs.getInt("cnt"));
                }
            }

            String txnSql = "SELECT COALESCE(SUM(interest_paid + late_charges), 0) AS total_rev, "
                    + "COUNT(*) AS txn_count, "
                    + "COALESCE(SUM(CASE WHEN YEAR(payment_date) = YEAR(CURDATE()) "
                    + "AND MONTH(payment_date) = MONTH(CURDATE()) THEN (interest_paid + late_charges) ELSE 0 END), 0) AS monthly_rev "
                    + "FROM pawn_repayments";
            try (PreparedStatement ps = conn.prepareStatement(txnSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal totalRev = rs.getBigDecimal("total_rev");
                    stats.setTotalRevenue(totalRev);
                    stats.setPaymentsReceived(totalRev);
                    stats.setPaymentsReceivedCount(rs.getInt("txn_count"));
                    stats.setMonthlyRevenue(rs.getBigDecimal("monthly_rev"));
                }
            }

            String goldSql = "SELECT COALESCE(SUM(total_gold_price), 0) AS total_gold FROM gold_details";
            try (PreparedStatement ps = conn.prepareStatement(goldSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalGoldValue(rs.getBigDecimal("total_gold"));
                }
            }

            String overdueGoldSql = "SELECT COALESCE(SUM(outstanding_principal), 0) AS overdue_gold_amt "
                    + "FROM pawn_agreements "
                    + "WHERE pawn_status IN ('OVERDUE', 'NOTICE_SENT', 'AUCTION_ELIGIBLE', 'AUCTION_PENDING', 'AUCTIONED', 'SHOP_OWNED') "
                    + "OR (due_date < CURDATE() AND outstanding_principal > 0 AND pawn_status NOT IN ('REDEEMED', 'CLOSED_AFTER_SETTLEMENT'))";
            try (PreparedStatement ps = conn.prepareStatement(overdueGoldSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setOverdueGoldAmount(rs.getBigDecimal("overdue_gold_amt"));
                }
            }

            String planSql = "SELECT "
                    + "COALESCE(SUM(CASE WHEN payment_status IN ('ACTIVE', 'OVERDUE') THEN remaining_balance ELSE 0 END), 0) AS pending_amt, "
                    + "SUM(CASE WHEN payment_status IN ('ACTIVE', 'OVERDUE') AND remaining_balance > 0 THEN 1 ELSE 0 END) AS pending_cnt, "
                    + "SUM(CASE WHEN payment_status = 'OVERDUE' AND remaining_balance > 0 THEN 1 ELSE 0 END) AS overdue_cnt, "
                    + "COALESCE(SUM(CASE WHEN payment_status <> 'CANCELLED' THEN remaining_balance ELSE 0 END), 0) AS outstanding_bal "
                    + "FROM payment_plans";
            try (PreparedStatement ps = conn.prepareStatement(planSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setPendingPaymentsAmount(rs.getBigDecimal("pending_amt"));
                    stats.setPendingPlansCount(rs.getInt("pending_cnt"));
                    stats.setOverduePlansCount(rs.getInt("overdue_cnt"));
                    stats.setOutstandingBalance(rs.getBigDecimal("outstanding_bal"));
                }
            }

            // Monthly Revenue Series (last 12 months with data)
            String monthlyRevSql = "SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, "
                    + "DATE_FORMAT(payment_date, '%b %Y') AS label, "
                    + "COALESCE(SUM(amount), 0) AS revenue "
                    + "FROM transactions "
                    + "WHERE payment_date >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 11 MONTH) "
                    + "GROUP BY ym, label "
                    + "ORDER BY ym ASC";
            List<Map<String, Object>> revSeries = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(monthlyRevSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("ym", rs.getString("ym"));
                    row.put("label", rs.getString("label"));
                    row.put("revenue", rs.getBigDecimal("revenue"));
                    revSeries.add(row);
                }
            }
            stats.setMonthlyRevenueSeries(revSeries);

            // Gold Type Distribution (22K, 24K, 18K)
            String goldDistSql = "SELECT gold_type, COUNT(*) AS item_count, "
                    + "COALESCE(SUM(gold_weight), 0) AS total_weight, "
                    + "COALESCE(SUM(total_gold_price), 0) AS total_value "
                    + "FROM gold_details "
                    + "GROUP BY gold_type "
                    + "ORDER BY FIELD(gold_type, '24K', '22K', '18K')";
            List<Map<String, Object>> goldDist = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(goldDistSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("goldType", rs.getString("gold_type"));
                    row.put("count", rs.getInt("item_count"));
                    row.put("weight", rs.getBigDecimal("total_weight"));
                    row.put("value", rs.getBigDecimal("total_value"));
                    goldDist.add(row);
                }
            }
            stats.setGoldTypeDistribution(goldDist);

            // Monthly Paid vs Pending Payments across recent months
            String paidVsPendingSql = "SELECT m.ym, m.label, "
                    + "COALESCE((SELECT SUM(t.amount) FROM transactions t WHERE DATE_FORMAT(t.payment_date, '%Y-%m') = m.ym), 0) AS paid_amt, "
                    + "GREATEST(COALESCE((SELECT SUM(p.monthly_payment_amount) FROM payment_plans p "
                    + "WHERE p.payment_status <> 'CANCELLED' "
                    + "AND DATE_FORMAT(p.start_date, '%Y-%m') <= m.ym "
                    + "AND DATE_FORMAT(p.end_date, '%Y-%m') >= m.ym), 0) "
                    + "- COALESCE((SELECT SUM(t2.amount) FROM transactions t2 WHERE DATE_FORMAT(t2.payment_date, '%Y-%m') = m.ym), 0), 0) AS pending_amt "
                    + "FROM ( "
                    + "  SELECT DISTINCT DATE_FORMAT(payment_date, '%Y-%m') AS ym, DATE_FORMAT(payment_date, '%b %Y') AS label FROM transactions "
                    + "  UNION "
                    + "  SELECT DATE_FORMAT(CURDATE(), '%Y-%m') AS ym, DATE_FORMAT(CURDATE(), '%b %Y') AS label "
                    + ") m "
                    + "ORDER BY m.ym ASC LIMIT 12";
            List<Map<String, Object>> paidVsPending = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(paidVsPendingSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("label", rs.getString("label"));
                    row.put("paid", rs.getBigDecimal("paid_amt"));
                    row.put("pending", rs.getBigDecimal("pending_amt"));
                    paidVsPending.add(row);
                }
            }
            stats.setMonthlyPaidVsPending(paidVsPending);
        }

        stats.setAreaAnalytics(areaDAO.getAreaAnalytics());
        stats.setRecentCustomers(customerDAO.findRecent(6));
        stats.setRecentTransactions(transactionDAO.findRecent(6));
        return stats;
    }
}
