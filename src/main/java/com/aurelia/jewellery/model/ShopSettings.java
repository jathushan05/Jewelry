package com.aurelia.jewellery.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class ShopSettings {
    private int id;
    private String shopName;
    private String shopTagline;
    private String shopAddress;
    private String shopPhone;
    private String shopEmail;
    private String currencySymbol;
    private BigDecimal rate24k;
    private BigDecimal rate22k;
    private BigDecimal rate18k;
    private BigDecimal pawnRate24k;
    private BigDecimal pawnRate22k;
    private BigDecimal pawnRate18k;
    private Timestamp updatedAt;

    public BigDecimal getPawnRate24k() { return pawnRate24k; }
    public void setPawnRate24k(BigDecimal v) { this.pawnRate24k = v; }

    public BigDecimal getPawnRate22k() { return pawnRate22k; }
    public void setPawnRate22k(BigDecimal v) { this.pawnRate22k = v; }

    public BigDecimal getPawnRate18k() { return pawnRate18k; }
    public void setPawnRate18k(BigDecimal v) { this.pawnRate18k = v; }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }

    public String getShopTagline() { return shopTagline; }
    public void setShopTagline(String shopTagline) { this.shopTagline = shopTagline; }

    public String getShopAddress() { return shopAddress; }
    public void setShopAddress(String shopAddress) { this.shopAddress = shopAddress; }

    public String getShopPhone() { return shopPhone; }
    public void setShopPhone(String shopPhone) { this.shopPhone = shopPhone; }

    public String getShopEmail() { return shopEmail; }
    public void setShopEmail(String shopEmail) { this.shopEmail = shopEmail; }

    public String getCurrencySymbol() { return currencySymbol; }
    public void setCurrencySymbol(String currencySymbol) { this.currencySymbol = currencySymbol; }

    public BigDecimal getRate24k() { return rate24k; }
    public void setRate24k(BigDecimal rate24k) { this.rate24k = rate24k; }

    public BigDecimal getRate22k() { return rate22k; }
    public void setRate22k(BigDecimal rate22k) { this.rate22k = rate22k; }

    public BigDecimal getRate18k() { return rate18k; }
    public void setRate18k(BigDecimal rate18k) { this.rate18k = rate18k; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}
