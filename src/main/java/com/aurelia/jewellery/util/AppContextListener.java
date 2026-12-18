package com.aurelia.jewellery.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Ensures schema compatibility for gold_details on startup and clean HikariCP shutdown.
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try (Connection conn = DBConnection.getConnection()) {
            ensureColumn(conn, "gold_details", "time_period",
                    "ALTER TABLE gold_details ADD COLUMN time_period INT NOT NULL DEFAULT 6 AFTER price_per_gram");
            ensureColumn(conn, "gold_details", "start_date",
                    "ALTER TABLE gold_details ADD COLUMN start_date DATE NULL AFTER time_period");
            try (Statement st = conn.createStatement()) {
                st.executeUpdate("UPDATE gold_details SET start_date = DATE(created_at) WHERE start_date IS NULL");
            }
            dropColumnIfExists(conn, "gold_details", "making_charges");
            dropColumnIfExists(conn, "gold_details", "other_charges");

            ensureColumn(conn, "shop_settings", "pawn_rate_24k",
                    "ALTER TABLE shop_settings ADD COLUMN pawn_rate_24k DECIMAL(12, 2) NULL AFTER rate_18k");
            ensureColumn(conn, "shop_settings", "pawn_rate_22k",
                    "ALTER TABLE shop_settings ADD COLUMN pawn_rate_22k DECIMAL(12, 2) NULL AFTER pawn_rate_24k");
            ensureColumn(conn, "shop_settings", "pawn_rate_18k",
                    "ALTER TABLE shop_settings ADD COLUMN pawn_rate_18k DECIMAL(12, 2) NULL AFTER pawn_rate_22k");
            ensureColumn(conn, "shop_settings", "custom_karats",
                    "ALTER TABLE shop_settings ADD COLUMN custom_karats VARCHAR(255) NULL AFTER pawn_rate_18k");
            ensureColumn(conn, "shop_settings", "require_nic",
                    "ALTER TABLE shop_settings ADD COLUMN require_nic BOOLEAN NOT NULL DEFAULT TRUE AFTER custom_karats");
            ensureColumn(conn, "shop_settings", "require_phone",
                    "ALTER TABLE shop_settings ADD COLUMN require_phone BOOLEAN NOT NULL DEFAULT TRUE AFTER require_nic");
            ensureColumn(conn, "shop_settings", "require_address",
                    "ALTER TABLE shop_settings ADD COLUMN require_address BOOLEAN NOT NULL DEFAULT TRUE AFTER require_phone");

            try (Statement st = conn.createStatement()) {
                st.executeUpdate("ALTER TABLE customers MODIFY nic_number VARCHAR(30) NULL");
                st.executeUpdate("ALTER TABLE customers MODIFY contact_number VARCHAR(30) NULL");
                st.executeUpdate("ALTER TABLE customers MODIFY address VARCHAR(255) NULL");
            } catch (SQLException ignoredCustAlter) {
            }

            try (Statement st = conn.createStatement()) {
                st.executeUpdate("ALTER TABLE gold_details MODIFY gold_type VARCHAR(15) NOT NULL");
                st.executeUpdate("ALTER TABLE gold_details MODIFY gold_model VARCHAR(80) NOT NULL");
            } catch (SQLException ignoredGoldAlter) {
            }

            ensureColumn(conn, "payment_plans", "principal_amount",
                    "ALTER TABLE payment_plans ADD COLUMN principal_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00 AFTER end_date");
            ensureColumn(conn, "payment_plans", "interest_amount",
                    "ALTER TABLE payment_plans ADD COLUMN interest_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00 AFTER principal_amount");
            try (Statement st = conn.createStatement()) {
                st.executeUpdate("UPDATE payment_plans SET principal_amount = total_payable_amount WHERE principal_amount = 0.00");
            }
            ensurePawnbrokingTables(conn);
            ensureColumn(conn, "users", "profile_photo",
                    "ALTER TABLE users ADD COLUMN profile_photo MEDIUMTEXT NULL AFTER phone");
            ensureColumn(conn, "interest_config", "first_month_7d_rate",
                    "ALTER TABLE interest_config ADD COLUMN first_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 1.00 AFTER default_interest_rate");
            ensureColumn(conn, "interest_config", "use_first_month_rule",
                    "ALTER TABLE interest_config ADD COLUMN use_first_month_rule BOOLEAN NOT NULL DEFAULT TRUE AFTER first_month_7d_rate");
            ensureColumn(conn, "interest_config", "amount_ranges",
                    "ALTER TABLE interest_config ADD COLUMN amount_ranges TEXT NULL AFTER late_fee_rate");
            ensureColumn(conn, "interest_config", "slab_rates",
                    "ALTER TABLE interest_config ADD COLUMN slab_rates TEXT NULL AFTER amount_ranges");
            ensureColumn(conn, "pawn_agreements", "first_month_7d_rate",
                    "ALTER TABLE pawn_agreements ADD COLUMN first_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 1.00 AFTER interest_rate");
            ensureColumn(conn, "pawn_agreements", "use_first_month_rule",
                    "ALTER TABLE pawn_agreements ADD COLUMN use_first_month_rule BOOLEAN NOT NULL DEFAULT TRUE AFTER first_month_7d_rate");
            ensureColumn(conn, "pawn_agreements", "slab_rates",
                    "ALTER TABLE pawn_agreements ADD COLUMN slab_rates TEXT NULL AFTER use_first_month_rule");
            // BANK = pawned at a bank by the shop; SHOP = pawned at our shop by customers. Existing rows default to SHOP.
            ensureColumn(conn, "pawn_agreements", "pawn_type",
                    "ALTER TABLE pawn_agreements ADD COLUMN pawn_type VARCHAR(10) NOT NULL DEFAULT 'SHOP' AFTER pawn_ticket_number");
            try (Statement st = conn.createStatement()) {
                st.executeUpdate("ALTER TABLE pawn_agreements MODIFY pawn_status ENUM('ACTIVE', 'PARTIALLY_PAID', 'DUE_SOON', 'OVERDUE', 'NOTICE_SENT', 'AUCTION_ELIGIBLE', 'AUCTION_PENDING', 'REDEEMED', 'CLOSED_AFTER_SETTLEMENT', 'AUCTIONED', 'SHOP_OWNED') NOT NULL DEFAULT 'ACTIVE'");
                st.executeUpdate("ALTER TABLE gold_custody MODIFY packet_status ENUM('IN_CUSTODY', 'RELEASED', 'AUCTION_DISPOSED', 'SHOP_OWNED') NOT NULL DEFAULT 'IN_CUSTODY'");
            } catch (SQLException ignoredEnum) {
                // Enum already includes SHOP_OWNED or table not created yet
            }
        } catch (Exception ex) {
            // Never block/abort web app startup (which causes HTTP 404 for every URL)
            // if the DB is not reachable or schema setup fails.
            sce.getServletContext().log("DB schema check skipped: " + ex.getMessage());
        }
    }

    private void ensurePawnbrokingTables(Connection conn) throws SQLException {
        try (Statement st = conn.createStatement()) {
            st.execute("""
                CREATE TABLE IF NOT EXISTS interest_config (
                    id INT PRIMARY KEY DEFAULT 1,
                    default_interest_rate DECIMAL(6, 2) NOT NULL DEFAULT 2.00,
                    interest_rate_type ENUM('MONTHLY', 'ANNUAL') NOT NULL DEFAULT 'MONTHLY',
                    calculation_method ENUM('SIMPLE', 'COMPOUND') NOT NULL DEFAULT 'SIMPLE',
                    min_interest_months INT NOT NULL DEFAULT 1,
                    grace_period_days INT NOT NULL DEFAULT 7,
                    day_count_convention ENUM('COMPLETE_MONTHS', 'ACTUAL_30', 'ACTUAL_365') NOT NULL DEFAULT 'COMPLETE_MONTHS',
                    rounding_rule ENUM('HALF_UP', 'CEILING', 'FLOOR') NOT NULL DEFAULT 'HALF_UP',
                    late_fee_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.50,
                    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                ) ENGINE=InnoDB
            """);
            st.executeUpdate("""
                INSERT INTO interest_config (id, default_interest_rate, interest_rate_type, calculation_method, min_interest_months, grace_period_days, day_count_convention, rounding_rule, late_fee_rate)
                VALUES (1, 2.00, 'MONTHLY', 'SIMPLE', 1, 7, 'COMPLETE_MONTHS', 'HALF_UP', 0.50)
                ON DUPLICATE KEY UPDATE id = id
            """);
            st.execute("""
                CREATE TABLE IF NOT EXISTS pawn_agreements (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    pawn_ticket_number VARCHAR(30) NOT NULL UNIQUE,
                    pawn_type VARCHAR(10) NOT NULL DEFAULT 'SHOP',
                    customer_id INT NOT NULL,
                    gold_id INT NOT NULL,
                    pawn_date DATE NOT NULL,
                    loan_amount DECIMAL(14, 2) NOT NULL,
                    outstanding_principal DECIMAL(14, 2) NOT NULL,
                    interest_rate DECIMAL(6, 2) NOT NULL,
                    interest_rate_type ENUM('MONTHLY', 'ANNUAL') NOT NULL DEFAULT 'MONTHLY',
                    interest_method ENUM('SIMPLE', 'COMPOUND') NOT NULL DEFAULT 'SIMPLE',
                    day_count_convention ENUM('COMPLETE_MONTHS', 'ACTUAL_30', 'ACTUAL_365') NOT NULL DEFAULT 'COMPLETE_MONTHS',
                    min_interest_months INT NOT NULL DEFAULT 1,
                    grace_period_days INT NOT NULL DEFAULT 7,
                    rounding_rule ENUM('HALF_UP', 'CEILING', 'FLOOR') NOT NULL DEFAULT 'HALF_UP',
                    late_fee_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.50,
                    loan_duration_months INT NOT NULL,
                    due_date DATE NOT NULL,
                    agreed_terms TEXT,
                    interest_paid DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                    late_charges_paid DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                    pawn_status ENUM('ACTIVE', 'PARTIALLY_PAID', 'DUE_SOON', 'OVERDUE', 'NOTICE_SENT', 'AUCTION_ELIGIBLE', 'AUCTION_PENDING', 'REDEEMED', 'CLOSED_AFTER_SETTLEMENT', 'AUCTIONED', 'SHOP_OWNED') NOT NULL DEFAULT 'ACTIVE',
                    created_by INT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_pawn_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_pawn_gold FOREIGN KEY (gold_id) REFERENCES gold_details(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_pawn_creator FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
                ) ENGINE=InnoDB
            """);
            st.execute("""
                CREATE TABLE IF NOT EXISTS pawn_repayments (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    receipt_number VARCHAR(30) NOT NULL UNIQUE,
                    pawn_id INT NOT NULL,
                    customer_id INT NOT NULL,
                    payment_date DATE NOT NULL,
                    payment_type ENUM('FULL', 'PARTIAL', 'INTEREST_ONLY', 'PRINCIPAL_ONLY', 'RENEWAL') NOT NULL,
                    principal_paid DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                    interest_paid DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                    late_charges DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                    total_amount_paid DECIMAL(14, 2) NOT NULL,
                    payment_method ENUM('CASH', 'CARD', 'BANK_TRANSFER', 'CHEQUE', 'ONLINE') NOT NULL,
                    reference_number VARCHAR(80),
                    remarks VARCHAR(255),
                    received_by INT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_repay_pawn FOREIGN KEY (pawn_id) REFERENCES pawn_agreements(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_repay_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_repay_user FOREIGN KEY (received_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
                ) ENGINE=InnoDB
            """);
            st.execute("""
                CREATE TABLE IF NOT EXISTS pawn_redemptions (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    pawn_id INT NOT NULL UNIQUE,
                    redemption_date DATE NOT NULL,
                    final_principal_paid DECIMAL(14, 2) NOT NULL,
                    final_interest_paid DECIMAL(14, 2) NOT NULL,
                    total_settlement DECIMAL(14, 2) NOT NULL,
                    handed_over_by INT NULL,
                    received_by_name VARCHAR(120) NOT NULL,
                    confirmation_notes VARCHAR(255),
                    handover_confirmed BOOLEAN NOT NULL DEFAULT TRUE,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_redemp_pawn FOREIGN KEY (pawn_id) REFERENCES pawn_agreements(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_redemp_staff FOREIGN KEY (handed_over_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
                ) ENGINE=InnoDB
            """);
            st.execute("""
                CREATE TABLE IF NOT EXISTS pawn_legal_actions (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    pawn_id INT NOT NULL,
                    previous_status VARCHAR(40),
                    new_status VARCHAR(40) NOT NULL,
                    notice_date DATE NULL,
                    notice_type VARCHAR(60),
                    notice_reference VARCHAR(80),
                    notice_delivery_status VARCHAR(40),
                    legal_review_status VARCHAR(40),
                    auction_approved BOOLEAN NOT NULL DEFAULT FALSE,
                    auction_date DATE NULL,
                    auction_amount DECIMAL(14, 2) NULL,
                    settlement_details VARCHAR(255),
                    action_notes VARCHAR(255),
                    changed_by INT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_legal_pawn FOREIGN KEY (pawn_id) REFERENCES pawn_agreements(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_legal_user FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
                ) ENGINE=InnoDB
            """);
            st.execute("""
                CREATE TABLE IF NOT EXISTS gold_custody (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    packet_number VARCHAR(30) NOT NULL UNIQUE,
                    pawn_id INT NOT NULL UNIQUE,
                    gold_description VARCHAR(255) NOT NULL,
                    gold_photo_path VARCHAR(255),
                    gold_weight DECIMAL(10, 3) NOT NULL,
                    storage_location VARCHAR(100) NOT NULL,
                    locker_number VARCHAR(40) NOT NULL,
                    packet_status ENUM('IN_CUSTODY', 'RELEASED', 'AUCTION_DISPOSED', 'SHOP_OWNED') NOT NULL DEFAULT 'IN_CUSTODY',
                    received_by INT NULL,
                    released_by INT NULL,
                    handover_date DATE NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    CONSTRAINT fk_custody_pawn FOREIGN KEY (pawn_id) REFERENCES pawn_agreements(id) ON DELETE RESTRICT ON UPDATE CASCADE,
                    CONSTRAINT fk_custody_recv FOREIGN KEY (received_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
                    CONSTRAINT fk_custody_rel FOREIGN KEY (released_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
                ) ENGINE=InnoDB
            """);
        }
    }

    private void ensureColumn(Connection conn, String table, String column, String alterSql) throws SQLException {
        String checkSql = "SHOW COLUMNS FROM " + table + " LIKE ?";
        try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setString(1, column);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    try (Statement st = conn.createStatement()) {
                        st.execute(alterSql);
                    }
                }
            }
        }
    }

    private void dropColumnIfExists(Connection conn, String table, String column) throws SQLException {
        String checkSql = "SHOW COLUMNS FROM " + table + " LIKE ?";
        try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setString(1, column);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    try (Statement st = conn.createStatement()) {
                        st.execute("ALTER TABLE " + table + " DROP COLUMN " + column);
                    }
                }
            }
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        DBConnection.shutdown();
    }
}
