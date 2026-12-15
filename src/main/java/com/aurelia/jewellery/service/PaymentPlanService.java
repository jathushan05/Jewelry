package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.dao.GoldDAO;
import com.aurelia.jewellery.dao.PaymentPlanDAO;
import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.model.PaymentPlan;
import com.aurelia.jewellery.util.ValidationUtil;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Set;

public class PaymentPlanService {

    private static final Set<String> VALID_STATUSES = Set.of("ACTIVE", "COMPLETED", "OVERDUE", "CANCELLED");
    private static final BigDecimal INTEREST_RATE = new BigDecimal("0.02");

    private final PaymentPlanDAO planDAO = new PaymentPlanDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final GoldDAO goldDAO = new GoldDAO();

    public List<PaymentPlan> searchPlans(String search, String status, boolean overdueOnly) throws SQLException {
        return planDAO.findAll(search, status, overdueOnly);
    }

    public List<PaymentPlan> getOpenPlans() throws SQLException {
        return planDAO.findOpenPlans();
    }

    public List<PaymentPlan> getTermFinishedPlans() throws SQLException {
        return planDAO.findTermFinishedPlans();
    }

    public List<PaymentPlan> getPlansByCustomer(int customerId) throws SQLException {
        return planDAO.findByCustomerId(customerId);
    }

    public PaymentPlan getPlanById(int id) throws SQLException {
        return planDAO.findById(id);
    }

    public static int calculateTimePeriod(LocalDate start, LocalDate end) {
        if (start == null || end == null || end.isBefore(start)) {
            throw new IllegalArgumentException("End Date cannot be earlier than Start Date.");
        }
        long months = ChronoUnit.MONTHS.between(start, end);
        return (int) Math.max(1, months);
    }

