package com.aurelia.jewellery.util;

import com.aurelia.jewellery.model.PawnAgreement;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

/**
 * Configurable pawnbroking interest calculation engine.
 * Always uses the agreement's own snapshotted rate, method, and day-count rules.
 */
public final class InterestCalculatorUtil {

    private InterestCalculatorUtil() {
    }

    public record InterestBreakdown(
            BigDecimal principal,
            BigDecimal accruedInterest,
            BigDecimal interestAlreadyPaid,
            BigDecimal outstandingInterest,
            BigDecimal lateChargesDue,
            BigDecimal totalRedemptionDue,
            long elapsedDays,
            BigDecimal effectiveMonths,
            long overdueDays,
            String formulaSummary
    ) {
    }

    public static InterestBreakdown calculate(PawnAgreement pawn, LocalDate asOfDate) {
        LocalDate evalDate = asOfDate != null ? asOfDate : LocalDate.now();
        LocalDate pawnDate = pawn.getPawnDate() != null ? pawn.getPawnDate().toLocalDate() : evalDate;
        if (evalDate.isBefore(pawnDate)) {
            evalDate = pawnDate;
        }

        BigDecimal principal = pawn.getOutstandingPrincipal() != null
                ? pawn.getOutstandingPrincipal() : BigDecimal.ZERO;
        BigDecimal interestPaid = pawn.getInterestPaid() != null
                ? pawn.getInterestPaid() : BigDecimal.ZERO;
        BigDecimal latePaid = pawn.getLateChargesPaid() != null
                ? pawn.getLateChargesPaid() : BigDecimal.ZERO;

        RoundingMode rm = parseRounding(pawn.getRoundingRule());
        long elapsedDays = ChronoUnit.DAYS.between(pawnDate, evalDate);

        BigDecimal monthlyRate = resolveMonthlyRate(pawn.getInterestRate(), pawn.getInterestRateType());
        BigDecimal annualRate = resolveAnnualRate(pawn.getInterestRate(), pawn.getInterestRateType());

        BigDecimal effectiveMonths;
        String convention = pawn.getDayCountConvention() != null ? pawn.getDayCountConvention() : "COMPLETE_MONTHS";
        int minMonths = Math.max(0, pawn.getMinInterestMonths());

        BigDecimal accruedInterest;
        String summary;

        if ("ACTUAL_365".equalsIgnoreCase(convention)) {
            BigDecimal minDays = BigDecimal.valueOf(minMonths * 30L);
            BigDecimal effDays = BigDecimal.valueOf(elapsedDays).max(minDays);
            effectiveMonths = effDays.divide(BigDecimal.valueOf(30), 2, RoundingMode.HALF_UP);
            if ("COMPOUND".equalsIgnoreCase(pawn.getInterestMethod())) {
                double dailyRate = annualRate.doubleValue() / 365.0;
                double factor = Math.pow(1.0 + dailyRate, effDays.doubleValue()) - 1.0;
                accruedInterest = principal.multiply(BigDecimal.valueOf(factor)).setScale(2, rm);
                summary = String.format("Compound Actual/365: %s × ((1 + %.4f)^%s - 1)", principal, dailyRate, effDays);
            } else {
                accruedInterest = principal.multiply(annualRate)
                        .multiply(effDays)
                        .divide(BigDecimal.valueOf(365), 2, rm);
                summary = String.format("Simple Actual/365: %s × %.2f%% p.a. × %s/365 days",
                        principal, annualRate.multiply(BigDecimal.valueOf(100)), effDays);
            }
        } else if ("ACTUAL_30".equalsIgnoreCase(convention)) {
            BigDecimal rawMonths = BigDecimal.valueOf(elapsedDays).divide(BigDecimal.valueOf(30), 4, RoundingMode.HALF_UP);
            effectiveMonths = rawMonths.max(BigDecimal.valueOf(minMonths));
            accruedInterest = computeMonthlyInterest(principal, monthlyRate, effectiveMonths, pawn.getInterestMethod(), rm);
            summary = buildMonthlySummary(principal, monthlyRate, effectiveMonths, pawn.getInterestMethod(), "Actual/30");
        } else {
            // Tiered Sri Lankan Pawnbroking Rule:
            // - Within 7 days (0 complete months, <= 7 days): 1%
            // - 0 complete months, > 7 days: 2%
            // - >= 1 complete months: 2% per complete month + (1% if remainingDays <= 15, else 2% if remainingDays > 15)
            long completeMonths = ChronoUnit.MONTHS.between(pawnDate, evalDate);
            LocalDate afterCompleteMonths = pawnDate.plusMonths(completeMonths);
            long remainingDays = ChronoUnit.DAYS.between(afterCompleteMonths, evalDate);

            BigDecimal twoPercent = new BigDecimal("0.02");
            BigDecimal onePercent = new BigDecimal("0.01");

            if (completeMonths == 0) {
                if (remainingDays <= 7) {
                    accruedInterest = principal.multiply(onePercent).setScale(2, rm);
                    effectiveMonths = new BigDecimal("0.5");
                    summary = String.format("Within 7 days (%d days): %s × 1%% = %s", remainingDays, principal, accruedInterest);
                } else {
                    accruedInterest = principal.multiply(twoPercent).setScale(2, rm);
                    effectiveMonths = BigDecimal.ONE;
                    summary = String.format("Over 7 days (%d days): %s × 2%% = %s", remainingDays, principal, accruedInterest);
                }
            } else {
                BigDecimal monthInterest = principal.multiply(twoPercent).multiply(BigDecimal.valueOf(completeMonths));
                BigDecimal remInterest = BigDecimal.ZERO;
                String remLabel = "";
                if (remainingDays > 0 && remainingDays <= 15) {
                    remInterest = principal.multiply(onePercent);
                    remLabel = String.format(" + %d days @ 1%%", remainingDays);
                } else if (remainingDays > 15) {
                    remInterest = principal.multiply(twoPercent);
                    remLabel = String.format(" + %d days @ 2%%", remainingDays);
                }
                accruedInterest = monthInterest.add(remInterest).setScale(2, rm);
                effectiveMonths = BigDecimal.valueOf(completeMonths);
                summary = String.format("%d mo @ 2%%%s = %s", completeMonths, remLabel, accruedInterest);
            }
        }

        // If principal is 0 (already settled), no further interest accrues beyond what was paid
        if (principal.compareTo(BigDecimal.ZERO) <= 0) {
            accruedInterest = interestPaid;
        }

        BigDecimal outstandingInterest = accruedInterest.subtract(interestPaid).max(BigDecimal.ZERO).setScale(2, rm);

        // Overdue & Late Charges (respecting Grace Period)
        long overdueDays = 0;
        BigDecimal lateChargesDue = BigDecimal.ZERO;
        if (pawn.getDueDate() != null && principal.compareTo(BigDecimal.ZERO) > 0) {
            LocalDate dueDate = pawn.getDueDate().toLocalDate();
            if (evalDate.isAfter(dueDate)) {
                overdueDays = ChronoUnit.DAYS.between(dueDate, evalDate);
                if (overdueDays > pawn.getGracePeriodDays() && pawn.getLateFeeRate() != null
                        && pawn.getLateFeeRate().compareTo(BigDecimal.ZERO) > 0) {
                    long chargeableDays = overdueDays - pawn.getGracePeriodDays();
                    BigDecimal overdueMonths = BigDecimal.valueOf(chargeableDays)
                            .divide(BigDecimal.valueOf(30), 4, RoundingMode.CEILING);
                    BigDecimal lateTotal = principal
                            .multiply(pawn.getLateFeeRate().divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP))
                            .multiply(overdueMonths)
                            .setScale(2, rm);
                    lateChargesDue = lateTotal.subtract(latePaid).max(BigDecimal.ZERO);
                }
            }
        }

