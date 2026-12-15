package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.ReportDAO;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class ReportService {

    private final ReportDAO reportDAO = new ReportDAO();

    public List<Map<String, Object>> generateReport(String type, String fromDate, String toDate) throws SQLException {
        return switch (type == null ? "daily" : type) {
            case "daily" -> reportDAO.getDailyRevenueReport(fromDate, toDate);
            case "monthly" -> reportDAO.getMonthlyRevenueReport(fromDate, toDate);
            case "yearly" -> reportDAO.getYearlyRevenueReport();
            case "customers" -> reportDAO.getCustomerReport();
            case "areas" -> reportDAO.getAreaWiseReport();
            case "gold" -> reportDAO.getGoldTypeReport();
            case "transactions" -> reportDAO.getPaymentHistoryReport(fromDate, toDate);
            case "pending" -> reportDAO.getPendingPaymentsReport();
            default -> throw new IllegalArgumentException("Unknown report type: " + type);
        };
    }
}
