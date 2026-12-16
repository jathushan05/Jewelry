package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class GoldCustody {
    private int id;
    private String packetNumber;
    private int pawnId;
    private String pawnTicketNumber;
    private String pawnStatus;
    private int customerId;
    private String customerName;
    private String customerCode;
    private int goldId;
    private String goldDescription;
    private String goldPhotoPath;
    private BigDecimal goldWeight;
    private String storageLocation;
    private String lockerNumber;
    private String packetStatus;
    private Integer receivedBy;
    private String receivedByName;
    private Integer releasedBy;
    private String releasedByName;
    private Date handoverDate;
    private Timestamp createdAt;
    private String goldType;
    private String goldModel;
    private String goldCode;
    private BigDecimal loanAmount;
    private Date dueDate;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getPacketNumber() { return packetNumber; }
    public void setPacketNumber(String packetNumber) { this.packetNumber = packetNumber; }

    public int getPawnId() { return pawnId; }
    public void setPawnId(int pawnId) { this.pawnId = pawnId; }

    public String getPawnTicketNumber() { return pawnTicketNumber; }
    public void setPawnTicketNumber(String pawnTicketNumber) { this.pawnTicketNumber = pawnTicketNumber; }

    public String getPawnStatus() { return pawnStatus; }
    public void setPawnStatus(String pawnStatus) { this.pawnStatus = pawnStatus; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public int getGoldId() { return goldId; }
    public void setGoldId(int goldId) { this.goldId = goldId; }

    public String getGoldDescription() { return goldDescription; }
    public void setGoldDescription(String goldDescription) { this.goldDescription = goldDescription; }

    public String getGoldPhotoPath() { return goldPhotoPath; }
    public void setGoldPhotoPath(String goldPhotoPath) { this.goldPhotoPath = goldPhotoPath; }

    public BigDecimal getGoldWeight() { return goldWeight; }
    public void setGoldWeight(BigDecimal goldWeight) { this.goldWeight = goldWeight; }

    public String getStorageLocation() { return storageLocation; }
    public void setStorageLocation(String storageLocation) { this.storageLocation = storageLocation; }

    public String getLockerNumber() { return lockerNumber; }
    public void setLockerNumber(String lockerNumber) { this.lockerNumber = lockerNumber; }

    public String getPacketStatus() { return packetStatus; }
    public void setPacketStatus(String packetStatus) { this.packetStatus = packetStatus; }

    public Integer getReceivedBy() { return receivedBy; }
    public void setReceivedBy(Integer receivedBy) { this.receivedBy = receivedBy; }

    public String getReceivedByName() { return receivedByName; }
    public void setReceivedByName(String receivedByName) { this.receivedByName = receivedByName; }

    public Integer getReleasedBy() { return releasedBy; }
    public void setReleasedBy(Integer releasedBy) { this.releasedBy = releasedBy; }

    public String getReleasedByName() { return releasedByName; }
    public void setReleasedByName(String releasedByName) { this.releasedByName = releasedByName; }

    public Date getHandoverDate() { return handoverDate; }
    public void setHandoverDate(Date handoverDate) { this.handoverDate = handoverDate; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getGoldType() { return goldType; }
    public void setGoldType(String goldType) { this.goldType = goldType; }

    public String getGoldModel() { return goldModel; }
    public void setGoldModel(String goldModel) { this.goldModel = goldModel; }

    public String getGoldCode() { return goldCode; }
    public void setGoldCode(String goldCode) { this.goldCode = goldCode; }

    public BigDecimal getLoanAmount() { return loanAmount; }
    public void setLoanAmount(BigDecimal loanAmount) { this.loanAmount = loanAmount; }

    public Date getDueDate() { return dueDate; }
    public void setDueDate(Date dueDate) { this.dueDate = dueDate; }
}
