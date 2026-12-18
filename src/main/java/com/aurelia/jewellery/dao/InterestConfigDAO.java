package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.InterestConfig;
import com.aurelia.jewellery.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class InterestConfigDAO {

    public InterestConfig getConfig() throws SQLException {
        String sql = "SELECT * FROM interest_config WHERE id = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                InterestConfig c = new InterestConfig();
                c.setId(rs.getInt("id"));
                c.setDefaultInterestRate(rs.getBigDecimal("default_interest_rate"));
                try {
                    BigDecimal fm7 = rs.getBigDecimal("first_month_7d_rate");
                    c.setFirstMonth7dRate(fm7 != null ? fm7 : new BigDecimal("1.00"));
                    c.setUseFirstMonthRule(rs.getBoolean("use_first_month_rule"));
                    c.setAmountRangesJson(rs.getString("amount_ranges"));
                    c.setSlabRatesJson(rs.getString("slab_rates"));
                } catch (SQLException ignored) {
                    c.setFirstMonth7dRate(new BigDecimal("1.00"));
                    c.setUseFirstMonthRule(true);
                }
                c.setInterestRateType(rs.getString("interest_rate_type"));
                c.setCalculationMethod(rs.getString("calculation_method"));
                c.setMinInterestMonths(rs.getInt("min_interest_months"));
                c.setGracePeriodDays(rs.getInt("grace_period_days"));
                c.setDayCountConvention(rs.getString("day_count_convention"));
                c.setRoundingRule(rs.getString("rounding_rule"));
                c.setLateFeeRate(rs.getBigDecimal("late_fee_rate"));
                c.setUpdatedAt(rs.getTimestamp("updated_at"));
                return c;
            }
        }
        return new InterestConfig();
    }

    public void updateConfig(InterestConfig c) throws SQLException {
        String sql = "INSERT INTO interest_config (id, default_interest_rate, first_month_7d_rate, use_first_month_rule, "
                + "interest_rate_type, calculation_method, min_interest_months, grace_period_days, day_count_convention, "
                + "rounding_rule, late_fee_rate, amount_ranges, slab_rates) "
                + "VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE default_interest_rate = VALUES(default_interest_rate), "
                + "first_month_7d_rate = VALUES(first_month_7d_rate), use_first_month_rule = VALUES(use_first_month_rule), "
                + "interest_rate_type = VALUES(interest_rate_type), calculation_method = VALUES(calculation_method), "
                + "min_interest_months = VALUES(min_interest_months), grace_period_days = VALUES(grace_period_days), "
                + "day_count_convention = VALUES(day_count_convention), rounding_rule = VALUES(rounding_rule), "
                + "late_fee_rate = VALUES(late_fee_rate), amount_ranges = VALUES(amount_ranges), slab_rates = VALUES(slab_rates)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBigDecimal(1, c.getDefaultInterestRate());
            ps.setBigDecimal(2, c.getFirstMonth7dRate() != null ? c.getFirstMonth7dRate() : new BigDecimal("1.00"));
            ps.setBoolean(3, c.isUseFirstMonthRule());
            ps.setString(4, c.getInterestRateType());
            ps.setString(5, c.getCalculationMethod());
            ps.setInt(6, c.getMinInterestMonths());
            ps.setInt(7, c.getGracePeriodDays());
            ps.setString(8, c.getDayCountConvention());
            ps.setString(9, c.getRoundingRule());
            ps.setBigDecimal(10, c.getLateFeeRate());
            ps.setString(11, c.getAmountRangesJson());
            ps.setString(12, c.getSlabRatesJson());
            ps.executeUpdate();
        }
    }
}
