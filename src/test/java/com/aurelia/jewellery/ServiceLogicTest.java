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
        pawn.setLateFeeRate(BigDecimal.ZERO);
        pawn.setPawnDate(Date.valueOf("2026-01-01"));
        pawn.setDueDate(Date.valueOf("2026-07-01"));
        pawn.setInterestPaid(BigDecimal.ZERO);
        pawn.setLateChargesPaid(BigDecimal.ZERO);

        InterestCalculatorUtil.InterestBreakdown threeMonths =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 4, 1));
        assertEquals(new BigDecimal("6000.00"), threeMonths.accruedInterest());
        assertEquals(new BigDecimal("106000.00"), threeMonths.totalRedemptionDue());

        // Within 7 days -> 1%
        InterestCalculatorUtil.InterestBreakdown within7Days =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 7));
        assertEquals(new BigDecimal("1000.00"), within7Days.accruedInterest());

        // Over 7 days (< 1 month) -> 2%
        InterestCalculatorUtil.InterestBreakdown over7Days =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 1, 20));
        assertEquals(new BigDecimal("2000.00"), over7Days.accruedInterest());

        // 1 month & 15 days -> 2% + 1% = 3%
        InterestCalculatorUtil.InterestBreakdown oneMonth15Days =
                InterestCalculatorUtil.calculate(pawn, LocalDate.of(2026, 2, 16));
        assertEquals(new BigDecimal("3000.00"), oneMonth15Days.accruedInterest());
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
