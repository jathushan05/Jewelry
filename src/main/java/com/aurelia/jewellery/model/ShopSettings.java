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
    private String customKarats;
    private boolean requireNic = true;
    private boolean requirePhone = true;
    private boolean requireAddress = true;
    private Timestamp updatedAt;

    public boolean isRequireNic() { return requireNic; }
    public void setRequireNic(boolean requireNic) { this.requireNic = requireNic; }

    public boolean isRequirePhone() { return requirePhone; }
    public void setRequirePhone(boolean requirePhone) { this.requirePhone = requirePhone; }

    public boolean isRequireAddress() { return requireAddress; }
    public void setRequireAddress(boolean requireAddress) { this.requireAddress = requireAddress; }

    public String getCustomKarats() { return customKarats; }
    public void setCustomKarats(String customKarats) { this.customKarats = customKarats; }

    /** Returns parsed list of custom karat numbers (e.g. ["21", "20", "16"]) excluding 24, 22, 18. */
    public java.util.List<String> getCustomKaratList() {
        java.util.List<String> out = new java.util.ArrayList<>();
        if (customKarats == null || customKarats.isBlank()) return out;
        for (String part : customKarats.split("[,\\s]+")) {
            String clean = part.trim().toUpperCase().replace("K", "");
            if (clean.isEmpty()) continue;
            try {
                BigDecimal k = new BigDecimal(clean);
                if (k.compareTo(BigDecimal.ZERO) > 0 && k.compareTo(BigDecimal.valueOf(24)) < 0) {
                    String norm = k.stripTrailingZeros().toPlainString();
                    if (!"24".equals(norm) && !"22".equals(norm) && !"18".equals(norm) && !out.contains(norm)) {
                        out.add(norm);
                    }
                }
            } catch (NumberFormatException ignored) {
            }
        }
        return out;
    }

    /** Returns all configured karat labels (e.g. ["24K", "22K", "21K", "20K", "18K"]) sorted high-to-low. */
    public java.util.List<String> getAllKaratLabels() {
        java.util.List<BigDecimal> nums = new java.util.ArrayList<>();
        nums.add(BigDecimal.valueOf(24));
        nums.add(BigDecimal.valueOf(22));
        nums.add(BigDecimal.valueOf(18));
        for (String ck : getCustomKaratList()) {
            nums.add(new BigDecimal(ck));
        }
        nums.sort(java.util.Comparator.reverseOrder());
        java.util.List<String> labels = new java.util.ArrayList<>();
        for (BigDecimal n : nums) {
            labels.add(n.stripTrailingZeros().toPlainString() + "K");
        }
        return labels;
    }

    /** Map of karat label ("24K", "21K", etc.) -> Shop rate calculated via (karat / 24) * rate24k for custom karats. */
    public java.util.Map<String, BigDecimal> getShopRatesMap() {
        java.util.Map<String, BigDecimal> map = new java.util.LinkedHashMap<>();
        BigDecimal r24 = rate24k != null ? rate24k : new BigDecimal("29500.00");
        for (String label : getAllKaratLabels()) {
            if ("24K".equals(label)) map.put(label, r24);
            else if ("22K".equals(label) && rate22k != null) map.put(label, rate22k);
            else if ("18K".equals(label) && rate18k != null) map.put(label, rate18k);
            else {
                BigDecimal k = new BigDecimal(label.replace("K", ""));
                map.put(label, calcKaratRate(r24, k));
            }
        }
        return map;
    }

    /** Map of karat label ("24K", "21K", etc.) -> Pawn Broking rate calculated via (karat / 24) * pawnRate24k for custom karats. */
    public java.util.Map<String, BigDecimal> getPawnRatesMap() {
        java.util.Map<String, BigDecimal> map = new java.util.LinkedHashMap<>();
        BigDecimal p24 = pawnRate24k != null ? pawnRate24k : (rate24k != null ? rate24k : new BigDecimal("29500.00"));
        for (String label : getAllKaratLabels()) {
            if ("24K".equals(label)) map.put(label, p24);
            else if ("22K".equals(label) && pawnRate22k != null) map.put(label, pawnRate22k);
            else if ("18K".equals(label) && pawnRate18k != null) map.put(label, pawnRate18k);
            else {
                BigDecimal k = new BigDecimal(label.replace("K", ""));
                map.put(label, calcKaratRate(p24, k));
            }
        }
        return map;
    }

    public static BigDecimal calcKaratRate(BigDecimal base24k, BigDecimal karat) {
        if (base24k == null || karat == null) return BigDecimal.ZERO;
        return karat.divide(BigDecimal.valueOf(24), 8, java.math.RoundingMode.HALF_UP)
                .multiply(base24k)
                .setScale(2, java.math.RoundingMode.HALF_UP);
    }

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
