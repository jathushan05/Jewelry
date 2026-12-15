package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class PaymentPlan {
    private int id;
    private String planCode;
    private int customerId;
    private String customerName;
    private String customerCode;
    private String areaName;
    private int goldId;
    private String goldCode;
    private String goldType;
    private String goldModel;
    private BigDecimal goldWeight;
    private BigDecimal pricePerGram;
    private BigDecimal monthlyPaymentAmount;
    private int numberOfMonths;
    private Date startDate;
    private Date endDate;
    private BigDecimal principalAmount;
    private BigDecimal interestAmount;
    private BigDecimal totalPayableAmount;
    private BigDecimal paidAmount;
    private BigDecimal remainingBalance;
    private String paymentStatus;
    private boolean overdue;
    private boolean termFinished;
    private Integer createdBy;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getPlanCode() { return planCode; }
    public void setPlanCode(String planCode) { this.planCode = planCode; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public String getAreaName() { return areaName; }
    public void setAreaName(String areaName) { this.areaName = areaName; }

    public int getGoldId() { return goldId; }
    public void setGoldId(int goldId) { this.goldId = goldId; }

    public String getGoldCode() { return goldCode; }
    public void setGoldCode(String goldCode) { this.goldCode = goldCode; }

    public String getGoldType() { return goldType; }
    public void setGoldType(String goldType) { this.goldType = goldType; }

    public String getGoldModel() { return goldModel; }
    public void setGoldModel(String goldModel) { this.goldModel = goldModel; }

    public BigDecimal getGoldWeight() { return goldWeight; }
    public void setGoldWeight(BigDecimal goldWeight) { this.goldWeight = goldWeight; }

    public BigDecimal getPricePerGram() { return pricePerGram; }
    public void setPricePerGram(BigDecimal pricePerGram) { this.pricePerGram = pricePerGram; }

    public BigDecimal getMonthlyPaymentAmount() { return monthlyPaymentAmount; }
    public void setMonthlyPaymentAmount(BigDecimal monthlyPaymentAmount) { this.monthlyPaymentAmount = monthlyPaymentAmount; }

    public int getNumberOfMonths() { return numberOfMonths; }
    public void setNumberOfMonths(int numberOfMonths) { this.numberOfMonths = numberOfMonths; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public BigDecimal getPrincipalAmount() { return principalAmount; }
    public void setPrincipalAmount(BigDecimal principalAmount) { this.principalAmount = principalAmount; }

    public BigDecimal getInterestAmount() { return interestAmount; }
    public void setInterestAmount(BigDecimal interestAmount) { this.interestAmount = interestAmount; }

    public BigDecimal getTotalPayableAmount() { return totalPayableAmount; }
    public void setTotalPayableAmount(BigDecimal totalPayableAmount) { this.totalPayableAmount = totalPayableAmount; }

    public BigDecimal getPaidAmount() { return paidAmount; }
    public void setPaidAmount(BigDecimal paidAmount) { this.paidAmount = paidAmount; }

    public BigDecimal getRemainingBalance() { return remainingBalance; }
    public void setRemainingBalance(BigDecimal remainingBalance) { this.remainingBalance = remainingBalance; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public boolean isOverdue() { return overdue; }
    public void setOverdue(boolean overdue) { this.overdue = overdue; }

    public boolean isTermFinished() { return termFinished; }
    public void setTermFinished(boolean termFinished) { this.termFinished = termFinished; }

    public Integer getCreatedBy() { return createdBy; }
    public void setCreatedBy(Integer createdBy) { this.createdBy = createdBy; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public int getProgressPercent() {
        if (totalPayableAmount == null || totalPayableAmount.compareTo(BigDecimal.ZERO) <= 0 || paidAmount == null) {
            return 0;
        }
        int pct = paidAmount.multiply(BigDecimal.valueOf(100))
                .divide(totalPayableAmount, 0, java.math.RoundingMode.HALF_UP)
                .intValue();
        return Math.min(100, Math.max(0, pct));
    }
}
