package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.ShopSettingsDAO;
import com.aurelia.jewellery.model.ShopSettings;
import com.aurelia.jewellery.util.ValidationUtil;

import java.math.BigDecimal;
import java.sql.SQLException;

public class SettingsService {

    private final ShopSettingsDAO settingsDAO = new ShopSettingsDAO();

    public ShopSettings getSettings() throws SQLException {
        return settingsDAO.getSettings();
    }

    public void updateSettings(String shopName, String tagline, String address, String phone,
                               String email, String currencySymbol,
                               BigDecimal rate24k, BigDecimal rate22k, BigDecimal rate18k,
                               BigDecimal pawnRate24k, BigDecimal pawnRate22k, BigDecimal pawnRate18k,
                               String customKarats,
                               boolean requireNic, boolean requirePhone, boolean requireAddress) throws SQLException {
        ShopSettings s = new ShopSettings();
        s.setShopName(ValidationUtil.requireNonBlank(shopName, "Shop Name"));
        s.setShopTagline(ValidationUtil.trimOrEmpty(tagline));
        s.setShopAddress(ValidationUtil.trimOrEmpty(address));
        s.setShopPhone(ValidationUtil.trimOrEmpty(phone));
        s.setShopEmail(ValidationUtil.trimOrEmpty(email));
        s.setCurrencySymbol(ValidationUtil.requireNonBlank(currencySymbol, "Currency Symbol") + " ");
        if (currencySymbol != null && currencySymbol.endsWith(" ")) {
            s.setCurrencySymbol(currencySymbol);
        }
        s.setRate24k(rate24k);
        s.setRate22k(rate22k);
        s.setRate18k(rate18k);
        s.setPawnRate24k(pawnRate24k);
        s.setPawnRate22k(pawnRate22k);
        s.setPawnRate18k(pawnRate18k);
        s.setCustomKarats(ValidationUtil.trimOrEmpty(customKarats));
        // Normalize custom karats via getCustomKaratList() so invalid/duplicate values are stripped cleanly
        s.setCustomKarats(String.join(",", s.getCustomKaratList()));
        s.setRequireNic(requireNic);
        s.setRequirePhone(requirePhone);
        s.setRequireAddress(requireAddress);
        settingsDAO.updateSettings(s);
    }
}