    public static BigDecimal calculateInterestAmount(BigDecimal amount, int timePeriod) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Amount must be greater than zero.");
        }
        if (timePeriod <= 0) {
            throw new IllegalArgumentException("Time period must be greater than zero.");
        }
        return amount.multiply(INTEREST_RATE)
                .multiply(BigDecimal.valueOf(timePeriod))
                .setScale(2, RoundingMode.HALF_UP);
    }

    public static BigDecimal calculateTotalPaymentAmount(BigDecimal amount, BigDecimal interestAmount) {
        return amount.add(interestAmount).setScale(2, RoundingMode.HALF_UP);
    }

    public int createPlan(int customerId, int goldId, int numberOfMonths,
                          BigDecimal principalAmount, BigDecimal monthlyPaymentAmount,
                          String startDateStr, String endDateStr, Integer createdBy) throws SQLException {
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        GoldDetail gold = goldDAO.findById(goldId);
        if (gold == null) {
            throw new IllegalArgumentException("Selected gold item does not exist.");
        }
        if (gold.getCustomerId() != customerId) {
            throw new IllegalArgumentException("The selected gold item belongs to another customer.");
        }
        if (planDAO.existsForGold(goldId, null)) {
            throw new IllegalArgumentException("This gold item already has a payment plan.");
        }

        LocalDate start = ValidationUtil.parseDate(startDateStr, "Start Date");
        LocalDate end = ValidationUtil.isBlank(endDateStr)
                ? start.plusMonths(numberOfMonths)
                : ValidationUtil.parseDate(endDateStr, "End Date");
        if (end.isBefore(start)) {
            throw new IllegalArgumentException("End Date cannot be earlier than Start Date.");
        }

        int resolvedMonths = numberOfMonths > 0 ? numberOfMonths : calculateTimePeriod(start, end);
        if (resolvedMonths <= 0 || resolvedMonths > 120) {
            throw new IllegalArgumentException("Time period must be between 1 and 120 months.");
        }

        BigDecimal amount = (principalAmount != null && principalAmount.compareTo(BigDecimal.ZERO) > 0
                ? principalAmount : gold.getTotalGoldPrice()).setScale(2, RoundingMode.HALF_UP);
        BigDecimal interest = calculateInterestAmount(amount, resolvedMonths);
        BigDecimal total = calculateTotalPaymentAmount(amount, interest);
        BigDecimal monthly = monthlyPaymentAmount != null && monthlyPaymentAmount.compareTo(BigDecimal.ZERO) > 0
                ? monthlyPaymentAmount.setScale(2, RoundingMode.HALF_UP)
                : total.divide(BigDecimal.valueOf(resolvedMonths), 2, RoundingMode.HALF_UP);

        String status = end.isBefore(LocalDate.now()) ? "OVERDUE" : "ACTIVE";

        PaymentPlan plan = new PaymentPlan();
        plan.setCustomerId(customerId);
        plan.setGoldId(goldId);
        plan.setNumberOfMonths(resolvedMonths);
        plan.setPrincipalAmount(amount);
        plan.setInterestAmount(interest);
        plan.setTotalPayableAmount(total);
        plan.setMonthlyPaymentAmount(monthly);
        plan.setStartDate(Date.valueOf(start));
        plan.setEndDate(Date.valueOf(end));
        plan.setPaidAmount(BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP));
        plan.setRemainingBalance(total);
        plan.setPaymentStatus(status);
        plan.setCreatedBy(createdBy);
        return planDAO.insert(plan);
    }

    public void updatePlan(int id, int customerId, int goldId, int numberOfMonths,
                           BigDecimal principalAmount, BigDecimal monthlyPaymentAmount,
                           String startDateStr, String endDateStr, String requestedStatus) throws SQLException {
        PaymentPlan existing = planDAO.findById(id);
        if (existing == null) {
            throw new IllegalArgumentException("Payment plan not found.");
        }
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        GoldDetail gold = goldDAO.findById(goldId);
        if (gold == null || gold.getCustomerId() != customerId) {
            throw new IllegalArgumentException("Selected gold item must belong to the chosen customer.");
        }
        if (planDAO.existsForGold(goldId, id)) {
            throw new IllegalArgumentException("The selected gold item is already assigned to another payment plan.");
        }

        LocalDate start = ValidationUtil.parseDate(startDateStr, "Start Date");
        LocalDate end = ValidationUtil.isBlank(endDateStr)
                ? start.plusMonths(numberOfMonths)
                : ValidationUtil.parseDate(endDateStr, "End Date");
        if (end.isBefore(start)) {
            throw new IllegalArgumentException("End Date cannot be earlier than Start Date.");
        }

        int resolvedMonths = numberOfMonths > 0 ? numberOfMonths : calculateTimePeriod(start, end);
        if (resolvedMonths <= 0 || resolvedMonths > 120) {
            throw new IllegalArgumentException("Time period must be between 1 and 120 months.");
        }

        BigDecimal amount = principalAmount.setScale(2, RoundingMode.HALF_UP);
        BigDecimal interest = calculateInterestAmount(amount, resolvedMonths);
        BigDecimal total = calculateTotalPaymentAmount(amount, interest);

        if (total.compareTo(existing.getPaidAmount()) < 0) {
            throw new IllegalArgumentException("Total payment amount (" + total
                    + ") cannot be less than the amount already paid (" + existing.getPaidAmount() + ").");
        }
        BigDecimal monthly = monthlyPaymentAmount != null && monthlyPaymentAmount.compareTo(BigDecimal.ZERO) > 0
                ? monthlyPaymentAmount.setScale(2, RoundingMode.HALF_UP)
                : total.divide(BigDecimal.valueOf(resolvedMonths), 2, RoundingMode.HALF_UP);

        BigDecimal remaining = total.subtract(existing.getPaidAmount()).setScale(2, RoundingMode.HALF_UP);
        String status;
        if ("CANCELLED".equalsIgnoreCase(requestedStatus)) {
            status = "CANCELLED";
        } else if (remaining.compareTo(BigDecimal.ZERO) == 0) {
            status = "COMPLETED";
        } else if (end.isBefore(LocalDate.now())) {
            status = "OVERDUE";
        } else {
            status = VALID_STATUSES.contains(requestedStatus) && !"COMPLETED".equals(requestedStatus)
                    ? requestedStatus : "ACTIVE";
        }

        existing.setCustomerId(customerId);
        existing.setGoldId(goldId);
        existing.setNumberOfMonths(resolvedMonths);
        existing.setPrincipalAmount(amount);
        existing.setInterestAmount(interest);
        existing.setTotalPayableAmount(total);
        existing.setMonthlyPaymentAmount(monthly);
        existing.setStartDate(Date.valueOf(start));
        existing.setEndDate(Date.valueOf(end));
        existing.setRemainingBalance(remaining);
        existing.setPaymentStatus(status);
        planDAO.update(existing);
    }

    public void deletePlan(int id) throws SQLException {
        if (planDAO.findById(id) == null) {
            throw new IllegalArgumentException("Payment plan not found.");
        }
        if (planDAO.hasTransactions(id)) {
            throw new IllegalArgumentException("Cannot delete payment plan because recorded transactions exist for this plan.");
        }
        planDAO.delete(id);
    }
}
