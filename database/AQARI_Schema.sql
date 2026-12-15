-- =====================================================
-- AQARI Database Schema (MySQL 8.0+)
-- Converted from AQARI_ERD_and_Schema_v2_1.drawio
-- =====================================================

DROP DATABASE IF EXISTS aqari;
CREATE DATABASE aqari CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE aqari;

-- -----------------------------------------------------
-- Roles
-- -----------------------------------------------------
CREATE TABLE roles (
    role_id    INT AUTO_INCREMENT PRIMARY KEY,
    role_name  VARCHAR(50) NOT NULL UNIQUE
);

-- -----------------------------------------------------
-- Users
-- -----------------------------------------------------
CREATE TABLE users (
    user_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(150) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    is_active      BOOLEAN NOT NULL DEFAULT TRUE
);

-- Has Role  (Users M : N Roles)  -> partial on both sides
CREATE TABLE user_roles (
    user_id  INT NOT NULL,
    role_id  INT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
);

-- phone = multivalued attribute of Users
CREATE TABLE user_phones (
    user_id  INT NOT NULL,
    phone    VARCHAR(20) NOT NULL,
    PRIMARY KEY (user_id, phone),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Specializations of Users
-- Acts As / Works As / Sells As : 1:1, TOTAL on the sub-entity side
-- (user_id NOT NULL + UNIQUE)
-- -----------------------------------------------------
CREATE TABLE developers (
    developer_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL UNIQUE,
    company_name  VARCHAR(150) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE brokers (
    broker_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT NOT NULL UNIQUE,
    employee_code  VARCHAR(50) NOT NULL UNIQUE,
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE sellers (
    seller_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL UNIQUE,
    seller_type   VARCHAR(30) NOT NULL,
    display_name  VARCHAR(150) NOT NULL,
    iban          VARCHAR(34),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Locations
-- -----------------------------------------------------
CREATE TABLE locations (
    location_id  INT AUTO_INCREMENT PRIMARY KEY,
    governorate  VARCHAR(100) NOT NULL,
    city         VARCHAR(100) NOT NULL,
    district     VARCHAR(100)
);

-- -----------------------------------------------------
-- Projects
-- Develops   : Developers 1 : M Projects -> TOTAL on Projects (developer_id NOT NULL)
-- Project In : Locations  1 : M Projects -> TOTAL on Projects (location_id  NOT NULL)
-- -----------------------------------------------------
CREATE TABLE projects (
    project_id    INT AUTO_INCREMENT PRIMARY KEY,
    developer_id  INT NOT NULL,
    location_id   INT NOT NULL,
    name          VARCHAR(150) NOT NULL,
    description   TEXT,
    status        VARCHAR(30) NOT NULL,
    FOREIGN KEY (developer_id) REFERENCES developers(developer_id),
    FOREIGN KEY (location_id)  REFERENCES locations(location_id)
);

-- -----------------------------------------------------
-- Units
-- Contains   : Projects 1 : M Units -> PARTIAL (project_id NULL allowed)
-- Located In : Locations 1 : M Units -> TOTAL  (location_id NOT NULL)
-- Lists      : Sellers   1 : M Units -> TOTAL  (seller_id   NOT NULL)
-- price_per_sqm = derived attribute -> generated column
-- -----------------------------------------------------
CREATE TABLE units (
    unit_id        INT AUTO_INCREMENT PRIMARY KEY,
    project_id     INT NULL,
    location_id    INT NOT NULL,
    seller_id      INT NOT NULL,
    unit_type      VARCHAR(50) NOT NULL,
    area_sqm       DECIMAL(10,2) NOT NULL CHECK (area_sqm > 0),
    bedrooms       INT CHECK (bedrooms >= 0),
    listed_price   DECIMAL(15,2) NOT NULL CHECK (listed_price >= 0),
    status         VARCHAR(30) NOT NULL,
    price_per_sqm  DECIMAL(15,2) GENERATED ALWAYS AS (listed_price / area_sqm) STORED,
    FOREIGN KEY (project_id)  REFERENCES projects(project_id),
    FOREIGN KEY (location_id) REFERENCES locations(location_id),
    FOREIGN KEY (seller_id)   REFERENCES sellers(seller_id)
);

-- images = multivalued attribute of Units
CREATE TABLE unit_images (
    unit_id    INT NOT NULL,
    image_url  VARCHAR(500) NOT NULL,
    PRIMARY KEY (unit_id, image_url),
    FOREIGN KEY (unit_id) REFERENCES units(unit_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Payment_Plans = WEAK entity (owner: Units, identifying rel: Offers)
-- PK = (unit_id, plan_no)
-- -----------------------------------------------------
CREATE TABLE payment_plans (
    unit_id              INT NOT NULL,
    plan_no              INT NOT NULL,
    down_payment         DECIMAL(15,2) NOT NULL,
    monthly_installment  DECIMAL(15,2) NOT NULL,
    duration_months      INT NOT NULL CHECK (duration_months > 0),
    PRIMARY KEY (unit_id, plan_no),
    FOREIGN KEY (unit_id) REFERENCES units(unit_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Price_Predictions
-- Estimates : Units 1 : M Price_Predictions -> TOTAL on predictions
-- -----------------------------------------------------
CREATE TABLE price_predictions (
    prediction_id    INT AUTO_INCREMENT PRIMARY KEY,
    unit_id          INT NOT NULL,
    predicted_price  DECIMAL(15,2) NOT NULL,
    predicted_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (unit_id) REFERENCES units(unit_id) ON DELETE CASCADE
);

-- price_difference = derived attribute -> view
CREATE VIEW v_price_predictions AS
SELECT pp.*,
       (pp.predicted_price - u.listed_price) AS price_difference
FROM price_predictions pp
JOIN units u ON u.unit_id = pp.unit_id;

-- -----------------------------------------------------
-- Recommends (Users M : N Units) with attributes match_score, rank_no
-- -----------------------------------------------------
CREATE TABLE recommendations (
    user_id      INT NOT NULL,
    unit_id      INT NOT NULL,
    match_score  DECIMAL(5,2) NOT NULL,
    rank_no      INT NOT NULL,
    PRIMARY KEY (user_id, unit_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (unit_id) REFERENCES units(unit_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Purchase_Requests
-- Requested  : Units   1 : M -> TOTAL (unit_id   NOT NULL)
-- Sold By    : Sellers 1 : M -> TOTAL (seller_id NOT NULL)
-- Buys       : Users   1 : M -> TOTAL (buyer_id  NOT NULL)
-- Follows Up : Brokers 1 : M -> PARTIAL (broker_id NULL allowed)
-- -----------------------------------------------------
CREATE TABLE purchase_requests (
    request_id       INT AUTO_INCREMENT PRIMARY KEY,
    unit_id          INT NOT NULL,
    seller_id        INT NOT NULL,
    buyer_id         INT NOT NULL,
    broker_id        INT NULL,
    seller_capacity  VARCHAR(50) NOT NULL,
    listed_price     DECIMAL(15,2) NOT NULL,
    status           VARCHAR(30) NOT NULL,
    cancel_reason    VARCHAR(255),
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (unit_id)   REFERENCES units(unit_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id),
    FOREIGN KEY (buyer_id)  REFERENCES users(user_id),
    FOREIGN KEY (broker_id) REFERENCES brokers(broker_id)
);

-- Paid By : Purchase_Requests 1 : M Payments -> TOTAL on Payments
CREATE TABLE payments (
    payment_id       INT AUTO_INCREMENT PRIMARY KEY,
    request_id       INT NOT NULL,
    expected_amount  DECIMAL(15,2) NOT NULL,
    received_amount  DECIMAL(15,2),
    status           VARCHAR(30) NOT NULL,
    transfer_ref     VARCHAR(100),
    received_at      DATETIME,
    FOREIGN KEY (request_id) REFERENCES purchase_requests(request_id)
);

-- Charged : Purchase_Requests 1 : 1 Commissions -> TOTAL on Commissions
-- (request_id NOT NULL + UNIQUE)
CREATE TABLE commissions (
    commission_id  INT AUTO_INCREMENT PRIMARY KEY,
    request_id     INT NOT NULL UNIQUE,
    buyer_rate     DECIMAL(5,2) NOT NULL,
    buyer_amount   DECIMAL(15,2) NOT NULL,
    seller_rate    DECIMAL(5,2) NOT NULL,
    seller_amount  DECIMAL(15,2) NOT NULL,
    buyer_total    DECIMAL(15,2) NOT NULL,
    seller_net     DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (request_id) REFERENCES purchase_requests(request_id)
);

-- Paid Out : Purchase_Requests 1 : M Seller_Payouts -> TOTAL on Seller_Payouts
CREATE TABLE seller_payouts (
    payout_id     INT AUTO_INCREMENT PRIMARY KEY,
    request_id    INT NOT NULL,
    net_amount    DECIMAL(15,2) NOT NULL,
    status        VARCHAR(30) NOT NULL,
    transfer_ref  VARCHAR(100),
    completed_at  DATETIME,
    FOREIGN KEY (request_id) REFERENCES purchase_requests(request_id)
);