        BigDecimal totalRedemptionDue = principal.add(outstandingInterest).add(lateChargesDue).setScale(2, rm);

        return new InterestBreakdown(
                principal, accruedInterest, interestPaid, outstandingInterest,
                lateChargesDue, totalRedemptionDue, elapsedDays, effectiveMonths, overdueDays, summary
        );
    }

    private static BigDecimal computeMonthlyInterest(BigDecimal principal, BigDecimal monthlyRate,
                                                     BigDecimal months, String method, RoundingMode rm) {
        if ("COMPOUND".equalsIgnoreCase(method)) {
            double factor = Math.pow(1.0 + monthlyRate.doubleValue(), months.doubleValue()) - 1.0;
            return principal.multiply(BigDecimal.valueOf(factor)).setScale(2, rm);
        }
        return principal.multiply(monthlyRate).multiply(months).setScale(2, rm);
    }

    private static String buildMonthlySummary(BigDecimal principal, BigDecimal monthlyRate,
                                              BigDecimal months, String method, String convLabel) {
        String mLabel = "COMPOUND".equalsIgnoreCase(method) ? "Compound" : "Simple";
        return String.format("%s (%s): %s × %.2f%%/mo × %s mo",
                mLabel, convLabel, principal, monthlyRate.multiply(BigDecimal.valueOf(100)), months.stripTrailingZeros().toPlainString());
    }

    private static BigDecimal resolveMonthlyRate(BigDecimal rate, String rateType) {
        if (rate == null) {
            return BigDecimal.ZERO;
        }
        BigDecimal dec = rate.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP);
        return "ANNUAL".equalsIgnoreCase(rateType)
                ? dec.divide(BigDecimal.valueOf(12), 6, RoundingMode.HALF_UP)
                : dec;
    }

    private static BigDecimal resolveAnnualRate(BigDecimal rate, String rateType) {
        if (rate == null) {
            return BigDecimal.ZERO;
        }
        BigDecimal dec = rate.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP);
        return "ANNUAL".equalsIgnoreCase(rateType)
                ? dec
                : dec.multiply(BigDecimal.valueOf(12));
    }

    private static RoundingMode parseRounding(String rule) {
        if ("CEILING".equalsIgnoreCase(rule)) {
            return RoundingMode.CEILING;
        }
        if ("FLOOR".equalsIgnoreCase(rule)) {
            return RoundingMode.FLOOR;
        }
        return RoundingMode.HALF_UP;
    }
}
