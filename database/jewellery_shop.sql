-- ============================================================================
-- Aurelia Gold - Jewellery Shop Management System
-- MySQL 8 Database Schema & Initial Seed Data
-- ============================================================================

CREATE DATABASE IF NOT EXISTS jewellery_shop
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE jewellery_shop;

SET FOREIGN_KEY_CHECKS = 0;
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
-- Seed Data
-- ============================================================================

INSERT INTO shop_settings (id, shop_name, shop_tagline, shop_address, shop_phone, shop_email, currency_symbol, rate_24k, rate_22k, rate_18k)
VALUES (1, 'Aurelia Royal Jewellers', 'Crafting Timeless Elegance Since 1998', 'No. 142, Sea Street, Colombo 11', '+94 11 245 8890', 'concierge@aureliajewellers.lk', 'LKR ', 29500.00, 27100.00, 22200.00);

-- ============================================================================
-- Pawnbroking, Interest Engine, Repayment, Redemption, Legal & Custody Tables
-- ============================================================================

CREATE TABLE IF NOT EXISTS interest_config (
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

INSERT INTO interest_config (id, default_interest_rate, interest_rate_type, calculation_method, min_interest_months, grace_period_days, day_count_convention, rounding_rule, late_fee_rate)
VALUES (1, 2.00, 'MONTHLY', 'SIMPLE', 1, 7, 'COMPLETE_MONTHS', 'HALF_UP', 0.50)
ON DUPLICATE KEY UPDATE id = id;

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
    CONSTRAINT fk_repay_user FOREIGN KEY (received_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_repay_date (payment_date)
) ENGINE=InnoDB;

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
) ENGINE=InnoDB;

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
) ENGINE=InnoDB;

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
) ENGINE=InnoDB;

-- Passwords (BCrypt):
-- admin / admin123
-- priya.staff / staff123
-- kamal.staff / staff123
INSERT INTO users (staff_code, full_name, username, email, phone, password_hash, role, status) VALUES
('STF-001', 'Arjun Ratnayake', 'admin', 'admin@aureliajewellers.lk', '+94 77 100 2001', '$2a$10$HpfYoX2BILC57SQYD139HOvQ/Tn3X3ztCjzj8SGedoEjRc6Op0/6q', 'ADMIN', 'ACTIVE'),
('STF-002', 'Priya Nadarajah', 'priya.staff', 'priya@aureliajewellers.lk', '+94 77 100 2002', '$2a$10$m/K6OgOKcXP9299555LKw.UIUQ0w9.zbDdxLTlWJxoBEUfvh0cy1S', 'STAFF', 'ACTIVE'),
('STF-003', 'Kamal Wijesinghe', 'kamal.staff', 'kamal@aureliajewellers.lk', '+94 77 100 2003', '$2a$10$m/K6OgOKcXP9299555LKw.UIUQ0w9.zbDdxLTlWJxoBEUfvh0cy1S', 'STAFF', 'ACTIVE');

INSERT INTO areas (area_name, description) VALUES
('Colombo Central', 'Pettah, Sea Street and Fort commercial gold district'),
('Wellawatte', 'Coastal residential & bridal jewellery hub'),
('Dehiwala', 'South Colombo suburban clientele'),
('Nugegoda', 'High-growth family and festive buyers'),
('Kandy City', 'Upcountry heritage & traditional jewellery customers');

INSERT INTO customers (customer_code, full_name, nic_number, contact_number, address, area_id, registration_date, created_by) VALUES
('CUS-0001', 'Nirmala Jayawardena', '198856701234', '+94 77 451 1122', '45 Galle Road, Wellawatte', 2, '2026-06-15', 1),
('CUS-0002', 'Suresh Subramaniam', '199123404567', '+94 71 882 3344', '118 Sea Street, Colombo 11', 1, '2026-07-08', 2),
('CUS-0003', 'Dilshan Perera', '198512908876', '+94 76 319 5500', '22 Hill Street, Dehiwala', 3, '2026-08-12', 2),
('CUS-0004', 'Fathima Rizvi', '199374102299', '+94 77 903 7711', '89 High Level Road, Nugegoda', 4, '2026-09-05', 1),
('CUS-0005', 'Kavitha Rajendran', '199065409988', '+94 75 224 6688', '14 Peradeniya Road, Kandy', 5, '2026-10-18', 3),
('CUS-0006', 'Rohan De Silva', '198233407755', '+94 77 612 9944', '73 Manning Place, Wellawatte', 2, '2026-11-11', 2),
('CUS-0007', 'Anjali Wickramasinghe', '199581203311', '+94 71 540 1209', '30 Stanley Thilakaratne Mw, Nugegoda', 4, '2026-12-01', 1);

