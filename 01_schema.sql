-- PowerGrid Naija: schema (MySQL 8.0)
-- Run this first, then import the 8 CSV files from /data in the order listed in the README.

CREATE DATABASE IF NOT EXISTS powergrid_naija;
USE powergrid_naija;

CREATE TABLE business_units (
  business_unit_id   VARCHAR(10) PRIMARY KEY,
  business_unit_name VARCHAR(50) NOT NULL,
  zone               VARCHAR(50) NOT NULL
);

CREATE TABLE feeders (
  feeder_id        VARCHAR(10) PRIMARY KEY,
  feeder_name      VARCHAR(60) NOT NULL,
  voltage_kv       INT NOT NULL,
  business_unit_id VARCHAR(10) NOT NULL,
  feeder_type      VARCHAR(20) NOT NULL,
  capacity_mw      DECIMAL(5,1),
  FOREIGN KEY (business_unit_id) REFERENCES business_units(business_unit_id)
);

CREATE TABLE customers (
  customer_id       VARCHAR(10) PRIMARY KEY,
  customer_type     VARCHAR(20) NOT NULL,
  meter_type        VARCHAR(20) NOT NULL,
  tariff_band       CHAR(1) NOT NULL,
  feeder_id         VARCHAR(10) NOT NULL,
  registration_date DATE NOT NULL,
  status            VARCHAR(10) NOT NULL,
  FOREIGN KEY (feeder_id) REFERENCES feeders(feeder_id)
);

CREATE TABLE energy_received (
  er_id               VARCHAR(10) PRIMARY KEY,
  feeder_id           VARCHAR(10) NOT NULL,
  received_month      DATE NOT NULL,
  energy_received_kwh INT NOT NULL,
  FOREIGN KEY (feeder_id) REFERENCES feeders(feeder_id)
);

CREATE TABLE billing (
  billing_id         VARCHAR(12) PRIMARY KEY,
  customer_id        VARCHAR(10) NOT NULL,
  billing_month      DATE NOT NULL,
  billing_type       VARCHAR(15) NOT NULL,
  energy_billed_kwh  DECIMAL(10,1) NOT NULL,
  tariff_ngn_per_kwh DECIMAL(6,2) NOT NULL,
  amount_billed_ngn  DECIMAL(14,2) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE payments (
  payment_id      VARCHAR(12) PRIMARY KEY,
  customer_id     VARCHAR(10) NOT NULL,
  payment_date    DATE NOT NULL,
  billing_month   DATE NOT NULL,
  amount_paid_ngn DECIMAL(14,2) NOT NULL,
  payment_channel VARCHAR(20) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE outages (
  outage_id          VARCHAR(10) PRIMARY KEY,
  feeder_id          VARCHAR(10) NOT NULL,
  outage_start       DATETIME NOT NULL,
  outage_end         DATETIME NOT NULL,
  duration_hours     DECIMAL(6,2) NOT NULL,
  cause              VARCHAR(30) NOT NULL,
  outage_type        VARCHAR(15) NOT NULL,
  customers_affected INT NOT NULL,
  FOREIGN KEY (feeder_id) REFERENCES feeders(feeder_id)
);

CREATE TABLE complaints (
  complaint_id    VARCHAR(10) PRIMARY KEY,
  customer_id     VARCHAR(10) NOT NULL,
  complaint_type  VARCHAR(30) NOT NULL,
  channel         VARCHAR(20) NOT NULL,
  date_logged     DATE NOT NULL,
  date_resolved   DATE NULL,
  resolution_days INT NULL,
  status          VARCHAR(15) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
