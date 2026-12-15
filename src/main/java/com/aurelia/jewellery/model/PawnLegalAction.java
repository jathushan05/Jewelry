package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class PawnLegalAction {
    private int id;
    private int pawnId;
    private String pawnTicketNumber;
    private String previousStatus;
    private String newStatus;
    private Date noticeDate;
    private String noticeType;
    private String noticeReference;
    private String noticeDeliveryStatus;
    private String legalReviewStatus;
    private boolean auctionApproved;
    private Date auctionDate;
    private BigDecimal auctionAmount;
    private String settlementDetails;
    private String actionNotes;
    private Integer changedBy;
    private String changedByName;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getPawnId() { return pawnId; }
    public void setPawnId(int pawnId) { this.pawnId = pawnId; }

    public String getPawnTicketNumber() { return pawnTicketNumber; }
    public void setPawnTicketNumber(String pawnTicketNumber) { this.pawnTicketNumber = pawnTicketNumber; }

    public String getPreviousStatus() { return previousStatus; }
    public void setPreviousStatus(String previousStatus) { this.previousStatus = previousStatus; }

    public String getNewStatus() { return newStatus; }
    public void setNewStatus(String newStatus) { this.newStatus = newStatus; }

    public Date getNoticeDate() { return noticeDate; }
    public void setNoticeDate(Date noticeDate) { this.noticeDate = noticeDate; }

    public String getNoticeType() { return noticeType; }
    public void setNoticeType(String noticeType) { this.noticeType = noticeType; }

    public String getNoticeReference() { return noticeReference; }
    public void setNoticeReference(String noticeReference) { this.noticeReference = noticeReference; }

    public String getNoticeDeliveryStatus() { return noticeDeliveryStatus; }
    public void setNoticeDeliveryStatus(String noticeDeliveryStatus) { this.noticeDeliveryStatus = noticeDeliveryStatus; }

    public String getLegalReviewStatus() { return legalReviewStatus; }
    public void setLegalReviewStatus(String legalReviewStatus) { this.legalReviewStatus = legalReviewStatus; }

    public boolean isAuctionApproved() { return auctionApproved; }
    public void setAuctionApproved(boolean auctionApproved) { this.auctionApproved = auctionApproved; }

    public Date getAuctionDate() { return auctionDate; }
    public void setAuctionDate(Date auctionDate) { this.auctionDate = auctionDate; }

    public BigDecimal getAuctionAmount() { return auctionAmount; }
    public void setAuctionAmount(BigDecimal auctionAmount) { this.auctionAmount = auctionAmount; }

    public String getSettlementDetails() { return settlementDetails; }
    public void setSettlementDetails(String settlementDetails) { this.settlementDetails = settlementDetails; }

    public String getActionNotes() { return actionNotes; }
    public void setActionNotes(String actionNotes) { this.actionNotes = actionNotes; }

    public Integer getChangedBy() { return changedBy; }
    public void setChangedBy(Integer changedBy) { this.changedBy = changedBy; }

    public String getChangedByName() { return changedByName; }
    public void setChangedByName(String changedByName) { this.changedByName = changedByName; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
