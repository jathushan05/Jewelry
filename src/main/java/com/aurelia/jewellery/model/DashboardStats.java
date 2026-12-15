package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

public class DashboardStats {
    private int totalCustomers;
    private BigDecimal totalRevenue;
    private BigDecimal monthlyRevenue;
    private BigDecimal totalGoldValue;
    private BigDecimal paymentsReceived;
    private int paymentsReceivedCount;
    private BigDecimal pendingPaymentsAmount;
    private int pendingPlansCount;
    private int overduePlansCount;
    private BigDecimal outstandingBalance;
    private BigDecimal overdueGoldAmount;

    private List<Map<String, Object>> monthlyRevenueSeries;
    private List<AreaAnalytics> areaAnalytics;
    private List<Map<String, Object>> goldTypeDistribution;
    private List<Map<String, Object>> monthlyPaidVsPending;
    private List<Customer> recentCustomers;
    private List<Transaction> recentTransactions;

    public int getTotalCustomers() { return totalCustomers; }
    public void setTotalCustomers(int totalCustomers) { this.totalCustomers = totalCustomers; }

    public BigDecimal getTotalRevenue() { return totalRevenue; }
    public void setTotalRevenue(BigDecimal totalRevenue) { this.totalRevenue = totalRevenue; }

    public BigDecimal getMonthlyRevenue() { return monthlyRevenue; }
    public void setMonthlyRevenue(BigDecimal monthlyRevenue) { this.monthlyRevenue = monthlyRevenue; }

    public BigDecimal getTotalGoldValue() { return totalGoldValue; }
    public void setTotalGoldValue(BigDecimal totalGoldValue) { this.totalGoldValue = totalGoldValue; }

    public BigDecimal getPaymentsReceived() { return paymentsReceived; }
    public void setPaymentsReceived(BigDecimal paymentsReceived) { this.paymentsReceived = paymentsReceived; }

    public int getPaymentsReceivedCount() { return paymentsReceivedCount; }
    public void setPaymentsReceivedCount(int paymentsReceivedCount) { this.paymentsReceivedCount = paymentsReceivedCount; }

    public BigDecimal getPendingPaymentsAmount() { return pendingPaymentsAmount; }
    public void setPendingPaymentsAmount(BigDecimal pendingPaymentsAmount) { this.pendingPaymentsAmount = pendingPaymentsAmount; }

    public int getPendingPlansCount() { return pendingPlansCount; }
    public void setPendingPlansCount(int pendingPlansCount) { this.pendingPlansCount = pendingPlansCount; }

    public int getOverduePlansCount() { return overduePlansCount; }
    public void setOverduePlansCount(int overduePlansCount) { this.overduePlansCount = overduePlansCount; }

    public BigDecimal getOutstandingBalance() { return outstandingBalance; }
    public void setOutstandingBalance(BigDecimal outstandingBalance) { this.outstandingBalance = outstandingBalance; }

    public BigDecimal getOverdueGoldAmount() { return overdueGoldAmount; }
    public void setOverdueGoldAmount(BigDecimal overdueGoldAmount) { this.overdueGoldAmount = overdueGoldAmount; }

    public List<Map<String, Object>> getMonthlyRevenueSeries() { return monthlyRevenueSeries; }
    public void setMonthlyRevenueSeries(List<Map<String, Object>> monthlyRevenueSeries) { this.monthlyRevenueSeries = monthlyRevenueSeries; }

    public List<AreaAnalytics> getAreaAnalytics() { return areaAnalytics; }
    public void setAreaAnalytics(List<AreaAnalytics> areaAnalytics) { this.areaAnalytics = areaAnalytics; }

    public List<Map<String, Object>> getGoldTypeDistribution() { return goldTypeDistribution; }
    public void setGoldTypeDistribution(List<Map<String, Object>> goldTypeDistribution) { this.goldTypeDistribution = goldTypeDistribution; }

    public List<Map<String, Object>> getMonthlyPaidVsPending() { return monthlyPaidVsPending; }
    public void setMonthlyPaidVsPending(List<Map<String, Object>> monthlyPaidVsPending) { this.monthlyPaidVsPending = monthlyPaidVsPending; }

    public List<Customer> getRecentCustomers() { return recentCustomers; }
    public void setRecentCustomers(List<Customer> recentCustomers) { this.recentCustomers = recentCustomers; }

    public List<Transaction> getRecentTransactions() { return recentTransactions; }
    public void setRecentTransactions(List<Transaction> recentTransactions) { this.recentTransactions = recentTransactions; }
}
