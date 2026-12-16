package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.CustomerDAO;
import com.aurelia.jewellery.dao.GoldDAO;
import com.aurelia.jewellery.model.GoldDetail;
import com.aurelia.jewellery.util.ValidationUtil;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public class GoldService {

    private static final Set<String> VALID_TYPES = Set.of("22K", "24K", "18K");
    private static final Set<String> VALID_MODELS = Set.of(
            "Ring", "Necklace", "Bracelet", "Chain", "Bangle", "Earring", "Other");

    private final GoldDAO goldDAO = new GoldDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();

    public List<GoldDetail> searchGoldDetails(String search, String goldType) throws SQLException {
        return goldDAO.findAll(search, goldType);
    }

    public List<GoldDetail> getAvailableGoldForPlan(Integer includeGoldId) throws SQLException {
        return goldDAO.findAvailableForPlan(includeGoldId);
    }

    public List<GoldDetail> getGoldByCustomer(int customerId) throws SQLException {
        return goldDAO.findByCustomerId(customerId);
    }

    public GoldDetail getGoldById(int id) throws SQLException {
        return goldDAO.findById(id);
    }

    public static BigDecimal calculateTotalGoldPrice(BigDecimal weight, BigDecimal pricePerGram) {
        if (weight == null || pricePerGram == null) {
            throw new IllegalArgumentException("Weight and price per gram are required.");
        }
        return pricePerGram.divide(BigDecimal.valueOf(8), 6, RoundingMode.HALF_UP)
                .multiply(weight)
                .setScale(2, RoundingMode.HALF_UP);
    }

    public int createGoldDetail(int customerId, String goldType, String goldModel,
                                BigDecimal weight, BigDecimal pricePerGram,
                                int timePeriod, String startDateStr,
                                String notes) throws SQLException {
        GoldDetail gold = validateAndBuild(customerId, goldType, goldModel, weight, pricePerGram, timePeriod, startDateStr, notes);
        return goldDAO.insert(gold);
    }

    public void updateGoldDetail(int id, int customerId, String goldType, String goldModel,
                                 BigDecimal weight, BigDecimal pricePerGram,
                                 int timePeriod, String startDateStr,
                                 String notes) throws SQLException {
        if (goldDAO.findById(id) == null) {
            throw new IllegalArgumentException("Gold record not found.");
        }
        GoldDetail gold = validateAndBuild(customerId, goldType, goldModel, weight, pricePerGram, timePeriod, startDateStr, notes);
        gold.setId(id);
        goldDAO.update(gold);
    }

    public void deleteGoldDetail(int id) throws SQLException {
        if (goldDAO.findById(id) == null) {
            throw new IllegalArgumentException("Gold record not found.");
        }
        if (goldDAO.hasPaymentPlans(id)) {
            throw new IllegalArgumentException("Cannot delete this gold item because it is linked to a monthly payment plan.");
        }
        goldDAO.delete(id);
    }

    private GoldDetail validateAndBuild(int customerId, String goldType, String goldModel,
                                      BigDecimal weight, BigDecimal pricePerGram,
                                      int timePeriod, String startDateStr,
                                      String notes) throws SQLException {
        if (customerDAO.findById(customerId) == null) {
            throw new IllegalArgumentException("Selected customer does not exist.");
        }
        String rawType = ValidationUtil.requireNonBlank(goldType, "Gold Type").toUpperCase().replace("K", "").trim();
        BigDecimal karatVal;
        try {
            karatVal = new BigDecimal(rawType);
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Invalid gold karat. Enter a valid karat up to 24K (e.g. 22K, 21K, 18K).");
        }
        if (karatVal.compareTo(BigDecimal.ZERO) <= 0 || karatVal.compareTo(BigDecimal.valueOf(24)) > 0) {
            throw new IllegalArgumentException("Gold karat must be between 1K and 24K.");
        }
        String type = karatVal.stripTrailingZeros().toPlainString() + "K";

        String model = ValidationUtil.requireNonBlank(goldModel, "Gold Model").trim();
        if (model.length() > 80) {
            throw new IllegalArgumentException("Gold model name is too long (max 80 characters).");
        }
        if (weight.compareTo(BigDecimal.ZERO) <= 0 || pricePerGram.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Gold weight and price per gram must be greater than zero.");
        }
        if (timePeriod <= 0 || timePeriod > 120) {
            throw new IllegalArgumentException("Time period must be between 1 and 120 months.");
        }
        LocalDate startDate = ValidationUtil.isBlank(startDateStr)
                ? LocalDate.now()
                : ValidationUtil.parseDate(startDateStr, "Start Date");

        GoldDetail gold = new GoldDetail();
        gold.setCustomerId(customerId);
        gold.setGoldType(type);
        gold.setGoldModel(model);
        gold.setGoldWeight(weight.setScale(3, RoundingMode.HALF_UP));
        gold.setPricePerGram(pricePerGram.setScale(2, RoundingMode.HALF_UP));
        gold.setTimePeriod(timePeriod);
        gold.setStartDate(Date.valueOf(startDate));
        gold.setTotalGoldPrice(calculateTotalGoldPrice(weight, pricePerGram));
        gold.setNotes(ValidationUtil.trimOrEmpty(notes));
        return gold;
    }
}
