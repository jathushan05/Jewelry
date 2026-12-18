package com.aurelia.jewellery.util;

import com.aurelia.jewellery.model.PawnAgreement;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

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
        // Determine if overdue rate applies: once past Due Date + Grace Period, the ENTIRE period
        // from Pawn Date to Eval Date is calculated at the Overdue Rate (no split / no separate late charge).
        LocalDate dueDate = pawn.getDueDate() != null ? pawn.getDueDate().toLocalDate() : null;
        int graceDays = Math.max(0, pawn.getGracePeriodDays());
        long overdueDays = 0;
        boolean hasOverdueRate = pawn.getLateFeeRate() != null && pawn.getLateFeeRate().compareTo(BigDecimal.ZERO) > 0;
        if (dueDate != null && principal.compareTo(BigDecimal.ZERO) > 0 && evalDate.isAfter(dueDate)) {
            overdueDays = ChronoUnit.DAYS.between(dueDate, evalDate);
        }
        boolean isOverdueRateActive = dueDate != null && overdueDays > graceDays && hasOverdueRate;
        long elapsedDays = ChronoUnit.DAYS.between(pawnDate, evalDate);

        BigDecimal monthlyRate = resolveMonthlyRate(pawn.getInterestRate(), pawn.getInterestRateType());
        BigDecimal annualRate = resolveAnnualRate(pawn.getInterestRate(), pawn.getInterestRateType());

        BigDecimal effectiveMonths;
        String convention = pawn.getDayCountConvention() != null ? pawn.getDayCountConvention() : "COMPLETE_MONTHS";
        int minMonths = Math.max(0, pawn.getMinInterestMonths());

        BigDecimal accruedInterest;
        String summary;

        if (isOverdueRateActive) {
            // Overdue Rule: ALL months + remaining days from Pawn Date to Eval Date use the Overdue Interest Rate
            long totalMonths = ChronoUnit.MONTHS.between(pawnDate, evalDate);
            LocalDate afterTotalMonths = pawnDate.plusMonths(totalMonths);
            long remDays = ChronoUnit.DAYS.between(afterTotalMonths, evalDate);

            BigDecimal overdueMonthlyRate = pawn.getLateFeeRate()
                    .divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP);
            BigDecimal monthsPart = principal.multiply(overdueMonthlyRate).multiply(BigDecimal.valueOf(totalMonths));
            BigDecimal customOvPct = lookupCustomSlabPct(pawn.getSlabRatesJson(), "ov", remDays, totalMonths == 0);
            BigDecimal quarterFactor = quarterSlabFactor(remDays, totalMonths == 0);
            BigDecimal remPart;
            String remLabel;
            if (customOvPct != null) {
                remPart = principal.multiply(customOvPct.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP));
                remLabel = String.format(" + %d days @ %s%%", remDays, customOvPct.stripTrailingZeros().toPlainString());
            } else {
                remPart = principal.multiply(overdueMonthlyRate).multiply(quarterFactor);
                remLabel = remDays > 0
                        ? String.format(" + %d days (%s)", remDays, quarterSlabLabel(remDays, totalMonths == 0))
                        : "";
            }
            accruedInterest = monthsPart.add(remPart).setScale(2, rm);
            effectiveMonths = BigDecimal.valueOf(totalMonths).add(quarterFactor);
            summary = String.format("Overdue: %d mo%s @ %s%% = %s",
                    totalMonths, remLabel, pawn.getLateFeeRate().stripTrailingZeros().toPlainString(), accruedInterest);
        } else if ("ACTUAL_365".equalsIgnoreCase(convention)) {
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
            // Non-Overdue Monthly Rule:
            //   1 month interest = principal * (monthlyRate% / 100)
            //   N complete months = (1 month interest) * N
            //   1st Month (0 complete months):
            //     0-7 days  -> firstMonth7dRate (default 1%, editable)
            //     8-14 days -> 2/4, 15-21 days -> 3/4, 22-30 days -> 1
            //   2nd Month onwards (N >= 1):
            //     N * monthlyRate + quarterSlab(remainingDays) * monthlyRate
            long completeMonths = ChronoUnit.MONTHS.between(pawnDate, evalDate);
            LocalDate afterCompleteMonths = pawnDate.plusMonths(completeMonths);
            long remainingDays = ChronoUnit.DAYS.between(afterCompleteMonths, evalDate);

            if (completeMonths == 0) {
                BigDecimal customFmPct = lookupCustomSlabPct(pawn.getSlabRatesJson(), "fm", remainingDays, true);
                if (customFmPct != null) {
                    BigDecimal dec = customFmPct.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP);
                    accruedInterest = principal.multiply(dec).setScale(2, rm);
                    effectiveMonths = quarterSlabFactor(remainingDays, true);
                    summary = String.format("1st month (%d days @ %s%%): %s",
                            remainingDays, customFmPct.stripTrailingZeros().toPlainString(), accruedInterest);
                } else if (remainingDays <= 7) {
                    BigDecimal fm7Pct = pawn.getFirstMonth7dRate() != null
                            ? pawn.getFirstMonth7dRate() : BigDecimal.ONE;
                    BigDecimal fm7Dec = fm7Pct.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP);
                    accruedInterest = principal.multiply(fm7Dec).setScale(2, rm);
                    effectiveMonths = new BigDecimal("0.25");
                    summary = String.format("1st month (%d days, 0-7d @ %s%%): %s",
                            remainingDays, fm7Pct.stripTrailingZeros().toPlainString(), accruedInterest);
                } else {
                    BigDecimal quarterFactor = quarterSlabFactor(remainingDays, true);
                    accruedInterest = principal.multiply(monthlyRate).multiply(quarterFactor).setScale(2, rm);
                    effectiveMonths = quarterFactor;
                    summary = String.format("%d days (%s × rate): %s", remainingDays, quarterSlabLabel(remainingDays, true), accruedInterest);
                }
            } else {
                BigDecimal monthInterest = principal.multiply(monthlyRate).multiply(BigDecimal.valueOf(completeMonths));
                BigDecimal customSmPct = lookupCustomSlabPct(pawn.getSlabRatesJson(), "sm", remainingDays, false);
                BigDecimal remInterest;
                BigDecimal quarterFactor = quarterSlabFactor(remainingDays, false);
                String remLabel;
                if (customSmPct != null) {
                    remInterest = principal.multiply(customSmPct.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP));
                    remLabel = String.format(" + %d days @ %s%%", remainingDays, customSmPct.stripTrailingZeros().toPlainString());
                } else {
                    remInterest = principal.multiply(monthlyRate).multiply(quarterFactor);
                    remLabel = remainingDays > 0
                            ? String.format(" + %d days (%s)", remainingDays, quarterSlabLabel(remainingDays, false))
                            : "";
                }
                accruedInterest = monthInterest.add(remInterest).setScale(2, rm);
                effectiveMonths = BigDecimal.valueOf(completeMonths).add(quarterFactor);
                summary = String.format("%d mo%s = %s", completeMonths, remLabel, accruedInterest);
            }
        }

        // If principal is 0 (already settled), no further interest accrues beyond what was paid
        if (principal.compareTo(BigDecimal.ZERO) <= 0) {
            accruedInterest = interestPaid;
        }

        BigDecimal outstandingInterest = accruedInterest.subtract(interestPaid).max(BigDecimal.ZERO).setScale(2, rm);
        BigDecimal lateChargesDue = BigDecimal.ZERO.setScale(2, rm);

        BigDecimal totalRedemptionDue = principal.add(outstandingInterest).setScale(2, rm);

        return new InterestBreakdown(
                principal, accruedInterest, interestPaid, outstandingInterest,
                lateChargesDue, totalRedemptionDue, elapsedDays, effectiveMonths, overdueDays, summary
        );
    }

    /**
     * 4-Quarter monthly slab multiplier:
     *   0-7 days  -> 1/4 (0.25) [if zeroAsFirstQuarter is true; otherwise 0 days -> 0]
     *   8-14 days -> 2/4 (0.50)
     *   15-21 days -> 3/4 (0.75)
     *   22+ days  -> 4/4 (1.00)
     */
    private static BigDecimal lookupCustomSlabPct(String slabRatesJson, String key, long days, boolean zeroAsFirstQuarter) {
        if (slabRatesJson == null || slabRatesJson.isBlank()) return null;
        if (days <= 0 && !zeroAsFirstQuarter) return null;
        int idx = (days <= 7) ? 0 : (days <= 14 ? 1 : (days <= 21 ? 2 : 3));
        try {
            JsonObject obj = JsonParser.parseString(slabRatesJson).getAsJsonObject();
            if (obj.has(key) && obj.get(key).isJsonArray()) {
                JsonArray arr = obj.getAsJsonArray(key);
                if (idx < arr.size() && !arr.get(idx).isJsonNull()) {
                    BigDecimal v = arr.get(idx).getAsBigDecimal();
                    if (v != null && v.compareTo(BigDecimal.ZERO) >= 0) {
                        return v;
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static BigDecimal quarterSlabFactor(long days, boolean zeroAsFirstQuarter) {
        if (days <= 0) {
            return zeroAsFirstQuarter ? new BigDecimal("0.25") : BigDecimal.ZERO;
        }
        if (days <= 7) {
            return new BigDecimal("0.25");
        }
        if (days <= 14) {
            return new BigDecimal("0.50");
        }
        if (days <= 21) {
            return new BigDecimal("0.75");
        }
        return BigDecimal.ONE;
    }

    public static String quarterSlabLabel(long days, boolean zeroAsFirstQuarter) {
        if (days <= 0 && !zeroAsFirstQuarter) return "0";
        if (days <= 7) return "1/4";
        if (days <= 14) return "2/4";
        if (days <= 21) return "3/4";
        return "4/4";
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
