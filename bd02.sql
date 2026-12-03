CREATE DATABASE IF NOT EXISTS bd02_gym;
USE bd02_gym;

-- CLIENT table
CREATE TABLE CLIENT (
    client_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    registration_date DATE NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    CONSTRAINT pk_client PRIMARY KEY (client_id),
    CONSTRAINT uq_client_email UNIQUE (email)
);

-- EQUIPMENT table
CREATE TABLE EQUIPMENT (
    equipment_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    brand VARCHAR(60) NOT NULL,
    category VARCHAR(20) NOT NULL,
    availability BOOLEAN NOT NULL DEFAULT TRUE,
    quantity INT NOT NULL,
    CONSTRAINT pk_equipment PRIMARY KEY (equipment_id),
    CONSTRAINT chk_equipment_qty_positive CHECK (quantity > 0),
    CONSTRAINT chk_equipment_category CHECK (category IN ('Free Weight', 'Cardio', 'Strength'))
);

-- RENT table
CREATE TABLE RENT (
    rent_id INT AUTO_INCREMENT,
    client_id INT NOT NULL,
    equipment_id INT NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NULL,
    CONSTRAINT pk_rent PRIMARY KEY (rent_id),
    CONSTRAINT fk_rent_client FOREIGN KEY (client_id) REFERENCES CLIENT(client_id),
    CONSTRAINT fk_rent_equipment FOREIGN KEY (equipment_id) REFERENCES EQUIPMENT(equipment_id)
);

SHOW TABLES;
DESCRIBE CLIENT;
DESCRIBE EQUIPMENT;
DESCRIBE RENT;

ALTER TABLE EQUIPMENT
ADD COLUMN tier VARCHAR(15) NOT NULL DEFAULT 'Free',
ADD CONSTRAINT chk_equipment_tier CHECK (tier IN ('Free', 'Normal', 'Premium'));

ALTER TABLE EQUIPMENT
ADD CONSTRAINT chk_equipment_qty_min3 CHECK (quantity >= 3);

ALTER TABLE CLIENT
ADD CONSTRAINT chk_client_reg_date CHECK (registration_date > '2026-03-13');

ALTER TABLE RENT
ADD CONSTRAINT chk_rent_start_time CHECK (TIME(start_date) BETWEEN '06:00:00' AND '21:00:00');

ALTER TABLE EQUIPMENT
DROP CHECK chk_equipment_qty_positive;

ALTER TABLE CLIENT
DROP COLUMN phone_number;

ALTER TABLE EQUIPMENT
ADD CONSTRAINT uq_equipment_name UNIQUE (name);

ALTER TABLE RENT
MODIFY COLUMN rent_id INT NOT NULL,
DROP PRIMARY KEY,
ADD CONSTRAINT pk_rent_composite PRIMARY KEY (rent_id, client_id, equipment_id);

CREATE UNIQUE INDEX idx_rent_one_active_per_client
ON RENT ((IF(end_date IS NULL, client_id, NULL)));

RENAME TABLE CLIENT TO MEMBER;

DROP TABLE RENT;

CREATE USER 'asad'@'localhost' IDENTIFIED BY 'UserPass123';
GRANT SELECT, INSERT ON bd02_gym.EQUIPMENT TO 'asad'@'localhost';
FLUSH PRIVILEGES;

USE bd02_gym;
SHOW TABLES;
DESCRIBE MEMBER;
DESCRIBE EQUIPMENT;