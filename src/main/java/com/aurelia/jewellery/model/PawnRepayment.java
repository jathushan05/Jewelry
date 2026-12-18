package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class PawnRepayment {
    private int id;
    private String receiptNumber;
    private int pawnId;
    private String pawnTicketNumber;
    private int customerId;
    private String customerName;
    private String customerCode;
    private Date pawnDate;
    private Date paymentDate;
    private String paymentType;
    private BigDecimal principalPaid;
    private BigDecimal interestPaid;
    private BigDecimal lateCharges;
    private BigDecimal totalAmountPaid;
    private String paymentMethod;
    private String referenceNumber;
    private String remarks;
    private Integer receivedBy;
    private String receivedByName;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getReceiptNumber() { return receiptNumber; }
    public void setReceiptNumber(String receiptNumber) { this.receiptNumber = receiptNumber; }

    public int getPawnId() { return pawnId; }
    public void setPawnId(int pawnId) { this.pawnId = pawnId; }

    public String getPawnTicketNumber() { return pawnTicketNumber; }
    public void setPawnTicketNumber(String pawnTicketNumber) { this.pawnTicketNumber = pawnTicketNumber; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public Date getPawnDate() { return pawnDate; }
    public void setPawnDate(Date pawnDate) { this.pawnDate = pawnDate; }

    public Date getPaymentDate() { return paymentDate; }
    public void setPaymentDate(Date paymentDate) { this.paymentDate = paymentDate; }

    public String getPaymentType() { return paymentType; }
    public void setPaymentType(String paymentType) { this.paymentType = paymentType; }

    public BigDecimal getPrincipalPaid() { return principalPaid; }
    public void setPrincipalPaid(BigDecimal principalPaid) { this.principalPaid = principalPaid; }

    public BigDecimal getInterestPaid() { return interestPaid; }
    public void setInterestPaid(BigDecimal interestPaid) { this.interestPaid = interestPaid; }

    public BigDecimal getLateCharges() { return lateCharges; }
    public void setLateCharges(BigDecimal lateCharges) { this.lateCharges = lateCharges; }

    public BigDecimal getTotalAmountPaid() { return totalAmountPaid; }
    public void setTotalAmountPaid(BigDecimal totalAmountPaid) { this.totalAmountPaid = totalAmountPaid; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getReferenceNumber() { return referenceNumber; }
    public void setReferenceNumber(String referenceNumber) { this.referenceNumber = referenceNumber; }

    public String getRemarks() { return remarks; }
    public void setRemarks(String remarks) { this.remarks = remarks; }

    public Integer getReceivedBy() { return receivedBy; }
    public void setReceivedBy(Integer receivedBy) { this.receivedBy = receivedBy; }

    public String getReceivedByName() { return receivedByName; }
    public void setReceivedByName(String receivedByName) { this.receivedByName = receivedByName; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
