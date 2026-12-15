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
        return fallback;
    }

    public void updateSettings(ShopSettings s) throws SQLException {
        String sql = "UPDATE shop_settings SET shop_name = ?, shop_tagline = ?, shop_address = ?, shop_phone = ?, "
                + "shop_email = ?, currency_symbol = ?, rate_24k = ?, rate_22k = ?, rate_18k = ? WHERE id = 1";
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
            ps.executeUpdate();
        }
    }
}
