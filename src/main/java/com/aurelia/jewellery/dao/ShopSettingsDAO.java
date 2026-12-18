package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class ShopSettingsDAO {

    public ShopSettings getSettings() throws SQLException {
        String sql = "SELECT * FROM shop_settings WHERE id = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                ShopSettings s = new ShopSettings();
                s.setId(rs.getInt("id"));
                s.setShopName(rs.getString("shop_name"));
                s.setShopTagline(rs.getString("shop_tagline"));
                s.setShopAddress(rs.getString("shop_address"));
                s.setShopPhone(rs.getString("shop_phone"));
                s.setShopEmail(rs.getString("shop_email"));
                s.setCurrencySymbol(rs.getString("currency_symbol"));
                s.setRate24k(rs.getBigDecimal("rate_24k"));
                s.setRate22k(rs.getBigDecimal("rate_22k"));
                s.setRate18k(rs.getBigDecimal("rate_18k"));
                BigDecimal p24 = rs.getBigDecimal("pawn_rate_24k");
                BigDecimal p22 = rs.getBigDecimal("pawn_rate_22k");
                BigDecimal p18 = rs.getBigDecimal("pawn_rate_18k");
                s.setPawnRate24k(p24 != null ? p24 : s.getRate24k());
                s.setPawnRate22k(p22 != null ? p22 : s.getRate22k());
                s.setPawnRate18k(p18 != null ? p18 : s.getRate18k());
                try {
                    s.setCustomKarats(rs.getString("custom_karats"));
                } catch (SQLException ignored) {
                }
                try {
                    s.setRequireNic(rs.getBoolean("require_nic"));
                    s.setRequirePhone(rs.getBoolean("require_phone"));
                    s.setRequireAddress(rs.getBoolean("require_address"));
                } catch (SQLException ignored) {
                    s.setRequireNic(true);
                    s.setRequirePhone(true);
                    s.setRequireAddress(true);
                }
                s.setUpdatedAt(rs.getTimestamp("updated_at"));
                return s;
            }
        }
        ShopSettings fallback = new ShopSettings();
        fallback.setId(1);
        fallback.setShopName("Aurelia Royal Jewellers");
        fallback.setShopTagline("Crafting Timeless Elegance");
        fallback.setCurrencySymbol("LKR ");
        fallback.setRate24k(new BigDecimal("29500.00"));
        fallback.setRate22k(new BigDecimal("27100.00"));
        fallback.setRate18k(new BigDecimal("22200.00"));
        fallback.setPawnRate24k(fallback.getRate24k());
        fallback.setPawnRate22k(fallback.getRate22k());
        fallback.setPawnRate18k(fallback.getRate18k());
        return fallback;
    }

    public void updateSettings(ShopSettings s) throws SQLException {
        String sql = "UPDATE shop_settings SET shop_name = ?, shop_tagline = ?, shop_address = ?, shop_phone = ?, "
                + "shop_email = ?, currency_symbol = ?, rate_24k = ?, rate_22k = ?, rate_18k = ?, pawn_rate_24k = ?, pawn_rate_22k = ?, pawn_rate_18k = ?, custom_karats = ?, "
                + "require_nic = ?, require_phone = ?, require_address = ? WHERE id = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, s.getShopName());
            ps.setString(2, s.getShopTagline());
            ps.setString(3, s.getShopAddress());
            ps.setString(4, s.getShopPhone());
            ps.setString(5, s.getShopEmail());
            ps.setString(6, s.getCurrencySymbol());
            ps.setBigDecimal(7, s.getRate24k());
            ps.setBigDecimal(8, s.getRate22k());
            ps.setBigDecimal(9, s.getRate18k());
            ps.setBigDecimal(10, s.getPawnRate24k());
            ps.setBigDecimal(11, s.getPawnRate22k());
            ps.setBigDecimal(12, s.getPawnRate18k());
            ps.setString(13, s.getCustomKarats());
            ps.setBoolean(14, s.isRequireNic());
            ps.setBoolean(15, s.isRequirePhone());
            ps.setBoolean(16, s.isRequireAddress());
            ps.executeUpdate();
        }
    }
}
