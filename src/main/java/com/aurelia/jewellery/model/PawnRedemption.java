package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class PawnRedemption {
    private int id;
    private int pawnId;
    private String pawnTicketNumber;
    private String customerName;
    private String customerCode;
    private String goldCode;
    private String goldType;
    private String goldModel;
    private BigDecimal goldWeight;
    private Date pawnDate;
    private Date redemptionDate;
    private BigDecimal finalPrincipalPaid;
    private BigDecimal finalInterestPaid;
    private BigDecimal totalSettlement;
    private Integer handedOverBy;
    private String handedOverByName;
    private String receivedByName;
    private String confirmationNotes;
    private boolean handoverConfirmed;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getPawnId() { return pawnId; }
    public void setPawnId(int pawnId) { this.pawnId = pawnId; }

    public String getPawnTicketNumber() { return pawnTicketNumber; }
    public void setPawnTicketNumber(String pawnTicketNumber) { this.pawnTicketNumber = pawnTicketNumber; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerCode() { return customerCode; }
    public void setCustomerCode(String customerCode) { this.customerCode = customerCode; }

    public String getGoldCode() { return goldCode; }
    public void setGoldCode(String goldCode) { this.goldCode = goldCode; }

    public String getGoldType() { return goldType; }
    public void setGoldType(String goldType) { this.goldType = goldType; }

    public String getGoldModel() { return goldModel; }
    public void setGoldModel(String goldModel) { this.goldModel = goldModel; }

    public BigDecimal getGoldWeight() { return goldWeight; }
    public void setGoldWeight(BigDecimal goldWeight) { this.goldWeight = goldWeight; }

    public Date getPawnDate() { return pawnDate; }
    public void setPawnDate(Date pawnDate) { this.pawnDate = pawnDate; }

    public Date getRedemptionDate() { return redemptionDate; }
    public void setRedemptionDate(Date redemptionDate) { this.redemptionDate = redemptionDate; }

    public BigDecimal getFinalPrincipalPaid() { return finalPrincipalPaid; }
    public void setFinalPrincipalPaid(BigDecimal finalPrincipalPaid) { this.finalPrincipalPaid = finalPrincipalPaid; }

    public BigDecimal getFinalInterestPaid() { return finalInterestPaid; }
    public void setFinalInterestPaid(BigDecimal finalInterestPaid) { this.finalInterestPaid = finalInterestPaid; }

    public BigDecimal getTotalSettlement() { return totalSettlement; }
    public void setTotalSettlement(BigDecimal totalSettlement) { this.totalSettlement = totalSettlement; }

    public Integer getHandedOverBy() { return handedOverBy; }
    public void setHandedOverBy(Integer handedOverBy) { this.handedOverBy = handedOverBy; }

    public String getHandedOverByName() { return handedOverByName; }
    public void setHandedOverByName(String handedOverByName) { this.handedOverByName = handedOverByName; }

    public String getReceivedByName() { return receivedByName; }
    public void setReceivedByName(String receivedByName) { this.receivedByName = receivedByName; }

    public String getConfirmationNotes() { return confirmationNotes; }
    public void setConfirmationNotes(String confirmationNotes) { this.confirmationNotes = confirmationNotes; }

    public boolean isHandoverConfirmed() { return handoverConfirmed; }
    public void setHandoverConfirmed(boolean handoverConfirmed) { this.handoverConfirmed = handoverConfirmed; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
