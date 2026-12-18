package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class PawnAgreement {
    private int id;
    private String pawnTicketNumber;
    private String pawnType = "SHOP";
    private int customerId;
    private String customerName;
    private String customerCode;
    private String customerNic;
    private String customerContact;
    private String customerAddress;
    private int goldId;
    private String goldCode;
    private String goldType;
    private String goldModel;
    private BigDecimal goldWeight;
    private BigDecimal totalGoldPrice;
    private String goldDescription;
    private Date pawnDate;
    private BigDecimal loanAmount;
    private BigDecimal outstandingPrincipal;
    private BigDecimal interestRate;
    private BigDecimal firstMonth7dRate = new BigDecimal("1.00");
    private boolean useFirstMonthRule = true;
    private String slabRatesJson;
    private String interestRateType;
    private String interestMethod;
    private String dayCountConvention;
    private int minInterestMonths;
    private int gracePeriodDays;
    private String roundingRule;
    private BigDecimal lateFeeRate;
    private int loanDurationMonths;
    private Date dueDate;
    private String agreedTerms;
    private BigDecimal interestPaid;
    private BigDecimal lateChargesPaid;
    private String pawnStatus;
    private Integer createdBy;
    private String createdByName;
    private Timestamp createdAt;
    private String createdTimeFormatted;

    // Transient calculated fields for UI
    private BigDecimal accruedInterest;
    private BigDecimal outstandingInterest;
    private BigDecimal lateChargesDue;
    private BigDecimal totalRedemptionDue;
    private long overdueDays;
    private long daysUntilDue;
    private Date redemptionDate;
    private BigDecimal redeemedAmount;
    private String pawnDateIso;
    private String dueDateIso;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getPawnTicketNumber() { return pawnTicketNumber; }
    public void setPawnTicketNumber(String pawnTicketNumber) { this.pawnTicketNumber = pawnTicketNumber; }

    public String getPawnType() { return pawnType; }
    public void setPawnType(String pawnType) { this.pawnType = pawnType; }
    public String getPawnTypeLabel() { return "BANK".equals(pawnType) ? "Bank Pawn" : "Shop Pawn"; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public String getCustomerNic() { return customerNic; }
    public void setCustomerNic(String customerNic) { this.customerNic = customerNic; }

    public String getCustomerContact() { return customerContact; }
    public void setCustomerContact(String customerContact) { this.customerContact = customerContact; }

    public String getCustomerAddress() { return customerAddress; }
    public void setCustomerAddress(String customerAddress) { this.customerAddress = customerAddress; }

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

    public BigDecimal getTotalGoldPrice() { return totalGoldPrice; }
    public void setTotalGoldPrice(BigDecimal totalGoldPrice) { this.totalGoldPrice = totalGoldPrice; }

    public String getGoldDescription() { return goldDescription; }
    public void setGoldDescription(String goldDescription) { this.goldDescription = goldDescription; }

    public Date getPawnDate() { return pawnDate; }
    public void setPawnDate(Date pawnDate) { this.pawnDate = pawnDate; }

    public BigDecimal getLoanAmount() { return loanAmount; }
    public void setLoanAmount(BigDecimal loanAmount) { this.loanAmount = loanAmount; }

    public BigDecimal getOutstandingPrincipal() { return outstandingPrincipal; }
    public void setOutstandingPrincipal(BigDecimal outstandingPrincipal) { this.outstandingPrincipal = outstandingPrincipal; }

    public BigDecimal getInterestRate() { return interestRate; }
    public void setInterestRate(BigDecimal interestRate) { this.interestRate = interestRate; }

    public BigDecimal getFirstMonth7dRate() { return firstMonth7dRate; }
    public void setFirstMonth7dRate(BigDecimal firstMonth7dRate) { this.firstMonth7dRate = firstMonth7dRate; }

    public boolean isUseFirstMonthRule() { return useFirstMonthRule; }
    public void setUseFirstMonthRule(boolean useFirstMonthRule) { this.useFirstMonthRule = useFirstMonthRule; }

    public String getSlabRatesJson() { return slabRatesJson; }
    public void setSlabRatesJson(String slabRatesJson) { this.slabRatesJson = slabRatesJson; }

    public String getInterestRateType() { return interestRateType; }
    public void setInterestRateType(String interestRateType) { this.interestRateType = interestRateType; }

    public String getInterestMethod() { return interestMethod; }
    public void setInterestMethod(String interestMethod) { this.interestMethod = interestMethod; }

    public String getDayCountConvention() { return dayCountConvention; }
    public void setDayCountConvention(String dayCountConvention) { this.dayCountConvention = dayCountConvention; }

    public int getMinInterestMonths() { return minInterestMonths; }
    public void setMinInterestMonths(int minInterestMonths) { this.minInterestMonths = minInterestMonths; }

    public int getGracePeriodDays() { return gracePeriodDays; }
    public void setGracePeriodDays(int gracePeriodDays) { this.gracePeriodDays = gracePeriodDays; }

    public String getRoundingRule() { return roundingRule; }
    public void setRoundingRule(String roundingRule) { this.roundingRule = roundingRule; }

    public BigDecimal getLateFeeRate() { return lateFeeRate; }
    public void setLateFeeRate(BigDecimal lateFeeRate) { this.lateFeeRate = lateFeeRate; }

    public int getLoanDurationMonths() { return loanDurationMonths; }
    public void setLoanDurationMonths(int loanDurationMonths) { this.loanDurationMonths = loanDurationMonths; }

    public Date getDueDate() { return dueDate; }
    public void setDueDate(Date dueDate) { this.dueDate = dueDate; }

    public String getAgreedTerms() { return agreedTerms; }
    public void setAgreedTerms(String agreedTerms) { this.agreedTerms = agreedTerms; }

    public BigDecimal getInterestPaid() { return interestPaid; }
    public void setInterestPaid(BigDecimal interestPaid) { this.interestPaid = interestPaid; }

    public BigDecimal getLateChargesPaid() { return lateChargesPaid; }
    public void setLateChargesPaid(BigDecimal lateChargesPaid) { this.lateChargesPaid = lateChargesPaid; }

    public String getPawnStatus() { return pawnStatus; }
    public void setPawnStatus(String pawnStatus) { this.pawnStatus = pawnStatus; }

    public Integer getCreatedBy() { return createdBy; }
    public void setCreatedBy(Integer createdBy) { this.createdBy = createdBy; }

    public String getCreatedByName() { return createdByName; }
    public void setCreatedByName(String createdByName) { this.createdByName = createdByName; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
        if (createdAt != null) {
            this.createdTimeFormatted = createdAt.toLocalDateTime()
                    .format(java.time.format.DateTimeFormatter.ofPattern("hh:mm a"));
        } else {
            this.createdTimeFormatted = null;
        }
    }

    public String getCreatedTimeFormatted() { return createdTimeFormatted; }

    public BigDecimal getAccruedInterest() { return accruedInterest; }
    public void setAccruedInterest(BigDecimal accruedInterest) { this.accruedInterest = accruedInterest; }

    public BigDecimal getOutstandingInterest() { return outstandingInterest; }
    public void setOutstandingInterest(BigDecimal outstandingInterest) { this.outstandingInterest = outstandingInterest; }

    public BigDecimal getLateChargesDue() { return lateChargesDue; }
    public void setLateChargesDue(BigDecimal lateChargesDue) { this.lateChargesDue = lateChargesDue; }

    public BigDecimal getTotalRedemptionDue() { return totalRedemptionDue; }
    public void setTotalRedemptionDue(BigDecimal totalRedemptionDue) { this.totalRedemptionDue = totalRedemptionDue; }

    public long getOverdueDays() { return overdueDays; }
    public void setOverdueDays(long overdueDays) { this.overdueDays = overdueDays; }

    public long getDaysUntilDue() { return daysUntilDue; }
    public void setDaysUntilDue(long daysUntilDue) { this.daysUntilDue = daysUntilDue; }

    public Date getRedemptionDate() { return redemptionDate; }
    public void setRedemptionDate(Date redemptionDate) { this.redemptionDate = redemptionDate; }

    public BigDecimal getRedeemedAmount() { return redeemedAmount; }
    public void setRedeemedAmount(BigDecimal redeemedAmount) { this.redeemedAmount = redeemedAmount; }

    public String getPawnDateIso() { return pawnDateIso; }
    public void setPawnDateIso(String pawnDateIso) { this.pawnDateIso = pawnDateIso; }

    public String getDueDateIso() { return dueDateIso; }
    public void setDueDateIso(String dueDateIso) { this.dueDateIso = dueDateIso; }
}
