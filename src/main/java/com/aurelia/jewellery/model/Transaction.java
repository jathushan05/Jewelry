package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class Transaction {
    private int id;
    private String receiptNumber;
    private int customerId;
    private String customerName;
    private String customerCode;
    private String customerContact;
    private String areaName;
    private int paymentPlanId;
    private String planCode;
    private BigDecimal planTotalAmount;
    private BigDecimal planRemainingAfter;
    private Date paymentDate;
    private BigDecimal amount;
    private String paymentMethod;
    private String referenceNumber;
    private String remarks;
    private Integer recordedBy;
    private String recordedByName;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getReceiptNumber() { return receiptNumber; }
    public void setReceiptNumber(String receiptNumber) { this.receiptNumber = receiptNumber; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public String getCustomerContact() { return customerContact; }
    public void setCustomerContact(String customerContact) { this.customerContact = customerContact; }

    public String getAreaName() { return areaName; }
    public void setAreaName(String areaName) { this.areaName = areaName; }

    public int getPaymentPlanId() { return paymentPlanId; }
    public void setPaymentPlanId(int paymentPlanId) { this.paymentPlanId = paymentPlanId; }

    public String getPlanCode() { return planCode; }
    public void setPlanCode(String planCode) { this.planCode = planCode; }

    public BigDecimal getPlanTotalAmount() { return planTotalAmount; }
    public void setPlanTotalAmount(BigDecimal planTotalAmount) { this.planTotalAmount = planTotalAmount; }

    public BigDecimal getPlanRemainingAfter() { return planRemainingAfter; }
    public void setPlanRemainingAfter(BigDecimal planRemainingAfter) { this.planRemainingAfter = planRemainingAfter; }

    public Date getPaymentDate() { return paymentDate; }
    public void setPaymentDate(Date paymentDate) { this.paymentDate = paymentDate; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getReferenceNumber() { return referenceNumber; }
    public void setReferenceNumber(String referenceNumber) { this.referenceNumber = referenceNumber; }

    public String getRemarks() { return remarks; }
    public void setRemarks(String remarks) { this.remarks = remarks; }

    public Integer getRecordedBy() { return recordedBy; }
    public void setRecordedBy(Integer recordedBy) { this.recordedBy = recordedBy; }

    public String getRecordedByName() { return recordedByName; }
    public void setRecordedByName(String recordedByName) { this.recordedByName = recordedByName; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
