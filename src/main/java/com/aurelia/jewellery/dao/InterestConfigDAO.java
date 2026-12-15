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
        InterestConfig fallback = new InterestConfig();
        fallback.setId(1);
        fallback.setDefaultInterestRate(new BigDecimal("2.00"));
        fallback.setInterestRateType("MONTHLY");
        fallback.setCalculationMethod("SIMPLE");
        fallback.setMinInterestMonths(1);
        fallback.setGracePeriodDays(7);
        fallback.setDayCountConvention("COMPLETE_MONTHS");
        fallback.setRoundingRule("HALF_UP");
        fallback.setLateFeeRate(new BigDecimal("0.50"));
        return fallback;
    }

    public void updateConfig(InterestConfig c) throws SQLException {
        String sql = "UPDATE interest_config SET default_interest_rate = ?, interest_rate_type = ?, calculation_method = ?, "
                + "min_interest_months = ?, grace_period_days = ?, day_count_convention = ?, rounding_rule = ?, late_fee_rate = ? "
                + "WHERE id = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBigDecimal(1, c.getDefaultInterestRate());
            ps.setString(2, c.getInterestRateType());
            ps.setString(3, c.getCalculationMethod());
            ps.setInt(4, c.getMinInterestMonths());
            ps.setInt(5, c.getGracePeriodDays());
            ps.setString(6, c.getDayCountConvention());
            ps.setString(7, c.getRoundingRule());
            ps.setBigDecimal(8, c.getLateFeeRate());
            ps.executeUpdate();
        }
    }
}
