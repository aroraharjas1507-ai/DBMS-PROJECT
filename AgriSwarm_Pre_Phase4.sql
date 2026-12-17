-- AgriSwarm DBMS Project
DROP DATABASE IF EXISTS agriswarm;
CREATE DATABASE agriswarm;
USE agriswarm;

-- 1. Personnel
CREATE TABLE Fleet_Personnel (
    personnel_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'Field Operator',
    phone_number VARCHAR(15),
    join_date DATE,
    certification_level VARCHAR(30),
    account_status VARCHAR(10) NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_role CHECK (role IN ('Field Operator','Fleet Supervisor','Admin')),
    CONSTRAINT chk_acct CHECK (account_status IN ('Active','Suspended'))
);

-- 2. Farm fields
CREATE TABLE Farm_Field (
    field_id INT AUTO_INCREMENT PRIMARY KEY,
    field_name VARCHAR(80) NOT NULL,
    total_area_acres DECIMAL(8,2) NOT NULL,
    village VARCHAR(60),
    district VARCHAR(60),
    state VARCHAR(60),
    registered_date DATE,
    manager_id INT NOT NULL,
    CONSTRAINT chk_field_area CHECK (total_area_acres > 0),
    CONSTRAINT fk_field_mgr FOREIGN KEY (manager_id) REFERENCES Fleet_Personnel(personnel_id)
);

-- 3. Crop zones
CREATE TABLE Crop_Zone (
    crop_zone_id INT AUTO_INCREMENT PRIMARY KEY,
    zone_name VARCHAR(60),
    crop_type VARCHAR(50) NOT NULL,
    area_acres DECIMAL(8,2),
    field_id INT NOT NULL,
    CONSTRAINT chk_zone_area CHECK (area_acres > 0),
    CONSTRAINT fk_zone_field FOREIGN KEY (field_id) REFERENCES Farm_Field(field_id)
);

-- 4. Pests associated with crop zones
CREATE TABLE Crop_Zone_Pest (
    crop_zone_id INT NOT NULL,
    pest_type VARCHAR(50) NOT NULL,
    PRIMARY KEY (crop_zone_id, pest_type),
    CONSTRAINT fk_pest_zone FOREIGN KEY (crop_zone_id) REFERENCES Crop_Zone(crop_zone_id)
);

-- 5. Soil sensor nodes
CREATE TABLE Soil_Sensor_Node (
    sensor_node_id INT AUTO_INCREMENT PRIMARY KEY,
    sensor_type VARCHAR(20) NOT NULL,
    install_date DATE NOT NULL,
    node_status VARCHAR(10) NOT NULL DEFAULT 'Active',
    last_calibrated_date DATE,
    crop_zone_id INT NOT NULL,
    installed_by INT NOT NULL,
    CONSTRAINT chk_sensor_type CHECK (sensor_type IN ('Moisture','pH','NPK','Multi-parameter')),
    CONSTRAINT chk_node_status CHECK (node_status IN ('Active','Inactive','Faulty')),
    CONSTRAINT fk_node_zone FOREIGN KEY (crop_zone_id) REFERENCES Crop_Zone(crop_zone_id),
    CONSTRAINT fk_node_installer FOREIGN KEY (installed_by) REFERENCES Fleet_Personnel(personnel_id)
);

