package com.aurelia.jewellery.dao;

import com.aurelia.jewellery.model.PawnAgreement;
import com.aurelia.jewellery.util.DBConnection;
import com.aurelia.jewellery.util.InterestCalculatorUtil;
import java.math.BigDecimal;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class PawnAgreementDAO {

    private static final String CLOSED_STATUSES = "'REDEEMED', 'CLOSED_AFTER_SETTLEMENT', 'AUCTIONED', 'SHOP_OWNED'";

    private static final String BASE_SELECT = "SELECT pa.*, c.full_name AS customer_name, c.customer_code, c.nic_number, c.contact_number, c.address, "
            + "g.gold_code, g.gold_type, g.gold_model, g.gold_weight, g.total_gold_price, g.notes AS gold_description, "
            + "u.full_name AS created_by_name, "
            + "pr.redemption_date, pr.total_settlement AS redeemed_amount "
            + "FROM pawn_agreements pa "
            + "JOIN customers c ON pa.customer_id = c.id "
            + "JOIN gold_details g ON pa.gold_id = g.id "
            + "LEFT JOIN users u ON pa.created_by = u.id "
            + "LEFT JOIN pawn_redemptions pr ON pr.pawn_id = pa.id ";

    private PawnAgreement mapRow(ResultSet rs) throws SQLException {
        PawnAgreement p = new PawnAgreement();
        p.setId(rs.getInt("id"));
        p.setPawnTicketNumber(rs.getString("pawn_ticket_number"));
        String pt = rs.getString("pawn_type");
        p.setPawnType("BANK".equals(pt) ? "BANK" : "SHOP");
        p.setCustomerId(rs.getInt("customer_id"));
        p.setCustomerName(rs.getString("customer_name"));
        p.setCustomerCode(rs.getString("customer_code"));
        p.setCustomerNic(rs.getString("nic_number"));
        p.setCustomerContact(rs.getString("contact_number"));
        p.setCustomerAddress(rs.getString("address"));
        p.setGoldId(rs.getInt("gold_id"));
        p.setGoldCode(rs.getString("gold_code"));
        p.setGoldType(rs.getString("gold_type"));
        p.setGoldModel(rs.getString("gold_model"));
        p.setGoldWeight(rs.getBigDecimal("gold_weight"));
        p.setTotalGoldPrice(rs.getBigDecimal("total_gold_price"));
        p.setGoldDescription(rs.getString("gold_description"));
        p.setPawnDate(rs.getDate("pawn_date"));
        p.setLoanAmount(rs.getBigDecimal("loan_amount"));
        p.setOutstandingPrincipal(rs.getBigDecimal("outstanding_principal"));
        p.setInterestRate(rs.getBigDecimal("interest_rate"));
        try {
            BigDecimal fm7 = rs.getBigDecimal("first_month_7d_rate");
            p.setFirstMonth7dRate(fm7 != null ? fm7 : new BigDecimal("1.00"));
            p.setUseFirstMonthRule(rs.getBoolean("use_first_month_rule"));
            p.setSlabRatesJson(rs.getString("slab_rates"));
        } catch (SQLException ignored) {
            p.setFirstMonth7dRate(new BigDecimal("1.00"));
            p.setUseFirstMonthRule(true);
        }
        p.setInterestRateType(rs.getString("interest_rate_type"));
        p.setInterestMethod(rs.getString("interest_method"));
        p.setDayCountConvention(rs.getString("day_count_convention"));
        p.setMinInterestMonths(rs.getInt("min_interest_months"));
        p.setGracePeriodDays(rs.getInt("grace_period_days"));
        p.setRoundingRule(rs.getString("rounding_rule"));
        p.setLateFeeRate(rs.getBigDecimal("late_fee_rate"));
        p.setLoanDurationMonths(rs.getInt("loan_duration_months"));
        p.setDueDate(rs.getDate("due_date"));
        p.setAgreedTerms(rs.getString("agreed_terms"));
        p.setInterestPaid(rs.getBigDecimal("interest_paid"));
        p.setLateChargesPaid(rs.getBigDecimal("late_charges_paid"));
        p.setPawnStatus(rs.getString("pawn_status"));
        int createdBy = rs.getInt("created_by");
        p.setCreatedBy(rs.wasNull() ? null : createdBy);
        p.setCreatedByName(rs.getString("created_by_name"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setRedemptionDate(rs.getDate("redemption_date"));
        p.setRedeemedAmount(rs.getBigDecimal("redeemed_amount"));
        if (p.getPawnDate() != null) {
            p.setPawnDateIso(p.getPawnDate().toLocalDate().toString());
        }
        if (p.getDueDate() != null) {
            LocalDate dueLocal = p.getDueDate().toLocalDate();
            p.setDueDateIso(dueLocal.toString());
            p.setDaysUntilDue(java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(), dueLocal));
        }

        LocalDate asOf = LocalDate.now();
        BigDecimal storedPrincipal = p.getOutstandingPrincipal();
        boolean settled = "REDEEMED".equals(p.getPawnStatus())
                || "CLOSED_AFTER_SETTLEMENT".equals(p.getPawnStatus());
        if (settled) {
            if (p.getRedemptionDate() != null) {
                asOf = p.getRedemptionDate().toLocalDate();
            }
            if (p.getLoanAmount() != null) {
                p.setOutstandingPrincipal(p.getLoanAmount());
            }
        }
        InterestCalculatorUtil.InterestBreakdown bd = InterestCalculatorUtil.calculate(p, asOf);
        p.setOutstandingPrincipal(storedPrincipal);
        p.setAccruedInterest(bd.accruedInterest());
        p.setOutstandingInterest(bd.outstandingInterest());
        p.setLateChargesDue(bd.lateChargesDue());
        p.setTotalRedemptionDue(bd.totalRedemptionDue());
        p.setOverdueDays(bd.overdueDays());
        if (settled && p.getRedeemedAmount() == null) {
            p.setRedeemedAmount(p.getLoanAmount() != null
                    ? p.getLoanAmount().add(bd.accruedInterest())
                    : bd.totalRedemptionDue());
        }
        return p;
    }

    /**
     * Automatically flags DUE_SOON (within 1 month of due date) and OVERDUE (past
     * due_date)
     * without ever transferring ownership automatically.
     */
    public void refreshDueStatuses() throws SQLException {
        String markOverdueSql = "UPDATE pawn_agreements SET pawn_status = 'OVERDUE' "
                + "WHERE due_date < CURDATE() AND outstanding_principal > 0 "
                + "AND pawn_status IN ('ACTIVE', 'PARTIALLY_PAID', 'DUE_SOON')";
        String markDueSoonSql = "UPDATE pawn_agreements SET pawn_status = 'DUE_SOON' "
                + "WHERE due_date >= CURDATE() AND due_date <= DATE_ADD(CURDATE(), INTERVAL 1 MONTH) "
                + "AND outstanding_principal > 0 AND pawn_status IN ('ACTIVE', 'PARTIALLY_PAID')";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps1 = conn.prepareStatement(markOverdueSql)) {
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = conn.prepareStatement(markDueSoonSql)) {
                ps2.executeUpdate();
            }
        }
    }

    public List<PawnAgreement> findAll(String search, String status) throws SQLException {
        return findAll(search, status, null, null, null, null);
    }

    /**
     * Totals per pawn type for ACTIVE (not closed) pawns, following the list filters:
     * [count, total loan amount, outstanding principal]. If a status filter is chosen, that status is used instead.
     */
    public java.util.Map<String, BigDecimal[]> totalsByType(String search, String status,
            java.sql.Date from, java.sql.Date to) throws SQLException {
        refreshDueStatuses();
        java.util.Map<String, BigDecimal[]> totals = new java.util.LinkedHashMap<>();
        totals.put("BANK", new BigDecimal[] { BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO });
        totals.put("SHOP", new BigDecimal[] { BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO });
        StringBuilder sql = new StringBuilder("SELECT pa.pawn_type, COUNT(*) AS cnt, COALESCE(SUM(pa.loan_amount), 0) AS loans, "
                + "COALESCE(SUM(pa.outstanding_principal), 0) AS outstanding "
                + "FROM pawn_agreements pa JOIN customers c ON pa.customer_id = c.id "
                + "JOIN gold_details g ON pa.gold_id = g.id WHERE 1=1");
        List<Object> params = new ArrayList<>();
        if (status != null && !status.isBlank()) {
            sql.append(" AND pa.pawn_status = ?");
            params.add(status.trim());
        } else {
            sql.append(" AND pa.pawn_status NOT IN (" + CLOSED_STATUSES + ")");
        }
        if (search != null && !search.isBlank()) {
            sql.append(" AND (pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR c.nic_number LIKE ? "
                    + "OR c.contact_number LIKE ? OR g.gold_code LIKE ?)");
            String like = "%" + search.trim() + "%";
            for (int i = 0; i < 5; i++) {
                params.add(like);
            }
        }
        if (from != null) {
            sql.append(" AND pa.pawn_date >= ?");
            params.add(from);
        }
        if (to != null) {
            sql.append(" AND pa.pawn_date <= ?");
            params.add(to);
        }
        sql.append(" GROUP BY pa.pawn_type");
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = "BANK".equals(rs.getString("pawn_type")) ? "BANK" : "SHOP";
                    totals.put(key, new BigDecimal[] { BigDecimal.valueOf(rs.getInt("cnt")),
                            rs.getBigDecimal("loans"), rs.getBigDecimal("outstanding") });
                }
            }
        }
        return totals;
    }

    public List<PawnAgreement> findAll(String search, String status, String pawnType,
            java.sql.Date from, java.sql.Date to) throws SQLException {
        return findAll(search, status, pawnType, from, to, null);
    }

    public List<PawnAgreement> findAll(String search, String status, String pawnType,
            java.sql.Date from, java.sql.Date to, String sortBy) throws SQLException {
        refreshDueStatuses();
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.isBlank()) {
            sql.append(
                    " AND (pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR c.nic_number LIKE ? OR c.contact_number LIKE ? OR g.gold_code LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (status != null && !status.isBlank()) {
            sql.append(" AND pa.pawn_status = ?");
            params.add(status.trim());
        }
        if (pawnType != null && !pawnType.isBlank()) {
            sql.append(" AND pa.pawn_type = ?");
            params.add(pawnType.trim());
        }
        if (from != null) {
            sql.append(" AND pa.pawn_date >= ?");
            params.add(from);
        }
        if (to != null) {
            sql.append(" AND pa.pawn_date <= ?");
            params.add(to);
        }
        sql.append(" ORDER BY ").append(resolvePawnSort(sortBy, "pa.pawn_date DESC, pa.id DESC"));

        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<PawnAgreement> findOpenPawns() throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT
                + "WHERE pa.pawn_status NOT IN (" + CLOSED_STATUSES + ") "
                + "ORDER BY pa.id DESC";
        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /**
     * Open pledges that are overdue or due within the next month — used for bell
     * notifications.
     */
    public List<PawnAgreement> findDueWithinOneMonth() throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT
                + "WHERE pa.pawn_status NOT IN (" + CLOSED_STATUSES + ") "
                + "AND pa.outstanding_principal > 0 "
                + "AND pa.due_date <= DATE_ADD(CURDATE(), INTERVAL 1 MONTH) "
                + "ORDER BY pa.due_date ASC";
        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<PawnAgreement> findOverdueAndLegalPawns(String search, String status) throws SQLException {
        return findOverdueAndLegalPawns(search, status, null);
    }

    public List<PawnAgreement> findOverdueAndLegalPawns(String search, String status, String pawnType) throws SQLException {
        return findOverdueAndLegalPawns(search, status, pawnType, null);
    }

    public List<PawnAgreement> findOverdueAndLegalPawns(String search, String status, String pawnType, String sortBy) throws SQLException {
        refreshDueStatuses();
        StringBuilder sql = new StringBuilder(BASE_SELECT)
                .append("WHERE (pa.due_date < CURDATE() OR pa.pawn_status IN ('OVERDUE', 'NOTICE_SENT', 'AUCTION_ELIGIBLE', 'AUCTION_PENDING')) ")
                .append("AND pa.pawn_status NOT IN (" + CLOSED_STATUSES + ") ");
        List<Object> params = new ArrayList<>();
        if (search != null && !search.isBlank()) {
            sql.append(
                    "AND (pa.pawn_ticket_number LIKE ? OR c.full_name LIKE ? OR c.nic_number LIKE ? OR c.contact_number LIKE ?) ");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (status != null && !status.isBlank()) {
            sql.append("AND pa.pawn_status = ? ");
            params.add(status.trim());
        }
        if (pawnType != null && !pawnType.isBlank()) {
            sql.append("AND pa.pawn_type = ? ");
            params.add(pawnType.trim());
        }
        sql.append("ORDER BY ").append(resolvePawnSort(sortBy, "pa.due_date ASC, pa.id DESC"));

        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    private static String resolvePawnSort(String sortBy, String defaultOrder) {
        if (sortBy == null) return defaultOrder;
        return switch (sortBy.trim()) {
            case "pawn_asc" -> "pa.pawn_date ASC, pa.id ASC";
            case "pawn_desc" -> "pa.pawn_date DESC, pa.id DESC";
            case "due_asc" -> "pa.due_date ASC, pa.id ASC";
            case "due_desc" -> "pa.due_date DESC, pa.id DESC";
            default -> defaultOrder;
        };
    }

    public PawnAgreement findById(int id) throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT + "WHERE pa.id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<PawnAgreement> findByCustomerId(int customerId) throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT + "WHERE pa.customer_id = ? ORDER BY pa.id DESC";
        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public PawnAgreement findLatestByGoldId(int goldId) throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT + "WHERE pa.gold_id = ? ORDER BY pa.id DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, goldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public PawnAgreement findByTicketOrCustomer(String query) throws SQLException {
        refreshDueStatuses();
        String sql = BASE_SELECT
                + "WHERE pa.pawn_ticket_number = ? OR c.nic_number = ? OR c.contact_number = ? "
                + "ORDER BY pa.id DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            String q = query.trim();
            ps.setString(1, q);
            ps.setString(2, q);
            ps.setString(3, q);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean existsByTicketNumber(String ticketNumber) throws SQLException {
        String sql = "SELECT COUNT(*) FROM pawn_agreements WHERE LOWER(pawn_ticket_number) = LOWER(?)";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ticketNumber.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public boolean hasRepayments(int pawnId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM pawn_repayments WHERE pawn_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pawnId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public void update(PawnAgreement pawn) throws SQLException {
        String sql = "UPDATE pawn_agreements SET pawn_ticket_number = ?, pawn_type = ?, customer_id = ?, pawn_date = ?, "
                + "loan_amount = ?, outstanding_principal = ?, loan_duration_months = ?, due_date = ?, pawn_status = ? "
                + "WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, pawn.getPawnTicketNumber());
            ps.setString(2, pawn.getPawnType());
            ps.setInt(3, pawn.getCustomerId());
            ps.setDate(4, pawn.getPawnDate());
            ps.setBigDecimal(5, pawn.getLoanAmount());
            ps.setBigDecimal(6, pawn.getOutstandingPrincipal());
            ps.setInt(7, pawn.getLoanDurationMonths());
            ps.setDate(8, pawn.getDueDate());
            ps.setString(9, pawn.getPawnStatus());
            ps.setInt(10, pawn.getId());
            ps.executeUpdate();
        }
    }

    public void delete(int id) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps1 = conn.prepareStatement("DELETE FROM gold_custody WHERE pawn_id = ?")) {
                    ps1.setInt(1, id);
                    ps1.executeUpdate();
                }
                try (PreparedStatement ps2 = conn
                        .prepareStatement("DELETE FROM pawn_legal_actions WHERE pawn_id = ?")) {
                    ps2.setInt(1, id);
                    ps2.executeUpdate();
                }
                try (PreparedStatement ps3 = conn.prepareStatement("DELETE FROM pawn_agreements WHERE id = ?")) {
                    ps3.setInt(1, id);
                    ps3.executeUpdate();
                }
                conn.commit();
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void finalizeAsShopOwned(int pawnId, Integer adminId) throws SQLException {
        String lockSql = "SELECT pawn_status FROM pawn_agreements WHERE id = ? FOR UPDATE";
        String updatePawnSql = "UPDATE pawn_agreements SET pawn_status = 'SHOP_OWNED' WHERE id = ?";
        String updateCustodySql = "UPDATE gold_custody SET packet_status = 'SHOP_OWNED', released_by = ?, handover_date = CURDATE() WHERE pawn_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String status;
                try (PreparedStatement lockPs = conn.prepareStatement(lockSql)) {
                    lockPs.setInt(1, pawnId);
                    try (ResultSet rs = lockPs.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Pawn agreement not found.");
                        }
                        status = rs.getString("pawn_status");
                    }
                }
                if ("REDEEMED".equals(status) || "SHOP_OWNED".equals(status) || "AUCTIONED".equals(status)
                        || "CLOSED_AFTER_SETTLEMENT".equals(status)) {
                    throw new IllegalArgumentException("This pledge is already closed (" + status + ").");
                }
                try (PreparedStatement upd = conn.prepareStatement(updatePawnSql)) {
                    upd.setInt(1, pawnId);
                    upd.executeUpdate();
                }
                try (PreparedStatement cPs = conn.prepareStatement(updateCustodySql)) {
                    if (adminId != null) {
                        cPs.setInt(1, adminId);
                    } else {
                        cPs.setNull(1, Types.INTEGER);
                    }
                    cPs.setInt(2, pawnId);
                    cPs.executeUpdate();
                }
                conn.commit();
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                if (ex instanceof RuntimeException runEx) {
                    throw runEx;
                }
                throw new SQLException("Failed to finalize overdue pledge as shop-owned.", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public boolean existsActiveForGold(int goldId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM pawn_agreements WHERE gold_id = ? "
                + "AND pawn_status NOT IN (" + CLOSED_STATUSES + ")";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, goldId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public int insertWithCustody(PawnAgreement pawn, String storageLocation, String lockerNumber, String goldDesc)
            throws SQLException {
        String insertPawnSql = "INSERT INTO pawn_agreements (pawn_ticket_number, customer_id, gold_id, pawn_date, loan_amount, "
                + "outstanding_principal, interest_rate, first_month_7d_rate, use_first_month_rule, slab_rates, interest_rate_type, interest_method, day_count_convention, "
                + "min_interest_months, grace_period_days, rounding_rule, late_fee_rate, loan_duration_months, due_date, "
                + "agreed_terms, interest_paid, late_charges_paid, pawn_status, created_by, created_at, pawn_type) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0.00, 0.00, ?, ?, ?, ?)";
        String updateTicketSql = "UPDATE pawn_agreements SET pawn_ticket_number = ? WHERE id = ?";
        String insertCustodySql = "INSERT INTO gold_custody (packet_number, pawn_id, gold_description, gold_weight, storage_location, locker_number, packet_status, received_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, 'IN_CUSTODY', ?)";
        String updatePacketSql = "UPDATE gold_custody SET packet_number = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            String manualTicket = pawn.getPawnTicketNumber() != null ? pawn.getPawnTicketNumber().trim() : "";
            try (PreparedStatement ps = conn.prepareStatement(insertPawnSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1,
                        !manualTicket.isEmpty() ? manualTicket : "TMP-" + UUID.randomUUID().toString().substring(0, 8));
                ps.setInt(2, pawn.getCustomerId());
                ps.setInt(3, pawn.getGoldId());
                ps.setDate(4, pawn.getPawnDate());
                ps.setBigDecimal(5, pawn.getLoanAmount());
                ps.setBigDecimal(6, pawn.getOutstandingPrincipal());
                ps.setBigDecimal(7, pawn.getInterestRate());
                ps.setBigDecimal(8, pawn.getFirstMonth7dRate() != null ? pawn.getFirstMonth7dRate() : new BigDecimal("1.00"));
                ps.setBoolean(9, pawn.isUseFirstMonthRule());
                ps.setString(10, pawn.getSlabRatesJson());
                ps.setString(11, pawn.getInterestRateType());
                ps.setString(12, pawn.getInterestMethod());
                ps.setString(13, pawn.getDayCountConvention());
                ps.setInt(14, pawn.getMinInterestMonths());
                ps.setInt(15, pawn.getGracePeriodDays());
                ps.setString(16, pawn.getRoundingRule());
                ps.setBigDecimal(17, pawn.getLateFeeRate());
                ps.setInt(18, pawn.getLoanDurationMonths());
                ps.setDate(19, pawn.getDueDate());
                ps.setString(20, pawn.getAgreedTerms());
                ps.setString(21, pawn.getPawnStatus());
                if (pawn.getCreatedBy() != null) {
                    ps.setInt(22, pawn.getCreatedBy());
                } else {
                    ps.setNull(22, Types.INTEGER);
                }
                // Save the exact date AND time the agreement was created
                java.sql.Timestamp createdAt = java.sql.Timestamp.from(java.time.Instant.now());
                ps.setTimestamp(23, createdAt);
                ps.setString(24, "BANK".equals(pawn.getPawnType()) ? "BANK" : "SHOP");
                ps.executeUpdate();
                pawn.setCreatedAt(createdAt);

                int pawnId;
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Failed to retrieve generated pawn agreement ID.");
                    }
                    pawnId = keys.getInt(1);
                }

                int year = pawn.getPawnDate().toLocalDate().getYear();
                String ticketNumber = !manualTicket.isEmpty() ? manualTicket
                        : String.format("PWN-%d-%04d", year, pawnId);
                if (manualTicket.isEmpty()) {
                    try (PreparedStatement tPs = conn.prepareStatement(updateTicketSql)) {
                        tPs.setString(1, ticketNumber);
                        tPs.setInt(2, pawnId);
                        tPs.executeUpdate();
                    }
                }

                int custodyId;
                try (PreparedStatement cPs = conn.prepareStatement(insertCustodySql, Statement.RETURN_GENERATED_KEYS)) {
                    cPs.setString(1, "TMP-" + UUID.randomUUID().toString().substring(0, 8));
                    cPs.setInt(2, pawnId);
                    cPs.setString(3, goldDesc);
                    cPs.setBigDecimal(4, pawn.getGoldWeight());
                    cPs.setString(5, storageLocation);
                    cPs.setString(6, lockerNumber);
                    if (pawn.getCreatedBy() != null) {
                        cPs.setInt(7, pawn.getCreatedBy());
                    } else {
                        cPs.setNull(7, Types.INTEGER);
                    }
                    cPs.executeUpdate();
                    try (ResultSet cKeys = cPs.getGeneratedKeys()) {
                        if (!cKeys.next()) {
                            throw new SQLException("Failed to create gold custody packet.");
                        }
                        custodyId = cKeys.getInt(1);
                    }
                }
                String packetNumber = String.format("PKT-%04d", custodyId);
                try (PreparedStatement pPs = conn.prepareStatement(updatePacketSql)) {
                    pPs.setString(1, packetNumber);
                    pPs.setInt(2, custodyId);
                    pPs.executeUpdate();
                }

                conn.commit();
                pawn.setId(pawnId);
                pawn.setPawnTicketNumber(ticketNumber);
                return pawnId;
            } catch (Exception ex) {
                conn.rollback();
                if (ex instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                throw new SQLException("Failed to create pawn agreement", ex);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // ---------------- Today stats ----------------

    public List<PawnAgreement> findByPawnDateToday() throws SQLException {
        return queryList(BASE_SELECT + "WHERE pa.pawn_date = CURDATE() ORDER BY pa.id DESC");
    }

    /** All open pledges whose due date has passed (still unredeemed). */
    public List<PawnAgreement> findOpenOverdue() throws SQLException {
        refreshDueStatuses();
        return queryList(BASE_SELECT + "WHERE pa.due_date < CURDATE() AND pa.outstanding_principal > 0 "
                + "AND pa.pawn_status NOT IN (" + CLOSED_STATUSES + ") ORDER BY pa.due_date DESC");
    }

    public int countRepaymentsToday() throws SQLException {
        return countSql("SELECT COUNT(*) FROM pawn_repayments WHERE payment_date = CURDATE()");
    }

    public int countRedemptionsToday() throws SQLException {
        return countSql("SELECT COUNT(*) FROM pawn_redemptions WHERE redemption_date = CURDATE()");
    }

    /** Distinct pawns touched today: created, repaid or redeemed. */
    public int countPawnsHandledToday() throws SQLException {
        return countSql("SELECT COUNT(*) FROM ("
                + "SELECT id AS pid FROM pawn_agreements WHERE pawn_date = CURDATE() "
                + "UNION SELECT pawn_id FROM pawn_repayments WHERE payment_date = CURDATE() "
                + "UNION SELECT pawn_id FROM pawn_redemptions WHERE redemption_date = CURDATE()) t");
    }

    private int countSql(String sql) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private List<PawnAgreement> queryList(String sql) throws SQLException {
        List<PawnAgreement> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }
}