INSERT INTO gold_details (gold_code, customer_id, gold_type, gold_model, gold_weight, price_per_gram, time_period, start_date, total_gold_price, notes) VALUES
('GLD-0001', 1, '22K', 'Necklace', 24.500, 27100.00, 10, '2026-06-15', 663950.00, 'Bridal traditional mango mala necklace'),
('GLD-0002', 2, '24K', 'Chain', 16.000, 29500.00, 6, '2026-06-01', 472000.00, '24K heavy curb link chain'),
('GLD-0003', 3, '22K', 'Bangle', 18.250, 27100.00, 5, '2026-07-12', 494575.00, 'Pair of carved heritage bangles'),
('GLD-0004', 4, '18K', 'Ring', 6.400, 22200.00, 6, '2026-09-05', 142080.00, '18K solitaire mount ring'),
('GLD-0005', 5, '22K', 'Earring', 8.500, 27100.00, 6, '2026-10-18', 230350.00, 'Kandyan jhumka drop earrings'),
('GLD-0006', 6, '22K', 'Bracelet', 14.000, 27100.00, 6, '2026-11-11', 379400.00, 'Mens gold link bracelet'),
('GLD-0007', 7, '24K', 'Ring', 5.000, 29500.00, 5, '2026-12-01', 147500.00, '24K sovereign band ring');

INSERT INTO payment_plans (plan_code, customer_id, gold_id, monthly_payment_amount, number_of_months, start_date, end_date, total_payable_amount, paid_amount, remaining_balance, payment_status, created_by) VALUES
('PLN-0001', 1, 1, 70395.00, 10, '2026-06-15', '2027-04-15', 703950.00, 422370.00, 281580.00, 'ACTIVE', 1),
('PLN-0002', 2, 2, 82833.33, 6, '2026-06-01', '2026-11-30', 497000.00, 331333.32, 165666.68, 'OVERDUE', 2),
('PLN-0003', 3, 3, 105015.00, 5, '2026-07-12', '2026-12-12', 525075.00, 525075.00, 0.00, 'COMPLETED', 2),
('PLN-0004', 4, 4, 28680.00, 6, '2026-09-05', '2027-03-05', 172080.00, 86040.00, 86040.00, 'ACTIVE', 1),
('PLN-0005', 5, 5, 41225.00, 6, '2026-10-18', '2027-04-18', 247350.00, 82450.00, 164900.00, 'ACTIVE', 3),
('PLN-0006', 6, 6, 67150.00, 6, '2026-11-11', '2027-05-11', 402900.00, 67150.00, 335750.00, 'ACTIVE', 2),
('PLN-0007', 7, 7, 32300.00, 5, '2026-12-01', '2027-05-01', 161500.00, 32300.00, 129200.00, 'ACTIVE', 1);

INSERT INTO transactions (receipt_number, customer_id, payment_plan_id, payment_date, amount, payment_method, reference_number, remarks, recorded_by) VALUES
('RCP-2026-0001', 1, 1, '2026-06-15', 140790.00, 'BANK_TRANSFER', 'BOC-9981201', 'Initial 2 installments', 1),
('RCP-2026-0002', 2, 2, '2026-07-08', 165666.66, 'CASH', 'CASH-0708', 'Months 1-2 payment', 2),
('RCP-2026-0003', 3, 3, '2026-07-12', 210030.00, 'CARD', 'VISA-4412', 'Advance 2 months', 2),
('RCP-2026-0004', 1, 1, '2026-08-16', 140790.00, 'BANK_TRANSFER', 'BOC-9984410', 'Installments 3-4', 1),
('RCP-2026-0005', 3, 3, '2026-09-12', 210030.00, 'CASH', 'CASH-0912', 'Installments 3-4', 2),
('RCP-2026-0006', 4, 4, '2026-09-05', 57360.00, 'ONLINE', 'PAY-77312', 'Months 1-2', 1),
('RCP-2026-0007', 2, 2, '2026-10-10', 165666.66, 'CHEQUE', 'CHQ-550192', 'Months 3-4', 2),
('RCP-2026-0008', 5, 5, '2026-10-18', 82450.00, 'CASH', 'CASH-1018', 'Months 1-2', 3),
('RCP-2026-0009', 3, 3, '2026-11-12', 105015.00, 'BANK_TRANSFER', 'HNB-22190', 'Final settlement', 1),
('RCP-2026-0010', 1, 1, '2026-11-15', 140790.00, 'CARD', 'MC-8812', 'Installments 5-6', 2),
('RCP-2026-0011', 4, 4, '2026-11-20', 28680.00, 'ONLINE', 'PAY-88401', 'Month 3 installment', 1),
('RCP-2026-0012', 6, 6, '2026-11-11', 67150.00, 'CASH', 'CASH-1111', 'Month 1 installment', 2),
('RCP-2026-0013', 7, 7, '2026-12-01', 32300.00, 'CARD', 'VISA-9001', 'Month 1 installment', 1);
