package com.aurelia.jewellery;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.service.GoldService;
import com.aurelia.jewellery.service.PaymentPlanService;
import com.aurelia.jewellery.util.InterestCalculatorUtil;
import com.aurelia.jewellery.util.PasswordUtil;
import com.aurelia.jewellery.util.ValidationUtil;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

class ServiceLogicTest {

    @Test
    void passwordHashAndVerifyWorks() {
        String hash = PasswordUtil.hashPassword("admin123");
        assertTrue(hash.startsWith("$2a$"));
        assertTrue(PasswordUtil.verifyPassword("admin123", hash));
        assertFalse(PasswordUtil.verifyPassword("wrong", hash));
    }

    @Test
    void goldPriceCalculationDividesRateByEightAndMultipliesWeight() {
        BigDecimal total = GoldService.calculateTotalGoldPrice(
                new BigDecimal("10.500"),
                new BigDecimal("27100.00")
        );
        assertEquals(new BigDecimal("35568.75"), total);
    }

    @Test
    void paymentPlanInterestAndTotalPaymentCalculation() {
        BigDecimal amount = new BigDecimal("100000.00");
        BigDecimal interest = PaymentPlanService.calculateInterestAmount(amount, 6);
        BigDecimal total = PaymentPlanService.calculateTotalPaymentAmount(amount, interest);
        assertEquals(new BigDecimal("12000.00"), interest);
        assertEquals(new BigDecimal("112000.00"), total);
    }

    @Test
    void pawnInterestEngineMatchesThreeMonthSimpleExample() {
        PawnAgreement pawn = new PawnAgreement();
        pawn.setLoanAmount(new BigDecimal("100000.00"));
        pawn.setOutstandingPrincipal(new BigDecimal("100000.00"));
        pawn.setInterestRate(new BigDecimal("2.00"));
        pawn.setInterestRateType("MONTHLY");
        pawn.setInterestMethod("SIMPLE");
        pawn.setDayCountConvention("COMPLETE_MONTHS");
        pawn.setMinInterestMonths(1);
        pawn.setGracePeriodDays(7);
        pawn.setRoundingRule("HALF_UP");
        pawn.setLateFeeRate(new BigDecimal("4.00"));
        pawn.setPawnDate(Date.valueOf("2026-01-01"));
        pawn.setDueDate(Date.valueOf("2026-07-01"));
        pawn.setInterestPaid(BigDecimal.ZERO);
        pawn.setLateChargesPaid(BigDecimal.ZERO);

        // 3 exact months -> 3 * 2% = 6%
        InterestCalculatorUtil.InterestBreakdown threeMonths =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 4, 1));
        assertEquals(new BigDecimal("6000.00"), threeMonths.accruedInterest());
        assertEquals(new BigDecimal("106000.00"), threeMonths.totalRedemptionDue());

        // 1st month rule ON (default): 0-7 days -> 1% (1000.00), 8-14 -> 2/4 (1000.00), 15-21 -> 3/4 (1500.00), 22-30 -> 1 (2000.00)
        pawn.setUseFirstMonthRule(true);
        pawn.setFirstMonth7dRate(new BigDecimal("1.00"));
        assertEquals(new BigDecimal("1000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 7)).accruedInterest());
        assertEquals(new BigDecimal("1000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 13)).accruedInterest());
        assertEquals(new BigDecimal("1500.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 20)).accruedInterest());
        assertEquals(new BigDecimal("2000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 26)).accruedInterest());

        // 1st month rule is always enforced even on older pawns with useFirstMonthRule=false
        pawn.setUseFirstMonthRule(false);
        assertEquals(new BigDecimal("1000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 2)).accruedInterest());
        assertEquals(new BigDecimal("1000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 7)).accruedInterest());
        assertEquals(new BigDecimal("1000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 13)).accruedInterest());
        assertEquals(new BigDecimal("1500.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 20)).accruedInterest());
        assertEquals(new BigDecimal("2000.00"),
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 26)).accruedInterest());

        // 2nd month onwards: 1 month & 15 days -> 2% + (2% * 3/4) = 3.5% -> 3500
        pawn.setUseFirstMonthRule(true);
        InterestCalculatorUtil.InterestBreakdown oneMonth15Days =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 2, 16));
        assertEquals(new BigDecimal("3500.00"), oneMonth15Days.accruedInterest());

        // Overdue within 7-day grace period -> standard non-overdue rate applies (6 mo + 5d @ 2% = 12.5% = 12500)
        InterestCalculatorUtil.InterestBreakdown withinGrace =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 7, 6));
        assertEquals(new BigDecimal("12500.00"), withinGrace.accruedInterest());
        assertEquals(new BigDecimal("0.00"), withinGrace.lateChargesDue());

        // Overdue past grace period: ALL months from Pawn Date calculated at Overdue Rate (4%)!
        // Example: 6-month pawn repaid at 7 exact months (2026-01-01 -> 2026-08-01):
        //   ((100000 * 4) / 100) * 7 = 28000.00, lateChargesDue = 0.00, total = 128000.00
        InterestCalculatorUtil.InterestBreakdown overdue7Months =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 8, 1));
        assertEquals(new BigDecimal("28000.00"), overdue7Months.accruedInterest());
        assertEquals(new BigDecimal("0.00"), overdue7Months.lateChargesDue());
        assertEquals(new BigDecimal("128000.00"), overdue7Months.totalRedemptionDue());

        // Overdue 6 months + 17 days (2026-01-01 -> 2026-07-18, past 7-day grace):
        //   6 mo + 17d (3/4 slab) @ 4% = (6 + 0.75) * 4% * 100000 = 27000.00
        InterestCalculatorUtil.InterestBreakdown overdueSlab =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 7, 18));
        assertEquals(new BigDecimal("27000.00"), overdueSlab.accruedInterest());
        assertEquals(new BigDecimal("0.00"), overdueSlab.lateChargesDue());
        assertEquals(new BigDecimal("127000.00"), overdueSlab.totalRedemptionDue());
    }

    @Test
    void validationRejectsInvalidNumbersAndBlankStrings() {
        assertThrows(IllegalArgumentException.class,
                () -> ValidationUtil.requireNonBlank("   ", "Customer Name"));
        assertThrows(IllegalArgumentException.class,
                () -> ValidationUtil.parsePositiveDecimal("-5", "Amount"));
        assertEquals(BigDecimal.ZERO, ValidationUtil.parseNonNegativeDecimal("", "Other Charges"));
    }
}
