package com.aurelia.jewellery.model;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

import java.lang.reflect.Type;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class InterestConfig {

    public static class AmountRange {
        private BigDecimal min;
        private BigDecimal max;
        private BigDecimal rate;
        private List<BigDecimal> fm;
        private List<BigDecimal> sm;

        public AmountRange() {}
        public AmountRange(BigDecimal min, BigDecimal max, BigDecimal rate) {
            this.min = min;
            this.max = max;
            this.rate = rate;
        }
        public AmountRange(BigDecimal min, BigDecimal max, BigDecimal rate,
                           List<BigDecimal> fm, List<BigDecimal> sm) {
            this.min = min;
            this.max = max;
            this.rate = rate;
            this.fm = fm;
            this.sm = sm;
        }
        public BigDecimal getMin() { return min; }
        public void setMin(BigDecimal min) { this.min = min; }
        public BigDecimal getMax() { return max; }
        public void setMax(BigDecimal max) { this.max = max; }
        public BigDecimal getRate() { return rate; }
        public void setRate(BigDecimal rate) { this.rate = rate; }
        public List<BigDecimal> getFm() { return fm; }
        public void setFm(List<BigDecimal> fm) { this.fm = fm; }
        public List<BigDecimal> getSm() { return sm; }
        public void setSm(List<BigDecimal> sm) { this.sm = sm; }
    }

    private static final Gson GSON = new Gson();
    private static final Type RANGE_LIST_TYPE = new TypeToken<List<AmountRange>>() {}.getType();

    private int id = 1;
    private BigDecimal defaultInterestRate = new BigDecimal("2.00");
    private BigDecimal firstMonth7dRate = new BigDecimal("1.00");
    private boolean useFirstMonthRule = true;
    private String interestRateType = "MONTHLY";
    private String calculationMethod = "SIMPLE";
    private int minInterestMonths = 1;
    private int gracePeriodDays = 0;
    private String dayCountConvention = "COMPLETE_MONTHS";
    private String roundingRule = "HALF_UP";
    private BigDecimal lateFeeRate = new BigDecimal("2.50");
    private String amountRangesJson = "";
    private String slabRatesJson = "";
    private Timestamp updatedAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public BigDecimal getDefaultInterestRate() { return defaultInterestRate; }
    public void setDefaultInterestRate(BigDecimal defaultInterestRate) { this.defaultInterestRate = defaultInterestRate; }

    public BigDecimal getFirstMonth7dRate() { return firstMonth7dRate; }
    public void setFirstMonth7dRate(BigDecimal firstMonth7dRate) { this.firstMonth7dRate = firstMonth7dRate; }

    public boolean isUseFirstMonthRule() { return useFirstMonthRule; }
    public void setUseFirstMonthRule(boolean useFirstMonthRule) { this.useFirstMonthRule = useFirstMonthRule; }

    public String getInterestRateType() { return interestRateType; }
    public void setInterestRateType(String interestRateType) { this.interestRateType = interestRateType; }

    public String getCalculationMethod() { return calculationMethod; }
    public void setCalculationMethod(String calculationMethod) { this.calculationMethod = calculationMethod; }

    public int getMinInterestMonths() { return minInterestMonths; }
    public void setMinInterestMonths(int minInterestMonths) { this.minInterestMonths = minInterestMonths; }

    public int getGracePeriodDays() { return gracePeriodDays; }
    public void setGracePeriodDays(int gracePeriodDays) { this.gracePeriodDays = gracePeriodDays; }

    public String getDayCountConvention() { return dayCountConvention; }
    public void setDayCountConvention(String dayCountConvention) { this.dayCountConvention = dayCountConvention; }

    public String getRoundingRule() { return roundingRule; }
    public void setRoundingRule(String roundingRule) { this.roundingRule = roundingRule; }

    public BigDecimal getLateFeeRate() { return lateFeeRate; }
    public void setLateFeeRate(BigDecimal lateFeeRate) { this.lateFeeRate = lateFeeRate; }

    public String getAmountRangesJson() { return amountRangesJson; }
    public void setAmountRangesJson(String amountRangesJson) { this.amountRangesJson = amountRangesJson; }

    public String getSlabRatesJson() { return slabRatesJson; }
    public void setSlabRatesJson(String slabRatesJson) { this.slabRatesJson = slabRatesJson; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public List<AmountRange> getAmountRangeList() {
        List<AmountRange> out = new ArrayList<>();
        if (amountRangesJson == null || amountRangesJson.isBlank()) return out;
        try {
            List<AmountRange> parsed = GSON.fromJson(amountRangesJson, RANGE_LIST_TYPE);
            if (parsed != null) {
                for (AmountRange r : parsed) {
                    if (r == null || r.getRate() == null || r.getRate().compareTo(BigDecimal.ZERO) <= 0) continue;
                    BigDecimal min = r.getMin() != null ? r.getMin().max(BigDecimal.ZERO) : BigDecimal.ZERO;
                    BigDecimal max = r.getMax();
                    if (max != null && max.compareTo(min) < 0) continue;
                    out.add(new AmountRange(
                            min.setScale(2, RoundingMode.HALF_UP),
                            max != null ? max.setScale(2, RoundingMode.HALF_UP) : null,
                            r.getRate().setScale(2, RoundingMode.HALF_UP),
                            cleanSlabList(r.getFm()),
                            cleanSlabList(r.getSm())
                    ));
                }
            }
        } catch (Exception ignored) {
        }
        out.sort(Comparator.comparing(AmountRange::getMin));
        return out;
    }

    private static List<BigDecimal> cleanSlabList(List<BigDecimal> raw) {
        if (raw == null || raw.size() != 4) return null;
        List<BigDecimal> out = new ArrayList<>(4);
        for (BigDecimal v : raw) {
            if (v == null || v.compareTo(BigDecimal.ZERO) < 0) return null;
            out.add(v.stripTrailingZeros());
        }
        return out;
    }

    public AmountRange findMatchingRange(BigDecimal loanAmount) {
        if (loanAmount != null) {
            for (AmountRange r : getAmountRangeList()) {
                boolean geMin = loanAmount.compareTo(r.getMin()) >= 0;
                boolean leMax = r.getMax() == null || loanAmount.compareTo(r.getMax()) <= 0;
                if (geMin && leMax) {
                    return r;
                }
            }
        }
        return null;
    }

    public BigDecimal resolveRateForAmount(BigDecimal loanAmount) {
        AmountRange r = findMatchingRange(loanAmount);
        if (r != null) {
            return r.getRate();
        }
        return defaultInterestRate != null ? defaultInterestRate : new BigDecimal("2.00");
    }

    /**
     * Resolves slab overrides for a given loan amount:
     * - If the loan matches an Amount Range, uses that range's custom fm/sm slabs (if edited)
     *   plus the global overdue (ov) slabs; if not edited, uses the exact Non-Overdue formula.
     * - Otherwise returns the global slabRatesJson.
     */
    public String resolveSlabRatesForAmount(BigDecimal loanAmount) {
        AmountRange matched = findMatchingRange(loanAmount);
        if (matched == null) {
            return slabRatesJson != null ? slabRatesJson : "";
        }
        com.google.gson.JsonObject out = new com.google.gson.JsonObject();
        if (matched.getFm() != null && matched.getFm().size() == 4) {
            com.google.gson.JsonArray arr = new com.google.gson.JsonArray();
            matched.getFm().forEach(arr::add);
            out.add("fm", arr);
        }
        if (matched.getSm() != null && matched.getSm().size() == 4) {
            com.google.gson.JsonArray arr = new com.google.gson.JsonArray();
            matched.getSm().forEach(arr::add);
            out.add("sm", arr);
        }
        if (slabRatesJson != null && !slabRatesJson.isBlank()) {
            try {
                com.google.gson.JsonObject obj = com.google.gson.JsonParser.parseString(slabRatesJson).getAsJsonObject();
                if (obj.has("ov") && obj.get("ov").isJsonArray()) {
                    out.add("ov", obj.get("ov"));
                }
            } catch (Exception ignored) {
            }
        }
        return out.size() > 0 ? out.toString() : "";
    }

    public static String normalizeAmountRangesJson(String rawJson) {
        InterestConfig tmp = new InterestConfig();
        tmp.setAmountRangesJson(rawJson);
        List<AmountRange> clean = tmp.getAmountRangeList();
        return clean.isEmpty() ? "" : GSON.toJson(clean);
    }
}