-- 6. Soil sensor readings
CREATE TABLE Soil_Sensor_Reading (
    sensor_node_id INT NOT NULL,
    reading_seq INT NOT NULL,
    reading_date DATETIME NOT NULL,
    moisture_pct DECIMAL(5,2),
    ph_level DECIMAL(4,2),
    nitrogen_ppm DECIMAL(7,2),
    temperature_c DECIMAL(5,2),
    PRIMARY KEY (sensor_node_id, reading_seq),
    CONSTRAINT chk_moist CHECK (moisture_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_ph CHECK (ph_level BETWEEN 0 AND 14),
    CONSTRAINT chk_nitro CHECK (nitrogen_ppm >= 0),
    CONSTRAINT fk_read_node FOREIGN KEY (sensor_node_id) REFERENCES Soil_Sensor_Node(sensor_node_id)
);

-- 7. Drone units
CREATE TABLE Drone_Unit (
    drone_id INT AUTO_INCREMENT PRIMARY KEY,
    drone_model VARCHAR(50),
    serial_number VARCHAR(40) NOT NULL UNIQUE,
    max_flight_time_min INT,
    current_battery_pct DECIMAL(5,2),
    drone_status VARCHAR(15) NOT NULL DEFAULT 'Idle',
    purchase_date DATE,
    CONSTRAINT chk_flight_time CHECK (max_flight_time_min > 0),
    CONSTRAINT chk_battery CHECK (current_battery_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_drone_status CHECK (drone_status IN ('Idle','In-Flight','Charging','Maintenance','Retired'))
);

-- 8. Payload tanks
CREATE TABLE Payload_Tank (
    tank_id INT AUTO_INCREMENT PRIMARY KEY,
    capacity_litres DECIMAL(7,2) NOT NULL,
    tank_type VARCHAR(10) NOT NULL,
    last_cleaned_date DATE,
    tank_condition VARCHAR(15) NOT NULL,
    drone_id INT NULL UNIQUE,
    CONSTRAINT chk_capacity CHECK (capacity_litres > 0),
    CONSTRAINT chk_tank_type CHECK (tank_type IN ('Liquid','Granular')),
    CONSTRAINT chk_tank_cond CHECK (tank_condition IN ('Good','Needs Repair')),
    CONSTRAINT fk_tank_drone FOREIGN KEY (drone_id) REFERENCES Drone_Unit(drone_id)
);

-- 9. Chemical inventory
CREATE TABLE Chemical_Inventory (
    chemical_batch_id INT AUTO_INCREMENT PRIMARY KEY,
    chemical_name VARCHAR(80) NOT NULL,
    chemical_type VARCHAR(15) NOT NULL,
    quantity_in_stock_litres DECIMAL(9,2) NOT NULL,
    stocked_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    supplier_name VARCHAR(80),
    CONSTRAINT chk_chem_type CHECK (chemical_type IN ('Pesticide','Fertiliser','Fungicide')),
    CONSTRAINT chk_qty CHECK (quantity_in_stock_litres >= 0),
    CONSTRAINT chk_expiry CHECK (expiry_date > stocked_date)
);

-- 10. Flight missions
CREATE TABLE Flight_Mission (
    mission_id INT AUTO_INCREMENT PRIMARY KEY,
    mission_type VARCHAR(10) NOT NULL,
    scheduled_date DATE NOT NULL,
    actual_start_time DATETIME NULL,
    actual_end_time DATETIME NULL,
    mission_status VARCHAR(12) NOT NULL DEFAULT 'Planned',
    planned_by INT NOT NULL,
    crop_zone_id INT NOT NULL,
    CONSTRAINT chk_mission_type CHECK (mission_type IN ('Spray','Monitor','Survey')),
    CONSTRAINT chk_mission_status CHECK (mission_status IN ('Planned','In Progress','Completed','Aborted')),
    CONSTRAINT chk_mission_times CHECK (actual_end_time IS NULL OR actual_start_time IS NULL OR actual_end_time >= actual_start_time),
    CONSTRAINT fk_mission_planner FOREIGN KEY (planned_by) REFERENCES Fleet_Personnel(personnel_id),
    CONSTRAINT fk_mission_zone FOREIGN KEY (crop_zone_id) REFERENCES Crop_Zone(crop_zone_id)
);

-- 11. Mission waypoint logs
CREATE TABLE Mission_Waypoint_Log (
    mission_id INT NOT NULL,
    waypoint_seq INT NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    altitude_m DECIMAL(7,2),
    waypoint_timestamp DATETIME NOT NULL,
    battery_pct_at_point DECIMAL(5,2),
    PRIMARY KEY (mission_id, waypoint_seq),
    CONSTRAINT chk_lat CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_lon CHECK (longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_wp_batt CHECK (battery_pct_at_point BETWEEN 0 AND 100),
    CONSTRAINT fk_wp_mission FOREIGN KEY (mission_id) REFERENCES Flight_Mission(mission_id)
);

-- 12. Docking stations
CREATE TABLE Docking_Station (
    station_id INT AUTO_INCREMENT PRIMARY KEY,
    station_name VARCHAR(60) NOT NULL,
    station_latitude DECIMAL(9,6),
    station_longitude DECIMAL(9,6),
    num_charging_slots INT NOT NULL,
    station_status VARCHAR(20) NOT NULL,
    overseen_by INT NOT NULL,
    CONSTRAINT chk_slots CHECK (num_charging_slots > 0),
    CONSTRAINT chk_station_status CHECK (station_status IN ('Operational','Under Maintenance')),
    CONSTRAINT fk_station_overseer FOREIGN KEY (overseen_by) REFERENCES Fleet_Personnel(personnel_id)
);

-- 13. Drone-to-mission swarm assignments
CREATE TABLE Swarm_Assignment (
    drone_id INT NOT NULL,
    mission_id INT NOT NULL,
    role_in_swarm VARCHAR(10) NOT NULL,
    battery_at_assignment_pct DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (drone_id, mission_id),
    CONSTRAINT chk_role_swarm CHECK (role_in_swarm IN ('Leader','Follower')),
    CONSTRAINT chk_assign_batt CHECK (battery_at_assignment_pct BETWEEN 0 AND 100),
    CONSTRAINT fk_swarm_drone FOREIGN KEY (drone_id) REFERENCES Drone_Unit(drone_id),
    CONSTRAINT fk_swarm_mission FOREIGN KEY (mission_id) REFERENCES Flight_Mission(mission_id)
);

-- 14. Chemical applications in fields
CREATE TABLE Field_Application_Record (
    mission_id INT NOT NULL,
    chemical_batch_id INT NOT NULL,
    dosage_per_acre_ml DECIMAL(8,2) NOT NULL,
    atmospheric_temp_c DECIMAL(4,1) NOT NULL,
    application_date DATE NOT NULL,
    PRIMARY KEY (mission_id, chemical_batch_id),
    CONSTRAINT chk_dosage CHECK (dosage_per_acre_ml > 0),
    CONSTRAINT fk_app_mission FOREIGN KEY (mission_id) REFERENCES Flight_Mission(mission_id),
    CONSTRAINT fk_app_chem FOREIGN KEY (chemical_batch_id) REFERENCES Chemical_Inventory(chemical_batch_id)
);

-- 15. Drone docking events
CREATE TABLE Docking_Event (
    drone_id INT NOT NULL,
    station_id INT NOT NULL,
    dock_date DATETIME NOT NULL,
    dock_duration_min INT NOT NULL,
    battery_swap_performed BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (drone_id, station_id, dock_date),
    CONSTRAINT chk_dock_dur CHECK (dock_duration_min >= 0),
    CONSTRAINT fk_dock_drone FOREIGN KEY (drone_id) REFERENCES Drone_Unit(drone_id),
    CONSTRAINT fk_dock_station FOREIGN KEY (station_id) REFERENCES Docking_Station(station_id)
);

-- SAMPLE DATA

INSERT INTO Fleet_Personnel (first_name, last_name, email, password_hash, role, phone_number, join_date, certification_level, account_status) VALUES
('Gurpreet','Singh','gurpreet.singh@agriswarm.in','$2b$10$hash01','Fleet Supervisor','9812300011','2024-03-10','Level 3','Active'),
('Anita','Devi','anita.devi@agriswarm.in','$2b$10$hash02','Field Operator','9812300022','2024-06-18','Level 2','Active'),
('Rohit','Malik','rohit.malik@agriswarm.in','$2b$10$hash03','Field Operator','9812300033','2025-01-05','Level 1','Active'),
('Sunita','Rathi','sunita.rathi@agriswarm.in','$2b$10$hash04','Admin','9812300044','2023-11-22','Level 3','Active');

INSERT INTO Farm_Field (field_name, total_area_acres, village, district, state, registered_date, manager_id) VALUES
('North Wheat Block',24.50,'Kheri Sadh','Rohtak','Haryana','2025-02-14',1),
('Canal Side Field',12.00,'Bohar','Rohtak','Haryana','2025-03-01',1),
('East Block',18.75,'Sunari','Jind','Haryana','2025-04-20',4);

INSERT INTO Crop_Zone (zone_name, crop_type, area_acres, field_id) VALUES
('Zone A','Wheat',10.00,1),
('Zone B','Wheat',14.50,1),
('Zone A','Mustard',12.00,2),
('Zone A','Paddy',9.25,3);

INSERT INTO Crop_Zone_Pest (crop_zone_id, pest_type) VALUES
(1,'Aphids'),(1,'Rust'),(2,'Aphids'),(3,'Whitefly'),(4,'Stem borer'),(4,'Leaf folder');

INSERT INTO Soil_Sensor_Node (sensor_type, install_date, node_status, last_calibrated_date, crop_zone_id, installed_by) VALUES
('Moisture','2025-05-02','Active','2026-08-10',1,2),
('Multi-parameter','2025-05-02','Active','2026-08-10',2,2),
('NPK','2025-06-15','Faulty','2026-02-01',3,3),
('pH','2025-07-01','Active','2026-09-01',4,3);

INSERT INTO Soil_Sensor_Reading (sensor_node_id, reading_seq, reading_date, moisture_pct, ph_level, nitrogen_ppm, temperature_c) VALUES
(1,1,'2026-10-01 06:00:00',31.50,NULL,NULL,22.40),
(1,2,'2026-10-02 06:00:00',29.80,NULL,NULL,21.90),
(2,1,'2026-10-01 06:05:00',34.20,6.80,41.00,22.10),
(3,1,'2026-10-01 06:10:00',NULL,NULL,38.50,23.00),
(4,1,'2026-10-01 06:15:00',NULL,7.10,NULL,24.30);

INSERT INTO Drone_Unit (drone_model, serial_number, max_flight_time_min, current_battery_pct, drone_status, purchase_date) VALUES
('AgriHawk X4','AH-X4-0001',32,88.00,'Idle','2025-01-12'),
('AgriHawk X4','AH-X4-0002',32,64.50,'Charging','2025-01-12'),
('SkySprayer S8','SS-S8-0101',45,92.00,'Idle','2025-08-30'),
('SkySprayer S8','SS-S8-0102',45,15.00,'Maintenance','2025-08-30');

INSERT INTO Payload_Tank (capacity_litres, tank_type, last_cleaned_date, tank_condition, drone_id) VALUES
(10.00,'Liquid','2026-09-20','Good',1),
(10.00,'Liquid','2026-09-20','Good',2),
(20.00,'Granular','2026-08-15','Good',3),
(20.00,'Liquid','2026-07-01','Needs Repair',NULL);

INSERT INTO Chemical_Inventory (chemical_name, chemical_type, quantity_in_stock_litres, stocked_date, expiry_date, supplier_name) VALUES
('Imidacloprid 17.8 SL','Pesticide',120.00,'2026-08-01','2028-08-01','Kisan Agro Traders'),
('Urea Solution','Fertiliser',300.00,'2026-09-10','2027-09-10','Haryana Agri Supply'),
('Mancozeb 75 WP','Fungicide',80.00,'2026-07-20','2027-07-20','Kisan Agro Traders'),
('Imidacloprid 17.8 SL','Pesticide',60.00,'2026-10-05','2028-10-05','Haryana Agri Supply');

INSERT INTO Flight_Mission (mission_type, scheduled_date, actual_start_time, actual_end_time, mission_status, planned_by, crop_zone_id) VALUES
('Spray','2026-10-05','2026-10-05 07:00:00','2026-10-05 07:42:00','Completed',1,1),
('Monitor','2026-10-08','2026-10-08 08:00:00','2026-10-08 08:25:00','Completed',2,2),
('Spray','2026-10-12','2026-10-12 06:30:00',NULL,'In Progress',1,3),
('Survey','2026-11-20',NULL,NULL,'Planned',2,4);

INSERT INTO Mission_Waypoint_Log (mission_id, waypoint_seq, latitude, longitude, altitude_m, waypoint_timestamp, battery_pct_at_point) VALUES
(1,1,28.894500,76.606600,15.00,'2026-10-05 07:01:00',88.00),
(1,2,28.894900,76.607100,15.00,'2026-10-05 07:10:00',74.50),
(1,3,28.895300,76.607700,15.00,'2026-10-05 07:25:00',58.00),
(2,1,28.893800,76.605200,40.00,'2026-10-08 08:02:00',92.00),
(3,1,28.910100,76.560300,12.00,'2026-10-12 06:31:00',90.00);

INSERT INTO Docking_Station (station_name, station_latitude, station_longitude, num_charging_slots, station_status, overseen_by) VALUES
('Main Shed Dock',28.894000,76.606000,4,'Operational',1),
('Canal Dock',28.910000,76.560000,2,'Operational',4);

INSERT INTO Swarm_Assignment (drone_id, mission_id, role_in_swarm, battery_at_assignment_pct) VALUES
(1,1,'Leader',88.00),
(3,1,'Follower',92.00),
(2,2,'Leader',70.00),
(3,3,'Leader',85.00),
(1,3,'Follower',80.00),
(1,4,'Leader',95.00);

INSERT INTO Field_Application_Record (mission_id, chemical_batch_id, dosage_per_acre_ml, atmospheric_temp_c, application_date) VALUES
(1,1,250.00,24.5,'2026-10-05'),
(1,2,500.00,24.5,'2026-10-05'),
(3,3,300.00,26.0,'2026-10-12');

INSERT INTO Docking_Event (drone_id, station_id, dock_date, dock_duration_min, battery_swap_performed) VALUES
(1,1,'2026-10-05 08:00:00',45,TRUE),
(1,1,'2026-10-12 09:15:00',30,FALSE),
(2,1,'2026-10-08 09:00:00',60,TRUE),
(3,2,'2026-10-12 08:00:00',40,FALSE);


SHOW TABLES;

SELECT 'Fleet_Personnel' AS table_name, COUNT(*) AS total_rows FROM Fleet_Personnel
UNION ALL SELECT 'Farm_Field', COUNT(*) FROM Farm_Field
UNION ALL SELECT 'Crop_Zone', COUNT(*) FROM Crop_Zone
UNION ALL SELECT 'Crop_Zone_Pest', COUNT(*) FROM Crop_Zone_Pest
UNION ALL SELECT 'Soil_Sensor_Node', COUNT(*) FROM Soil_Sensor_Node
UNION ALL SELECT 'Soil_Sensor_Reading', COUNT(*) FROM Soil_Sensor_Reading
UNION ALL SELECT 'Drone_Unit', COUNT(*) FROM Drone_Unit
UNION ALL SELECT 'Payload_Tank', COUNT(*) FROM Payload_Tank
UNION ALL SELECT 'Chemical_Inventory', COUNT(*) FROM Chemical_Inventory
UNION ALL SELECT 'Flight_Mission', COUNT(*) FROM Flight_Mission
UNION ALL SELECT 'Mission_Waypoint_Log', COUNT(*) FROM Mission_Waypoint_Log
UNION ALL SELECT 'Docking_Station', COUNT(*) FROM Docking_Station
UNION ALL SELECT 'Swarm_Assignment', COUNT(*) FROM Swarm_Assignment
UNION ALL SELECT 'Field_Application_Record', COUNT(*) FROM Field_Application_Record
UNION ALL SELECT 'Docking_Event', COUNT(*) FROM Docking_Event;
