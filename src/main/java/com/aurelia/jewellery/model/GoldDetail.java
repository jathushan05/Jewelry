package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class GoldDetail {
    private int id;
    private String goldCode;
    private int customerId;
    private String customerName;
    private String customerCode;
    private String goldType;
    private String goldModel;
    private BigDecimal goldWeight;
    private BigDecimal pricePerGram;
    private int timePeriod;
    private Date startDate;
    private BigDecimal totalGoldPrice;
    private String notes;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getGoldCode() { return goldCode; }
    public void setGoldCode(String goldCode) { this.goldCode = goldCode; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public String getGoldType() { return goldType; }
    public void setGoldType(String goldType) { this.goldType = goldType; }

    public String getGoldModel() { return goldModel; }
    public void setGoldModel(String goldModel) { this.goldModel = goldModel; }

    public BigDecimal getGoldWeight() { return goldWeight; }
    public void setGoldWeight(BigDecimal goldWeight) { this.goldWeight = goldWeight; }

    public BigDecimal getPricePerGram() { return pricePerGram; }
    public void setPricePerGram(BigDecimal pricePerGram) { this.pricePerGram = pricePerGram; }

    public int getTimePeriod() { return timePeriod; }
    public void setTimePeriod(int timePeriod) { this.timePeriod = timePeriod; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public BigDecimal getTotalGoldPrice() { return totalGoldPrice; }
    public void setTotalGoldPrice(BigDecimal totalGoldPrice) { this.totalGoldPrice = totalGoldPrice; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
