
-- ============================================================================
-- Aurelia Gold - Jewellery Shop Management System
-- MySQL 8 Database Schema (tables only) + default admin user
-- =========================================================================

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS gold_custody;
DROP TABLE IF EXISTS pawn_legal_actions;
DROP TABLE IF EXISTS pawn_redemptions;
DROP TABLE IF EXISTS pawn_repayments;
DROP TABLE IF EXISTS pawn_agreements;
DROP TABLE IF EXISTS interest_config;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS payment_plans;
DROP TABLE IF EXISTS gold_details;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS areas;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS shop_settings;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Staff & Admin Users
CREATE TABLE users (
                       id INT AUTO_INCREMENT PRIMARY KEY,
                       staff_code VARCHAR(20) NOT NULL UNIQUE,
                       full_name VARCHAR(100) NOT NULL,
                       username VARCHAR(50) NOT NULL UNIQUE,
                       email VARCHAR(120) UNIQUE,
                       phone VARCHAR(25),
                       profile_photo MEDIUMTEXT NULL,
                       password_hash VARCHAR(255) NOT NULL,
                       role ENUM('ADMIN', 'STAFF') NOT NULL DEFAULT 'STAFF',
                       status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Geographic Areas
CREATE TABLE areas (
                       id INT AUTO_INCREMENT PRIMARY KEY,
                       area_name VARCHAR(100) NOT NULL UNIQUE,
                       description VARCHAR(255),
                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3. Customers
CREATE TABLE customers (
                           id INT AUTO_INCREMENT PRIMARY KEY,
                           customer_code VARCHAR(20) NOT NULL UNIQUE,
                           full_name VARCHAR(120) NOT NULL,
                           nic_number VARCHAR(30) NOT NULL UNIQUE,
                           contact_number VARCHAR(25) NOT NULL,
                           address VARCHAR(255) NOT NULL,
                           area_id INT NOT NULL,
                           registration_date DATE NOT NULL,
                           created_by INT NULL,
                           created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                           CONSTRAINT fk_customer_area FOREIGN KEY (area_id) REFERENCES areas(id)
                               ON DELETE RESTRICT ON UPDATE CASCADE,
                           CONSTRAINT fk_customer_creator FOREIGN KEY (created_by) REFERENCES users(id)
                               ON DELETE SET NULL ON UPDATE CASCADE,
                           INDEX idx_customer_area (area_id),
                           INDEX idx_customer_reg_date (registration_date),
                           INDEX idx_customer_name (full_name)
) ENGINE=InnoDB;

-- 4. Gold Details
CREATE TABLE gold_details (
                              id INT AUTO_INCREMENT PRIMARY KEY,
                              gold_code VARCHAR(20) NOT NULL UNIQUE,
                              customer_id INT NOT NULL,
                              gold_type VARCHAR(15) NOT NULL,
                              gold_model VARCHAR(80) NOT NULL,
                              gold_weight DECIMAL(10, 3) NOT NULL,
                              price_per_gram DECIMAL(12, 2) NOT NULL,
                              time_period INT NOT NULL DEFAULT 6,
                              start_date DATE NOT NULL,
                              total_gold_price DECIMAL(14, 2) NOT NULL,
                              notes VARCHAR(255),
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              CONSTRAINT chk_gold_weight CHECK (gold_weight > 0),
                              CONSTRAINT chk_gold_price_gram CHECK (price_per_gram > 0),
                              CONSTRAINT chk_gold_time_period CHECK (time_period > 0),
                              CONSTRAINT chk_total_gold_price CHECK (total_gold_price > 0),
                              CONSTRAINT fk_gold_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
                                  ON DELETE RESTRICT ON UPDATE CASCADE,
                              INDEX idx_gold_customer (customer_id),
                              INDEX idx_gold_type (gold_type)
) ENGINE=InnoDB;

-- 5. Monthly Payment Plans
CREATE TABLE payment_plans (
                               id INT AUTO_INCREMENT PRIMARY KEY,
                               plan_code VARCHAR(20) NOT NULL UNIQUE,
                               customer_id INT NOT NULL,
                               gold_id INT NOT NULL,
                               monthly_payment_amount DECIMAL(14, 2) NOT NULL,
                               number_of_months INT NOT NULL,
                               start_date DATE NOT NULL,
                               end_date DATE NOT NULL,
                               principal_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                               interest_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                               total_payable_amount DECIMAL(14, 2) NOT NULL,
                               paid_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
                               remaining_balance DECIMAL(14, 2) NOT NULL,
                               payment_status ENUM('ACTIVE', 'COMPLETED', 'OVERDUE', 'CANCELLED') NOT NULL DEFAULT 'ACTIVE',
                               created_by INT NULL,
                               created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               CONSTRAINT chk_plan_monthly CHECK (monthly_payment_amount > 0),
                               CONSTRAINT chk_plan_months CHECK (number_of_months > 0),
                               CONSTRAINT chk_plan_total CHECK (total_payable_amount > 0),
                               CONSTRAINT chk_plan_paid CHECK (paid_amount >= 0),
                               CONSTRAINT chk_plan_remaining CHECK (remaining_balance >= 0),
                               CONSTRAINT fk_plan_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
                                   ON DELETE RESTRICT ON UPDATE CASCADE,
                               CONSTRAINT fk_plan_gold FOREIGN KEY (gold_id) REFERENCES gold_details(id)
                                   ON DELETE RESTRICT ON UPDATE CASCADE,
                               CONSTRAINT fk_plan_creator FOREIGN KEY (created_by) REFERENCES users(id)
                                   ON DELETE SET NULL ON UPDATE CASCADE,
                               INDEX idx_plan_customer (customer_id),
                               INDEX idx_plan_status (payment_status),
                               INDEX idx_plan_dates (start_date, end_date)
) ENGINE=InnoDB;

-- 6. Financial Transactions
CREATE TABLE transactions (
                              id INT AUTO_INCREMENT PRIMARY KEY,
                              receipt_number VARCHAR(30) NOT NULL UNIQUE,
                              customer_id INT NOT NULL,
                              payment_plan_id INT NOT NULL,
                              payment_date DATE NOT NULL,
                              amount DECIMAL(14, 2) NOT NULL,
                              payment_method ENUM('CASH', 'CARD', 'BANK_TRANSFER', 'CHEQUE', 'ONLINE') NOT NULL,
                              reference_number VARCHAR(80),
                              remarks VARCHAR(255),
                              recorded_by INT NULL,
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              CONSTRAINT chk_txn_amount CHECK (amount > 0),
                              CONSTRAINT fk_txn_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
                                  ON DELETE RESTRICT ON UPDATE CASCADE,
                              CONSTRAINT fk_txn_plan FOREIGN KEY (payment_plan_id) REFERENCES payment_plans(id)
                                  ON DELETE RESTRICT ON UPDATE CASCADE,
                              CONSTRAINT fk_txn_recorder FOREIGN KEY (recorded_by) REFERENCES users(id)
                                  ON DELETE SET NULL ON UPDATE CASCADE,
                              INDEX idx_txn_date (payment_date),
                              INDEX idx_txn_customer (customer_id),
                              INDEX idx_txn_plan (payment_plan_id)
) ENGINE=InnoDB;

-- 7. Shop Settings
CREATE TABLE shop_settings (
                               id INT PRIMARY KEY DEFAULT 1,
                               shop_name VARCHAR(120) NOT NULL,
                               shop_tagline VARCHAR(180),
                               shop_address VARCHAR(255),
                               shop_phone VARCHAR(30),
                               shop_email VARCHAR(120),
                               currency_symbol VARCHAR(12) NOT NULL DEFAULT 'LKR ',
                               rate_24k DECIMAL(12, 2) NOT NULL DEFAULT 29500.00,
                               rate_22k DECIMAL(12, 2) NOT NULL DEFAULT 27100.00,
                               rate_18k DECIMAL(12, 2) NOT NULL DEFAULT 22200.00,
                               pawn_rate_24k DECIMAL(12, 2) NULL,
                               pawn_rate_22k DECIMAL(12, 2) NULL,
                               pawn_rate_18k DECIMAL(12, 2) NULL,
                               custom_karats VARCHAR(255) NULL,
                               updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================================
-- Pawnbroking, Interest Engine, Repayment, Redemption, Legal & Custody Tables
-- ============================================================================

-- 8. Interest Configuration
CREATE TABLE interest_config (
                                 id INT PRIMARY KEY DEFAULT 1,
                                 default_interest_rate DECIMAL(6, 2) NOT NULL DEFAULT 2.00,
                                 first_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 1.00,
                                 second_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.75,
                                 use_first_month_rule BOOLEAN NOT NULL DEFAULT TRUE,
                                 interest_rate_type ENUM('MONTHLY', 'ANNUAL') NOT NULL DEFAULT 'MONTHLY',
                                 calculation_method ENUM('SIMPLE', 'COMPOUND') NOT NULL DEFAULT 'SIMPLE',
                                 min_interest_months INT NOT NULL DEFAULT 1,
                                 grace_period_days INT NOT NULL DEFAULT 7,
                                 day_count_convention ENUM('COMPLETE_MONTHS', 'ACTUAL_30', 'ACTUAL_365') NOT NULL DEFAULT 'COMPLETE_MONTHS',
                                 rounding_rule ENUM('HALF_UP', 'CEILING', 'FLOOR') NOT NULL DEFAULT 'HALF_UP',
                                 late_fee_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.50,
                                 overdue_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.75,
                                 amount_ranges TEXT NULL,
                                 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 9. Pawn Agreements
CREATE TABLE pawn_agreements (
                                 id INT AUTO_INCREMENT PRIMARY KEY,
                                 pawn_ticket_number VARCHAR(30) NOT NULL UNIQUE,
                                 pawn_type VARCHAR(10) NOT NULL DEFAULT 'SHOP',
                                 customer_id INT NOT NULL,
                                 gold_id INT NOT NULL,
                                 pawn_date DATE NOT NULL,
                                 loan_amount DECIMAL(14, 2) NOT NULL,
                                 outstanding_principal DECIMAL(14, 2) NOT NULL,
                                 interest_rate DECIMAL(6, 2) NOT NULL,
                                 first_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 1.00,
                                 second_month_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.75,
                                 use_first_month_rule BOOLEAN NOT NULL DEFAULT TRUE,
                                 interest_rate_type ENUM('MONTHLY', 'ANNUAL') NOT NULL DEFAULT 'MONTHLY',
                                 interest_method ENUM('SIMPLE', 'COMPOUND') NOT NULL DEFAULT 'SIMPLE',
                                 day_count_convention ENUM('COMPLETE_MONTHS', 'ACTUAL_30', 'ACTUAL_365') NOT NULL DEFAULT 'COMPLETE_MONTHS',
                                 min_interest_months INT NOT NULL DEFAULT 1,
                                 grace_period_days INT NOT NULL DEFAULT 7,
                                 rounding_rule ENUM('HALF_UP', 'CEILING', 'FLOOR') NOT NULL DEFAULT 'HALF_UP',
                                 late_fee_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.50,
                                 overdue_7d_rate DECIMAL(6, 2) NOT NULL DEFAULT 0.75,
                                 amount_ranges TEXT NULL,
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
                                 CONSTRAINT fk_pawn_creator FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
                                 INDEX idx_pawn_status (pawn_status),
                                 INDEX idx_pawn_due_date (due_date)
) ENGINE=InnoDB;

-- 10. Pawn Repayments
CREATE TABLE pawn_repayments (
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
                                 CONSTRAINT fk_repay_user FOREIGN KEY (received_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
                                 INDEX idx_repay_date (payment_date)
) ENGINE=InnoDB;

-- 11. Pawn Redemptions
CREATE TABLE pawn_redemptions (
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
) ENGINE=InnoDB;

-- 12. Pawn Legal Actions
CREATE TABLE pawn_legal_actions (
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
) ENGINE=InnoDB;

-- 13. Gold Custody
CREATE TABLE gold_custody (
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
) ENGINE=InnoDB;

-- ============================================================================
-- Default Admin User (only data in this script)
-- Username: admin   Password: admin123   (BCrypt hash)
-- ============================================================================

INSERT INTO users (staff_code, full_name, username, email, phone, password_hash, role, status) VALUES
    ('STF-001', 'Arjun Ratnayake', 'admin', 'admin@aureliajewellers.lk', '+94 77 100 2001', '$2a$10$HpfYoX2BILC57SQYD139HOvQ/Tn3X3ztCjzj8SGedoEjRc6Op0/6q', 'ADMIN', 'ACTIVE');
