package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class InterestConfig {
    private int id;
    private BigDecimal defaultInterestRate;
    private String interestRateType;
    private String calculationMethod;
    private int minInterestMonths;
    private int gracePeriodDays;
    private String dayCountConvention;
    private String roundingRule;
    private BigDecimal lateFeeRate;
    private Timestamp updatedAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public BigDecimal getDefaultInterestRate() { return defaultInterestRate; }
    public void setDefaultInterestRate(BigDecimal defaultInterestRate) { this.defaultInterestRate = defaultInterestRate; }

    public String getInterestRateType() { return interestRateType; }
    public void setInterestRateType(String interestRateType) { this.interestRateType = interestRateType; }

    public String getCalculationMethod() { return calculationMethod; }
    public void setCalculationMethod(String calculationMethod) { this.calculationMethod = calculationMethod; }

    public int getMinInterestMonths() { return minInterestMonths; }
    public void setMinInterestMonths(int minInterestMonths) { this.minInterestMonths = minInterestMonths; }

    public int getGracePeriodDays() { return gracePeriodDays; }
    public void setGracePeriodDays(int gracePeriodDays) { this.gracePeriodDays = gracePeriodDays; }

    public String getDayCountConvention() { return dayCountConvention; }
    public void setDayCountConvention(String dayCountConvention) { this.dayCountConvention = dayCountConvention; }

    public String getRoundingRule() { return roundingRule; }
    public void setRoundingRule(String roundingRule) { this.roundingRule = roundingRule; }

    public BigDecimal getLateFeeRate() { return lateFeeRate; }
    public void setLateFeeRate(BigDecimal lateFeeRate) { this.lateFeeRate = lateFeeRate; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}
