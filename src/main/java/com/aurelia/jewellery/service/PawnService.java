package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.dao.GoldCustodyDAO;
import com.aurelia.jewellery.dao.GoldDAO;
import com.aurelia.jewellery.dao.InterestConfigDAO;
import com.aurelia.jewellery.dao.PawnAgreementDAO;
import com.aurelia.jewellery.dao.PawnLegalDAO;
import com.aurelia.jewellery.dao.PawnRedemptionDAO;
import com.aurelia.jewellery.dao.PawnRepaymentDAO;
import com.aurelia.jewellery.model.GoldCustody;
import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.model.InterestConfig;
import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.model.PawnLegalAction;
import com.aurelia.jewellery.model.PawnRedemption;
import com.aurelia.jewellery.model.PawnRepayment;
import com.aurelia.jewellery.util.ValidationUtil;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public class PawnService {

    private static final Set<String> VALID_REPAY_TYPES = Set.of("FULL", "PARTIAL", "INTEREST_ONLY", "PRINCIPAL_ONLY", "RENEWAL");
    private static final Set<String> VALID_METHODS = Set.of("CASH", "CARD", "BANK_TRANSFER", "CHEQUE", "ONLINE");
    private static final Set<String> VALID_LEGAL_STATUSES = Set.of(
            "OVERDUE", "NOTICE_SENT", "AUCTION_ELIGIBLE", "AUCTION_PENDING", "CLOSED_AFTER_SETTLEMENT", "AUCTIONED");

    private final InterestConfigDAO configDAO = new InterestConfigDAO();
    private final PawnAgreementDAO pawnDAO = new PawnAgreementDAO();
    private final PawnRepaymentDAO repaymentDAO = new PawnRepaymentDAO();
    private final PawnRedemptionDAO redemptionDAO = new PawnRedemptionDAO();
    private final PawnLegalDAO legalDAO = new PawnLegalDAO();
    private final GoldCustodyDAO custodyDAO = new GoldCustodyDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final GoldDAO goldDAO = new GoldDAO();

    public InterestConfig getInterestConfig() throws SQLException {
        return configDAO.getConfig();
    }

    public void updateInterestConfig(BigDecimal rate, BigDecimal firstMonth7dRate, boolean useFirstMonthRule,
                                     int graceDays, String rounding, BigDecimal lateFee,
                                     String amountRangesJson, String slabRatesJson) throws SQLException {
        if (rate.compareTo(BigDecimal.ZERO) <= 0 || rate.compareTo(new BigDecimal("100")) > 0) {
            throw new IllegalArgumentException("Interest rate must be between 0.01% and 100%.");
        }
        if (firstMonth7dRate != null && (firstMonth7dRate.compareTo(BigDecimal.ZERO) < 0 || firstMonth7dRate.compareTo(new BigDecimal("100")) > 0)) {
            throw new IllegalArgumentException("First month (0-7 days) rate must be between 0% and 100%.");
        }
        if (graceDays < 0) {
            throw new IllegalArgumentException("Grace period cannot be negative.");
        }
        InterestConfig c = new InterestConfig();
        c.setDefaultInterestRate(rate.setScale(2, RoundingMode.HALF_UP));
        c.setFirstMonth7dRate(firstMonth7dRate != null ? firstMonth7dRate.setScale(2, RoundingMode.HALF_UP) : new BigDecimal("1.00"));
        c.setUseFirstMonthRule(useFirstMonthRule);
        c.setInterestRateType("MONTHLY");
        c.setCalculationMethod("SIMPLE");
        c.setMinInterestMonths(1);
        c.setGracePeriodDays(graceDays);
        c.setDayCountConvention("COMPLETE_MONTHS");
        c.setRoundingRule(ValidationUtil.isBlank(rounding) ? "HALF_UP" : rounding.trim());
        c.setLateFeeRate(lateFee.setScale(2, RoundingMode.HALF_UP));
        c.setAmountRangesJson(InterestConfig.normalizeAmountRangesJson(amountRangesJson));
        c.setSlabRatesJson(ValidationUtil.trimOrEmpty(slabRatesJson));
        configDAO.updateConfig(c);
    }

    public List<PawnAgreement> searchPawns(String search, String status) throws SQLException {
        return pawnDAO.findAll(search, status);
    }

    public List<PawnAgreement> searchPawns(String search, String status, String pawnType,
                                           String fromDate, String toDate) throws SQLException {
        return pawnDAO.findAll(search, status, pawnType, parseOptionalDate(fromDate), parseOptionalDate(toDate), null);
    }

    public List<PawnAgreement> searchPawns(String search, String status, String pawnType,
                                           String fromDate, String toDate, String sortBy) throws SQLException {
        return pawnDAO.findAll(search, status, pawnType, parseOptionalDate(fromDate), parseOptionalDate(toDate), sortBy);
    }

    public java.util.Map<String, BigDecimal[]> getTotalsByPawnType(String search, String status,
            String fromDate, String toDate) throws SQLException {
        return pawnDAO.totalsByType(search, status, parseOptionalDate(fromDate), parseOptionalDate(toDate));
    }

    private static Date parseOptionalDate(String s) {
        return ValidationUtil.isBlank(s) ? null : Date.valueOf(ValidationUtil.parseDate(s, "Date"));
    }

    /** Validates the mandatory pawn type; returns BANK or SHOP. */
    public static String requirePawnType(String raw) {
        String t = raw == null ? "" : raw.trim().toUpperCase();
        if (!"BANK".equals(t) && !"SHOP".equals(t)) {
            throw new IllegalArgumentException("Please select a Pawn Type (Bank Pawn or Shop Pawn).");
        }
        return t;
    }

    public List<PawnAgreement> getOpenPawns() throws SQLException {
        return pawnDAO.findOpenPawns();
    }

    public List<PawnAgreement> getDueWithinOneMonthPawns() throws SQLException {
        return pawnDAO.findDueWithinOneMonth();
    }

    public List<PawnAgreement> searchOverduePawns(String search, String status) throws SQLException {
        return pawnDAO.findOverdueAndLegalPawns(search, status);
    }

    public List<PawnAgreement> searchOverduePawns(String search, String status, String pawnType) throws SQLException {
        return pawnDAO.findOverdueAndLegalPawns(search, status, pawnType, null);
    }

    public List<PawnAgreement> searchOverduePawns(String search, String status, String pawnType, String sortBy) throws SQLException {
        return pawnDAO.findOverdueAndLegalPawns(search, status, pawnType, sortBy);
    }

    public PawnAgreement getPawnById(int id) throws SQLException {
        return pawnDAO.findById(id);
    }

    public PawnAgreement findPawnForRedemption(String query) throws SQLException {
        return pawnDAO.findByTicketOrCustomer(ValidationUtil.requireNonBlank(query, "Search Query"));
    }

    private final GoldService goldService = new GoldService();

    public int createPawnAgreementWithNewGold(String pawnType, String pawnTicketNumber, int customerId,
                                              String goldType, String goldModel, BigDecimal goldWeight,
                                              BigDecimal pricePerGram, String goldNotes,
                                              String pawnDateStr, BigDecimal loanAmount,
                                              int durationMonths, Integer createdBy) throws SQLException {
        String cleanType = requirePawnType(pawnType);
        String cleanTicket = ValidationUtil.requireNonBlank(pawnTicketNumber, "Pawn ID / Ticket Number");
        if (pawnDAO.existsByTicketNumber(cleanTicket)) {
            throw new IllegalArgumentException("Pawn ID '" + cleanTicket + "' already exists. Please enter a unique Pawn ID.");
        }
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        if (durationMonths <= 0 || durationMonths > 60) {
            throw new IllegalArgumentException("Loan duration must be between 1 and 60 months.");
        }
        String startDateStr = ValidationUtil.isBlank(pawnDateStr) ? LocalDate.now().toString() : pawnDateStr;
        int goldId = goldService.createGoldDetail(
                customerId, goldType, goldModel, goldWeight, pricePerGram, durationMonths, startDateStr, goldNotes);

        return createPawnAgreement(
                cleanType, cleanTicket, customerId, goldId, startDateStr, loanAmount,
                durationMonths, null, "Main Vault", "VAULT", createdBy);
    }

    public int createPawnAgreement(String pawnType, String pawnTicketNumber, int customerId, int goldId, String pawnDateStr, BigDecimal loanAmount,
                                   int durationMonths, String agreedTerms, String storageLocation,
                                   String lockerNumber, Integer createdBy) throws SQLException {
        String cleanTicket = ValidationUtil.requireNonBlank(pawnTicketNumber, "Pawn ID / Ticket Number");
        if (pawnDAO.existsByTicketNumber(cleanTicket)) {
            throw new IllegalArgumentException("Pawn ID '" + cleanTicket + "' already exists. Please enter a unique Pawn ID.");
        }
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        GoldDetail gold = goldDAO.findById(goldId);
        if (gold == null || gold.getCustomerId() != customerId) {
            throw new IllegalArgumentException("Selected gold item must belong to the chosen customer.");
        }
        if (pawnDAO.existsActiveForGold(goldId)) {
            throw new IllegalArgumentException("This gold item is already pledged under an active pawn agreement.");
        }
        if (durationMonths <= 0 || durationMonths > 60) {
            throw new IllegalArgumentException("Loan duration must be between 1 and 60 months.");
        }

        LocalDate pawnDate = ValidationUtil.isBlank(pawnDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(pawnDateStr, "Pawn Date");
        LocalDate dueDate = pawnDate.plusMonths(durationMonths);

        InterestConfig cfg = configDAO.getConfig();

        PawnAgreement pawn = new PawnAgreement();
        pawn.setPawnTicketNumber(cleanTicket);
        pawn.setPawnType(requirePawnType(pawnType));
        pawn.setCustomerId(customerId);
        pawn.setGoldId(goldId);
        pawn.setGoldWeight(gold.getGoldWeight());
        pawn.setPawnDate(Date.valueOf(pawnDate));
        BigDecimal scaledLoan = loanAmount.setScale(2, RoundingMode.HALF_UP);
        pawn.setLoanAmount(scaledLoan);
        pawn.setOutstandingPrincipal(scaledLoan);
        pawn.setInterestRate(cfg.resolveRateForAmount(scaledLoan));
        pawn.setFirstMonth7dRate(cfg.getFirstMonth7dRate());
        pawn.setUseFirstMonthRule(cfg.isUseFirstMonthRule());
        pawn.setSlabRatesJson(cfg.resolveSlabRatesForAmount(scaledLoan));
        pawn.setInterestRateType(cfg.getInterestRateType());
        pawn.setInterestMethod(cfg.getCalculationMethod());
        pawn.setDayCountConvention(cfg.getDayCountConvention());
        pawn.setMinInterestMonths(cfg.getMinInterestMonths());
        pawn.setGracePeriodDays(cfg.getGracePeriodDays());
        pawn.setRoundingRule(cfg.getRoundingRule());
        pawn.setLateFeeRate(cfg.getLateFeeRate());
        pawn.setLoanDurationMonths(durationMonths);
        pawn.setDueDate(Date.valueOf(dueDate));
        pawn.setAgreedTerms(ValidationUtil.isBlank(agreedTerms)
                ? "Standard Pawnbroking Agreement Terms." : agreedTerms.trim());
        pawn.setPawnStatus(dueDate.isBefore(LocalDate.now()) ? "OVERDUE" : "ACTIVE");
        pawn.setCreatedBy(createdBy);

        String loc = ValidationUtil.isBlank(storageLocation) ? "Main Vault" : storageLocation.trim();
        String locker = ValidationUtil.isBlank(lockerNumber) ? "VAULT" : lockerNumber.trim();
        String desc = gold.getGoldType() + " " + gold.getGoldModel() + " (" + gold.getGoldWeight() + "g)";

        return pawnDAO.insertWithCustody(pawn, loc, locker, desc);
    }

    public void updatePawnAgreement(int id, String pawnType, String pawnTicketNumber, int customerId,
                                    String pawnDateStr, BigDecimal loanAmount,
                                    int durationMonths) throws SQLException {
        PawnAgreement existing = pawnDAO.findById(id);
        if (existing == null) {
            throw new IllegalArgumentException("Pawn agreement not found.");
        }
        String cleanTicket = ValidationUtil.requireNonBlank(pawnTicketNumber, "Pawn ID / Ticket Number");
        if (!cleanTicket.equalsIgnoreCase(existing.getPawnTicketNumber())
                && pawnDAO.existsByTicketNumber(cleanTicket)) {
            throw new IllegalArgumentException("Pawn ID '" + cleanTicket + "' already exists.");
        }
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        if (durationMonths <= 0 || durationMonths > 60) {
            throw new IllegalArgumentException("Loan duration must be between 1 and 60 months.");
        }
        LocalDate pawnDate = ValidationUtil.parseDate(pawnDateStr, "Pawn Date");
        LocalDate dueDate = pawnDate.plusMonths(durationMonths);

        BigDecimal newLoan = loanAmount.setScale(2, RoundingMode.HALF_UP);
        BigDecimal alreadyPaidPrincipal = existing.getLoanAmount().subtract(existing.getOutstandingPrincipal()).max(BigDecimal.ZERO);
        if (newLoan.compareTo(alreadyPaidPrincipal) < 0) {
            throw new IllegalArgumentException("Loan amount cannot be less than principal already repaid (" + alreadyPaidPrincipal + ").");
        }
        BigDecimal newOutstanding = newLoan.subtract(alreadyPaidPrincipal).max(BigDecimal.ZERO);

        existing.setPawnTicketNumber(cleanTicket);
        existing.setPawnType(requirePawnType(pawnType));
        existing.setCustomerId(customerId);
        existing.setPawnDate(Date.valueOf(pawnDate));
        existing.setLoanAmount(newLoan);
        existing.setOutstandingPrincipal(newOutstanding);
        existing.setLoanDurationMonths(durationMonths);
        existing.setDueDate(Date.valueOf(dueDate));
        if (!"REDEEMED".equals(existing.getPawnStatus()) && !"AUCTIONED".equals(existing.getPawnStatus())
                && !"SHOP_OWNED".equals(existing.getPawnStatus())) {
            existing.setPawnStatus(dueDate.isBefore(LocalDate.now()) ? "OVERDUE" : "ACTIVE");
        }
        pawnDAO.update(existing);
    }

    public void deletePawnAgreement(int id) throws SQLException {
        if (pawnDAO.findById(id) == null) {
            throw new IllegalArgumentException("Pawn agreement not found.");
        }
        if (pawnDAO.hasRepayments(id)) {
            throw new IllegalArgumentException("Cannot delete this pawn agreement because repayments have already been recorded.");
        }
        pawnDAO.delete(id);
    }

    public List<PawnRepayment> searchRepayments(String search, String fromDate, String toDate) throws SQLException {
        return repaymentDAO.findAll(search, fromDate, toDate, null);
    }

    public List<PawnRepayment> searchRepayments(String search, String fromDate, String toDate, String sortBy) throws SQLException {
        return repaymentDAO.findAll(search, fromDate, toDate, sortBy);
    }

    public List<PawnRepayment> getRepaymentsByPawn(int pawnId) throws SQLException {
        return repaymentDAO.findByPawnId(pawnId);
    }

    public PawnRepayment getRepaymentById(int id) throws SQLException {
        return repaymentDAO.findById(id);
    }

    public void deleteGoldRedemptionForRepayment(int repaymentId) throws SQLException {
        PawnRepayment repayment = repaymentDAO.findById(repaymentId);
        if (repayment == null) {
            throw new IllegalArgumentException("Repayment not found.");
        }
        redemptionDAO.deleteGoldRedemptionByPawnId(repayment.getPawnId());
    }

    public void finalizeOverdueAsShopOwned(int pawnId, Integer adminId) throws SQLException {
        PawnAgreement pawn = pawnDAO.findById(pawnId);
        if (pawn == null) {
            throw new IllegalArgumentException("Pawn agreement not found.");
        }
        pawnDAO.finalizeAsShopOwned(pawnId, adminId);
    }

    public List<GoldCustody> getShopOwnedItems(String search) throws SQLException {
        return custodyDAO.findShopOwned(search);
    }

    public int recordRepayment(int pawnId, String paymentDateStr, String paymentType,
                               BigDecimal principalPaid, BigDecimal interestPaid, BigDecimal lateCharges,
                               String paymentMethod, String referenceNumber, String remarks, Integer receivedBy) throws SQLException {
        String type = ValidationUtil.requireNonBlank(paymentType, "Payment Type").toUpperCase();
        if (!VALID_REPAY_TYPES.contains(type)) {
            throw new IllegalArgumentException("Invalid repayment type.");
        }
        String method = ValidationUtil.requireNonBlank(paymentMethod, "Payment Method").toUpperCase();
        if (!VALID_METHODS.contains(method)) {
            throw new IllegalArgumentException("Invalid payment method.");
        }

        BigDecimal total = principalPaid.add(interestPaid).add(lateCharges).setScale(2, RoundingMode.HALF_UP);
        if (total.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Total payment amount must be greater than zero.");
        }
        LocalDate payDate = ValidationUtil.isBlank(paymentDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(paymentDateStr, "Payment Date");

        PawnRepayment r = new PawnRepayment();
        r.setPawnId(pawnId);
        r.setPaymentDate(Date.valueOf(payDate));
        r.setPaymentType(type);
        r.setPrincipalPaid(principalPaid.setScale(2, RoundingMode.HALF_UP));
        r.setInterestPaid(interestPaid.setScale(2, RoundingMode.HALF_UP));
        r.setLateCharges(lateCharges.setScale(2, RoundingMode.HALF_UP));
        r.setTotalAmountPaid(total);
        r.setPaymentMethod(method);
        r.setReferenceNumber(ValidationUtil.trimOrEmpty(referenceNumber));
        r.setRemarks(ValidationUtil.trimOrEmpty(remarks));
        r.setReceivedBy(receivedBy);
        return repaymentDAO.recordRepayment(r);
    }

    /**
     * Any open pledge with a zero balance is treated as fully repaid:
     * gold is handed over and a redemption record is written automatically.
     */
    public void autoHandoverFullyPaidPawns(Integer staffId) throws SQLException {
        List<PawnAgreement> openPawns = pawnDAO.findOpenPawns();
        for (PawnAgreement pawn : openPawns) {
            if (pawn.getTotalRedemptionDue() == null
                    || pawn.getTotalRedemptionDue().compareTo(BigDecimal.ZERO) != 0) {
                continue;
            }
            if (redemptionDAO.findByPawnId(pawn.getId()) != null) {
                redemptionDAO.closePawnAlreadyRedeemed(pawn.getId(), staffId);
                continue;
            }
            String receivedBy = pawn.getCustomerName() != null && !pawn.getCustomerName().isBlank()
                    ? pawn.getCustomerName()
                    : "Customer";
            try {
                redemptionDAO.redeemPawn(
                        pawn.getId(),
                        Date.valueOf(LocalDate.now()),
                        BigDecimal.ZERO,
                        "CASH",
                        null,
                        staffId,
                        receivedBy,
                        "Automatically recorded after full repayment",
                        true
                );
            } catch (IllegalArgumentException ignored) {
                // Already redeemed or closed in a concurrent request.
            }
        }
    }

    public List<PawnRedemption> getAllRedemptions() throws SQLException {
        return redemptionDAO.findAllRedemptions();
    }

    public PawnRedemption getRedemptionByPawn(int pawnId) throws SQLException {
        return redemptionDAO.findByPawnId(pawnId);
    }

    public int redeemPawn(int pawnId, String redemptionDateStr, BigDecimal paymentAmount,
                          String paymentMethod, String referenceNumber, Integer handedOverBy,
                          String receivedByName, String notes, boolean handoverConfirmed) throws SQLException {
        LocalDate rDate = ValidationUtil.isBlank(redemptionDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(redemptionDateStr, "Redemption Date");
        String recv = ValidationUtil.requireNonBlank(receivedByName, "Gold Received By (Customer/Representative)");
        return redemptionDAO.redeemPawn(
                pawnId, Date.valueOf(rDate), paymentAmount, paymentMethod, referenceNumber,
                handedOverBy, recv, ValidationUtil.trimOrEmpty(notes), handoverConfirmed);
    }

    public List<PawnLegalAction> getLegalHistory(int pawnId) throws SQLException {
        return legalDAO.findByPawnId(pawnId);
    }

    public List<PawnLegalAction> getRecentLegalActions(int limit) throws SQLException {
        return legalDAO.findRecent(limit);
    }

    public void recordLegalAction(int pawnId, String newStatus, String noticeDateStr, String noticeType,
                                  String noticeReference, String noticeDeliveryStatus, String legalReviewStatus,
                                  boolean auctionApproved, String auctionDateStr, BigDecimal auctionAmount,
                                  String settlementDetails, String actionNotes, Integer adminId) throws SQLException {
        String status = ValidationUtil.requireNonBlank(newStatus, "New Status").toUpperCase();
        if (!VALID_LEGAL_STATUSES.contains(status)) {
            throw new IllegalArgumentException("Invalid legal status transition.");
        }
        PawnLegalAction la = new PawnLegalAction();
        la.setPawnId(pawnId);
        la.setNewStatus(status);
        la.setNoticeDate(ValidationUtil.isBlank(noticeDateStr) ? null : Date.valueOf(ValidationUtil.parseDate(noticeDateStr, "Notice Date")));
        la.setNoticeType(ValidationUtil.trimOrEmpty(noticeType));
        la.setNoticeReference(ValidationUtil.trimOrEmpty(noticeReference));
        la.setNoticeDeliveryStatus(ValidationUtil.trimOrEmpty(noticeDeliveryStatus));
        la.setLegalReviewStatus(ValidationUtil.trimOrEmpty(legalReviewStatus));
        la.setAuctionApproved(auctionApproved);
        la.setAuctionDate(ValidationUtil.isBlank(auctionDateStr) ? null : Date.valueOf(ValidationUtil.parseDate(auctionDateStr, "Auction Date")));
        la.setAuctionAmount(auctionAmount);
        la.setSettlementDetails(ValidationUtil.trimOrEmpty(settlementDetails));
        la.setActionNotes(ValidationUtil.trimOrEmpty(actionNotes));
        la.setChangedBy(adminId);
        legalDAO.recordLegalAction(la);
    }

    public List<GoldCustody> searchCustody(String search, String status) throws SQLException {
        return custodyDAO.findAll(search, status);
    }

    public GoldCustody getCustodyById(int id) throws SQLException {
        return custodyDAO.findById(id);
    }

    public void updateCustody(int id, String storageLocation, String lockerNumber, String goldDescription, String photoPath) throws SQLException {
        if (custodyDAO.findById(id) == null) {
            throw new IllegalArgumentException("Custody packet not found.");
        }
        custodyDAO.updateLocationAndPhoto(
                id,
                ValidationUtil.requireNonBlank(storageLocation, "Storage Location"),
                ValidationUtil.requireNonBlank(lockerNumber, "Locker Number"),
                ValidationUtil.requireNonBlank(goldDescription, "Gold Description"),
                photoPath);
    }
}
