CREATE DATABASE IF NOT EXISTS traffic_challan_db;
USE traffic_challan_db;

CREATE TABLE IF NOT EXISTS OWNER (
    owner_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255)
);
CREATE TABLE IF NOT EXISTS DRIVER (
    driver_id INT AUTO_INCREMENT PRIMARY KEY,
    driver_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255)
);
CREATE TABLE IF NOT EXISTS OFFICER (
    officer_id INT AUTO_INCREMENT PRIMARY KEY,
    officer_name VARCHAR(100) NOT NULL,
    badge_number VARCHAR(30) UNIQUE NOT NULL,
    rank_name VARCHAR(50)
);
CREATE TABLE IF NOT EXISTS VIOLATION_TYPE (
    violation_type_id INT AUTO_INCREMENT PRIMARY KEY,
    violation_name VARCHAR(100) UNIQUE NOT NULL,
    fine_amount DECIMAL(10,2) NOT NULL,
    description VARCHAR(255)
);
CREATE TABLE IF NOT EXISTS LOCATION (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    location_name VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL,
    hotspot_score INT DEFAULT 0
);
CREATE TABLE IF NOT EXISTS VEHICLE (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_number VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type VARCHAR(50),
    owner_id INT NOT NULL,
    FOREIGN KEY (owner_id) REFERENCES OWNER(owner_id)
);
CREATE TABLE IF NOT EXISTS LICENSE (
    license_id INT AUTO_INCREMENT PRIMARY KEY,
    license_number VARCHAR(30) UNIQUE NOT NULL,
    driver_id INT NOT NULL,
    issue_date DATE,
    expiry_date DATE,
    license_status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (driver_id) REFERENCES DRIVER(driver_id)
);
CREATE TABLE IF NOT EXISTS VIOLATION (
    violation_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    driver_id INT,
    violation_type_id INT NOT NULL,
    location_id INT NOT NULL,
    officer_id INT NOT NULL,
    violation_date DATETIME NOT NULL,
    description VARCHAR(255),
    status VARCHAR(30) DEFAULT 'UNPAID',
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id),
    FOREIGN KEY (driver_id) REFERENCES DRIVER(driver_id),
    FOREIGN KEY (violation_type_id) REFERENCES VIOLATION_TYPE(violation_type_id),
    FOREIGN KEY (location_id) REFERENCES LOCATION(location_id),
    FOREIGN KEY (officer_id) REFERENCES OFFICER(officer_id)
);
CREATE TABLE IF NOT EXISTS EVIDENCE (
    evidence_id INT AUTO_INCREMENT PRIMARY KEY,
    violation_id INT NOT NULL,
    evidence_type VARCHAR(50),
    file_reference VARCHAR(255),
    capture_time DATETIME,
    description VARCHAR(255),
    FOREIGN KEY (violation_id) REFERENCES VIOLATION(violation_id)
);
CREATE TABLE IF NOT EXISTS CHALLAN (
    challan_id INT AUTO_INCREMENT PRIMARY KEY,
    violation_id INT UNIQUE NOT NULL,
    challan_number VARCHAR(30) UNIQUE NOT NULL,
    issue_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    fine_amount DECIMAL(10,2) NOT NULL,
    challan_status VARCHAR(20) DEFAULT 'UNPAID',
    due_date DATE,
    FOREIGN KEY (violation_id) REFERENCES VIOLATION(violation_id)
);
CREATE TABLE IF NOT EXISTS PAYMENT (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    challan_id INT NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(30),
    transaction_reference VARCHAR(100) UNIQUE,
    FOREIGN KEY (challan_id) REFERENCES CHALLAN(challan_id)
);
CREATE TABLE IF NOT EXISTS APPEAL (
    appeal_id INT AUTO_INCREMENT PRIMARY KEY,
    challan_id INT NOT NULL,
    appeal_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    reason VARCHAR(255),
    appeal_status VARCHAR(30) DEFAULT 'PENDING',
    decision VARCHAR(255),
    FOREIGN KEY (challan_id) REFERENCES CHALLAN(challan_id)
);
