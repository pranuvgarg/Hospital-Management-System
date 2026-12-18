/*
HOSPITAL MANAGEMENT SYSTEM - DBMS PROJECT PHASE 4
Student: Pranuv Garg | Roll No.: 2510993089 | Section: G9
Target: MySQL 8.0.16 or later

IMPORTANT:
1. This is a complete standalone script. It recreates the Phase 2/3 database,
   inserts sample data into all 15 tables, and creates the Phase 4 programs.
2. The first DROP DATABASE statement deletes an existing schema with the same
   name. Run only when you want a clean project database.
3. Run the complete file from top to bottom in MySQL Workbench.
*/

DROP DATABASE IF EXISTS hospital_management_system;
CREATE DATABASE hospital_management_system;
USE hospital_management_system;

-- =========================================================
-- PART A: DATABASE STRUCTURE (15 TABLES FROM PHASE 2/3)
-- =========================================================

CREATE TABLE Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100),
    contact_number VARCHAR(20),
    department_head_doctor_id INT NULL
) ENGINE=InnoDB;

CREATE TABLE Patient (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(20),
    blood_group VARCHAR(3),
    phone VARCHAR(20),
    email VARCHAR(254) UNIQUE,
    address_line VARCHAR(200),
    city VARCHAR(80),
    state VARCHAR(80),
    pin_code VARCHAR(10),
    registration_date DATE NOT NULL,
    CONSTRAINT chk_patient_gender
        CHECK (gender IS NULL OR gender IN ('Male','Female','Other','Prefer not to say')),
    CONSTRAINT chk_patient_blood_group
        CHECK (blood_group IS NULL OR blood_group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
) ENGINE=InnoDB;

CREATE TABLE Doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    doctor_name VARCHAR(120) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(254) UNIQUE,
    qualification VARCHAR(150),
    joining_date DATE,
    consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_doctor_fee CHECK (consultation_fee >= 0),
    CONSTRAINT chk_doctor_status CHECK (status IN ('Active','On Leave','Inactive')),
    CONSTRAINT fk_doctor_department FOREIGN KEY (department_id)
        REFERENCES Department(department_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

ALTER TABLE Department
    ADD CONSTRAINT fk_department_head
    FOREIGN KEY (department_head_doctor_id)
    REFERENCES Doctor(doctor_id)
    ON UPDATE CASCADE ON DELETE SET NULL;

CREATE TABLE Appointment (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    reason VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_appointment_status
        CHECK (status IN ('Scheduled','Completed','Cancelled','No-Show')),
    CONSTRAINT uq_doctor_appointment_slot
        UNIQUE (doctor_id, appointment_date, appointment_time),
    CONSTRAINT fk_appointment_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_doctor FOREIGN KEY (doctor_id)
        REFERENCES Doctor(doctor_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Admission (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    admission_date DATETIME NOT NULL,
    discharge_date DATETIME NULL,
    admission_type VARCHAR(50),
    diagnosis VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    discharge_summary TEXT,
    CONSTRAINT chk_admission_dates
        CHECK (discharge_date IS NULL OR discharge_date >= admission_date),
    CONSTRAINT chk_admission_status
        CHECK (status IN ('Active','Discharged','Cancelled')),
    CONSTRAINT fk_admission_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Room (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL UNIQUE,
    room_type VARCHAR(50),
    floor INT,
    daily_charge DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    availability_status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT chk_room_charge CHECK (daily_charge >= 0),
    CONSTRAINT chk_room_status
        CHECK (availability_status IN ('Available','Occupied','Reserved','Maintenance'))
) ENGINE=InnoDB;

CREATE TABLE Room_Allocation (
    allocation_id INT AUTO_INCREMENT PRIMARY KEY,
    admission_id INT NOT NULL,
    room_id INT NOT NULL,
    allocation_date DATETIME NOT NULL,
    release_date DATETIME NULL,
    CONSTRAINT chk_room_allocation_dates
        CHECK (release_date IS NULL OR release_date >= allocation_date),
    CONSTRAINT fk_allocation_admission FOREIGN KEY (admission_id)
        REFERENCES Admission(admission_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_allocation_room FOREIGN KEY (room_id)
        REFERENCES Room(room_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Medicine (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_name VARCHAR(150) NOT NULL,
    category VARCHAR(80),
    manufacturer VARCHAR(120),
    unit_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock_quantity INT NOT NULL DEFAULT 0,
    expiry_date DATE,
    CONSTRAINT chk_medicine_price CHECK (unit_price >= 0),
    CONSTRAINT chk_medicine_stock CHECK (stock_quantity >= 0)
) ENGINE=InnoDB;

CREATE TABLE Prescription (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    prescription_date DATE NOT NULL,
    instructions TEXT,
    diagnosis VARCHAR(255),
    duration VARCHAR(100),
    CONSTRAINT fk_prescription_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_prescription_doctor FOREIGN KEY (doctor_id)
        REFERENCES Doctor(doctor_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Prescription_Medicine (
    prescription_id INT NOT NULL,
    medicine_id INT NOT NULL,
    dosage VARCHAR(100) NOT NULL,
    frequency VARCHAR(100),
    duration VARCHAR(100),
    instructions VARCHAR(255),
    quantity INT NOT NULL,
    PRIMARY KEY (prescription_id, medicine_id),
    CONSTRAINT chk_prescription_medicine_quantity CHECK (quantity > 0),
    CONSTRAINT fk_pm_prescription FOREIGN KEY (prescription_id)
        REFERENCES Prescription(prescription_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pm_medicine FOREIGN KEY (medicine_id)
        REFERENCES Medicine(medicine_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Laboratory_Test (
    test_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    test_name VARCHAR(150) NOT NULL,
    test_type VARCHAR(100),
    test_date DATETIME NOT NULL,
    result TEXT,
    reference_range VARCHAR(150),
    test_status VARCHAR(20) NOT NULL DEFAULT 'Requested',
    test_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_lab_status
        CHECK (test_status IN ('Requested','In Progress','Completed','Cancelled')),
    CONSTRAINT chk_lab_cost CHECK (test_cost >= 0),
    CONSTRAINT chk_completed_test_result
        CHECK (test_status <> 'Completed' OR result IS NOT NULL),
    CONSTRAINT fk_lab_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Bill (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    bill_date DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    discount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    tax DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    net_amount DECIMAL(12,2)
        GENERATED ALWAYS AS (total_amount - discount + tax) STORED,
    bill_status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT chk_bill_total CHECK (total_amount >= 0),
    CONSTRAINT chk_bill_discount CHECK (discount >= 0 AND discount <= total_amount),
    CONSTRAINT chk_bill_tax CHECK (tax >= 0),
    CONSTRAINT chk_bill_net CHECK (net_amount >= 0),
    CONSTRAINT chk_bill_status
        CHECK (bill_status IN ('Unpaid','Partially Paid','Paid','Cancelled')),
    CONSTRAINT fk_bill_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    bill_id INT NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(12,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    transaction_reference VARCHAR(120) UNIQUE,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT chk_payment_amount CHECK (amount > 0),
    CONSTRAINT chk_payment_method
        CHECK (payment_method IN ('Cash','Card','UPI','Bank Transfer')),
    CONSTRAINT chk_payment_status
        CHECK (payment_status IN ('Successful','Pending','Failed','Refunded')),
    CONSTRAINT fk_payment_bill FOREIGN KEY (bill_id)
        REFERENCES Bill(bill_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Medical_Record (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    record_date DATETIME NOT NULL,
    symptoms TEXT,
    diagnosis TEXT,
    treatment TEXT,
    doctor_notes TEXT,
    follow_up_date DATE,
    CONSTRAINT fk_record_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_record_doctor FOREIGN KEY (doctor_id)
        REFERENCES Doctor(doctor_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Patient_Emergency_Contact (
    emergency_contact_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    contact_name VARCHAR(120) NOT NULL,
    relationship_to_patient VARCHAR(60),
    phone VARCHAR(20) NOT NULL,
    CONSTRAINT fk_emergency_contact_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- =========================================================
-- PART B: SAMPLE DATA FOR ALL 15 TABLES (PHASE 3 DATASET)
-- =========================================================

INSERT INTO Department
(department_id, department_name, location, contact_number)
VALUES
(1, 'Cardiology', 'First Floor', '9876543210'),
(2, 'Neurology', 'Second Floor', '9876543211');

INSERT INTO Patient
(patient_id, name, date_of_birth, gender, blood_group, phone, email,
 address_line, city, state, pin_code, registration_date)
VALUES
(101, 'Rahul Sharma', '2002-05-15', 'Male', 'B+', '9876500001',
 'rahul@gmail.com', 'Model Town', 'Patiala', 'Punjab', '147001', CURDATE()),
(102, 'Simran Kaur', '2001-08-20', 'Female', 'O+', '9876500002',
 'simran@gmail.com', 'Green Avenue', 'Patiala', 'Punjab', '147002', CURDATE());

INSERT INTO Doctor
(doctor_id, department_id, doctor_name, specialization, phone, email,
 qualification, joining_date, consultation_fee, status)
VALUES
(201, 1, 'Dr. Amit Verma', 'Cardiologist', '9876500011',
 'amit@gmail.com', 'MBBS, MD', '2020-01-10', 800, 'Active'),
(202, 2, 'Dr. Neha Gupta', 'Neurologist', '9876500012',
 'neha@gmail.com', 'MBBS, DM', '2021-03-15', 1000, 'Active');

UPDATE Department SET department_head_doctor_id = 201 WHERE department_id = 1;
UPDATE Department SET department_head_doctor_id = 202 WHERE department_id = 2;

INSERT INTO Appointment
(appointment_id, patient_id, doctor_id, appointment_date, appointment_time,
 reason, status, booking_date)
VALUES
(301, 101, 201, '2026-11-14', '10:00:00', 'Chest Pain', 'Scheduled', NOW()),
(302, 102, 202, '2026-11-14', '11:00:00', 'Headache', 'Scheduled', NOW()),
(303, 101, 202, '2026-11-15', '12:00:00', 'Regular Checkup', 'Scheduled', NOW());

INSERT INTO Admission
(admission_id, patient_id, admission_date, discharge_date, admission_type,
 diagnosis, status, discharge_summary)
VALUES
(401, 101, '2026-11-13 09:00:00', NULL, 'Emergency', 'Chest Pain', 'Active', NULL),
(402, 102, '2026-11-13 10:00:00', NULL, 'Planned', 'Migraine', 'Active', NULL);

INSERT INTO Room
(room_id, room_number, room_type, floor, daily_charge, availability_status)
VALUES
(501, '101', 'General', 1, 2000, 'Occupied'),
(502, '201', 'Private', 2, 3500, 'Occupied');

INSERT INTO Room_Allocation
(allocation_id, admission_id, room_id, allocation_date, release_date)
VALUES
(601, 401, 501, '2026-11-13 09:00:00', NULL),
(602, 402, 502, '2026-11-13 10:00:00', NULL);

INSERT INTO Medicine
(medicine_id, medicine_name, category, manufacturer, unit_price, stock_quantity, expiry_date)
VALUES
(701, 'Paracetamol', 'Pain Relief', 'ABC Pharma', 20, 100, '2027-12-31'),
(702, 'Vitamin B Complex', 'Vitamin', 'XYZ Pharma', 50, 80, '2027-10-31'),
(703, 'Ibuprofen', 'Pain Relief', 'Health Pharma', 30, 60, '2027-11-30');

INSERT INTO Prescription
(prescription_id, patient_id, doctor_id, prescription_date, instructions, diagnosis, duration)
VALUES
(801, 101, 201, '2026-11-13', 'Take medicines after food', 'Chest Pain', '5 Days'),
(802, 102, 202, '2026-11-13', 'Take medicines regularly', 'Migraine', '7 Days');

INSERT INTO Prescription_Medicine
(prescription_id, medicine_id, dosage, frequency, duration, instructions, quantity)
VALUES
(801, 701, '500 mg', 'Twice a day', '5 Days', 'After meals', 10),
(801, 702, '1 Tablet', 'Once a day', '5 Days', 'After breakfast', 5),
(802, 703, '200 mg', 'Twice a day', '7 Days', 'After meals', 14);

INSERT INTO Laboratory_Test
(test_id, patient_id, test_name, test_type, test_date, result,
 reference_range, test_status, test_cost)
VALUES
(1101, 101, 'Blood Test', 'Blood', '2026-11-13 11:00:00',
 'Normal', 'Normal Range', 'Completed', 500),
(1102, 102, 'MRI Scan', 'Imaging', '2026-11-13 12:00:00',
 'Under Observation', 'N/A', 'Completed', 2500);

INSERT INTO Bill
(bill_id, patient_id, bill_date, total_amount, discount, tax, bill_status)
VALUES
(901, 101, '2026-11-13', 5000, 500, 225, 'Partially Paid'),
(902, 102, '2026-11-13', 7000, 500, 315, 'Partially Paid');

INSERT INTO Payment
(payment_id, bill_id, payment_date, amount, payment_method, transaction_reference, payment_status)
VALUES
(1001, 901, NOW(), 3000, 'UPI', 'TXN-HMS-001', 'Successful'),
(1002, 902, NOW(), 4000, 'Cash', 'TXN-HMS-002', 'Successful');

INSERT INTO Medical_Record
(record_id, patient_id, doctor_id, record_date, symptoms, diagnosis,
 treatment, doctor_notes, follow_up_date)
VALUES
(1201, 101, 201, '2026-11-13 13:00:00', 'Chest Pain', 'Mild Cardiac Issue',
 'Medication and rest', 'Regular monitoring advised', '2026-11-20'),
(1202, 102, 202, '2026-11-13 14:00:00', 'Headache', 'Migraine',
 'Prescribed medicines', 'Avoid stress and take proper rest', '2026-11-21');

INSERT INTO Patient_Emergency_Contact
(emergency_contact_id, patient_id, contact_name, relationship_to_patient, phone)
VALUES
(1301, 101, 'Suresh Sharma', 'Father', '9876500101'),
(1302, 102, 'Gurpreet Kaur', 'Mother', '9876500102');

-- =========================================================
-- PART C: TRIGGER 1 AND TRIGGER 2
-- Existing Phase 2/3 payment validation rules are retained.
-- =========================================================

DELIMITER //

CREATE TRIGGER trg_payment_before_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_net DECIMAL(12,2);
    DECLARE v_paid DECIMAL(12,2);

    IF NEW.payment_status = 'Successful' THEN
        SELECT net_amount INTO v_net
        FROM Bill
        WHERE bill_id = NEW.bill_id;

        SELECT COALESCE(SUM(amount), 0) INTO v_paid
        FROM Payment
        WHERE bill_id = NEW.bill_id
          AND payment_status = 'Successful';

        IF v_paid + NEW.amount > v_net THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Payment exceeds outstanding bill amount';
        END IF;
    END IF;
END//

CREATE TRIGGER trg_payment_before_update
BEFORE UPDATE ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_net DECIMAL(12,2);
    DECLARE v_paid DECIMAL(12,2);

    IF NEW.payment_status = 'Successful' THEN
        SELECT net_amount INTO v_net
        FROM Bill
        WHERE bill_id = NEW.bill_id;

        SELECT COALESCE(SUM(amount), 0) INTO v_paid
        FROM Payment
        WHERE bill_id = NEW.bill_id
          AND payment_status = 'Successful'
          AND payment_id <> OLD.payment_id;

        IF v_paid + NEW.amount > v_net THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Payment exceeds outstanding bill amount';
        END IF;
    END IF;
END//

-- =========================================================
-- PART D: FUNCTION 1 - OUTSTANDING BILL AMOUNT
-- =========================================================

CREATE FUNCTION fn_outstanding_amount(p_bill_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_net DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_paid DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    SELECT net_amount INTO v_net
    FROM Bill
    WHERE bill_id = p_bill_id;

    IF v_found = 0 THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(amount), 0) INTO v_paid
    FROM Payment
    WHERE bill_id = p_bill_id
      AND payment_status = 'Successful';

    RETURN v_net - v_paid;
END//

-- =========================================================
-- PART E: FUNCTION 2 - PATIENT AGE
-- =========================================================

CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_dob DATE DEFAULT NULL;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    SELECT date_of_birth INTO v_dob
    FROM Patient
    WHERE patient_id = p_patient_id;

    IF v_found = 0 OR v_dob IS NULL THEN
        RETURN NULL;
    END IF;

    IF v_dob > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Date of birth cannot be in the future';
    END IF;

    RETURN TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
END//

-- =========================================================
-- PART F: STORED PROCEDURE 1 - DISCHARGE PATIENT
-- Updates Admission, Room_Allocation and Room in one transaction.
-- =========================================================

CREATE PROCEDURE sp_discharge_patient(
    IN p_admission_id INT,
    IN p_discharge_summary TEXT,
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_found INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Discharge failed. Transaction rolled back.';
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_found = 1;
    SELECT status INTO v_status
    FROM Admission
    WHERE admission_id = p_admission_id
    FOR UPDATE;

    IF v_found = 0 OR v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Admission ID does not exist';
    END IF;

    IF v_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only active admissions can be discharged';
    END IF;

    UPDATE Admission
    SET status = 'Discharged',
        discharge_date = NOW(),
        discharge_summary = p_discharge_summary
    WHERE admission_id = p_admission_id;

    UPDATE Room
    SET availability_status = 'Available'
    WHERE room_id IN (
        SELECT room_id
        FROM Room_Allocation
        WHERE admission_id = p_admission_id
          AND release_date IS NULL
    );

    UPDATE Room_Allocation
    SET release_date = NOW()
    WHERE admission_id = p_admission_id
      AND release_date IS NULL;

    COMMIT;
    SET p_result = 'Patient discharged and room released successfully.';
END//

-- =========================================================
-- PART G: STORED PROCEDURE 2 - PROCESS BILL PAYMENT
-- Payment trigger validates overpayment before insertion.
-- =========================================================

CREATE PROCEDURE sp_process_bill_payment(
    IN p_bill_id INT,
    IN p_amount DECIMAL(12,2),
    IN p_method VARCHAR(30),
    IN p_reference VARCHAR(120),
    OUT p_remaining DECIMAL(12,2)
)
BEGIN
    DECLARE v_net DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_paid DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_found INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_remaining = NULL;
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;

    IF p_method NOT IN ('Cash','Card','UPI','Bank Transfer') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid payment method';
    END IF;

    START TRANSACTION;

    SET v_found = 1;
    SELECT net_amount INTO v_net
    FROM Bill
    WHERE bill_id = p_bill_id
    FOR UPDATE;

    IF v_found = 0 OR v_net IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bill ID does not exist';
    END IF;

    INSERT INTO Payment
    (bill_id, amount, payment_method, transaction_reference, payment_status)
    VALUES
    (p_bill_id, p_amount, p_method, p_reference, 'Successful');

    SELECT COALESCE(SUM(amount), 0) INTO v_paid
    FROM Payment
    WHERE bill_id = p_bill_id
      AND payment_status = 'Successful';

    IF v_paid >= v_net THEN
        UPDATE Bill SET bill_status = 'Paid'
        WHERE bill_id = p_bill_id;
    ELSE
        UPDATE Bill SET bill_status = 'Partially Paid'
        WHERE bill_id = p_bill_id;
    END IF;

    SET p_remaining = v_net - v_paid;

    COMMIT;
END//

-- =========================================================
-- PART H: CURSOR PROGRAM 1 - PATIENT APPOINTMENT REPORT
-- =========================================================

CREATE PROCEDURE cursor_patient_appointment_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_patient_name VARCHAR(120);
    DECLARE v_doctor_name VARCHAR(120);
    DECLARE v_date DATE;
    DECLARE v_time TIME;
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_report TEXT DEFAULT '';

    DECLARE cur_appointments CURSOR FOR
        SELECT p.name, d.doctor_name, a.appointment_date,
               a.appointment_time, a.status
        FROM Appointment a
        JOIN Patient p ON p.patient_id = a.patient_id
        JOIN Doctor d ON d.doctor_id = a.doctor_id
        ORDER BY a.appointment_date, a.appointment_time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_appointments;

    read_loop: LOOP
        FETCH cur_appointments
        INTO v_patient_name, v_doctor_name, v_date, v_time, v_status;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_count = v_count + 1;
        SET v_report = CONCAT(
            v_report,
            IF(v_report = '', '', '\n'),
            v_count, '. ', v_patient_name,
            ' | ', v_doctor_name,
            ' | ', DATE_FORMAT(v_date, '%Y-%m-%d'),
            ' ', TIME_FORMAT(v_time, '%H:%i'),
            ' | ', v_status
        );
    END LOOP;

    CLOSE cur_appointments;

    SELECT v_count AS total_appointments,
           v_report AS appointment_report;
END//

-- =========================================================
-- PART I: CURSOR PROGRAM 2 - MEDICINE STOCK REPORT
-- Lists medicines at/below threshold or already expired.
-- =========================================================

CREATE PROCEDURE cursor_medicine_stock_report(IN p_threshold INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_name VARCHAR(150);
    DECLARE v_stock INT;
    DECLARE v_expiry DATE;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_report TEXT DEFAULT '';

    DECLARE cur_medicines CURSOR FOR
        SELECT medicine_name, stock_quantity, expiry_date
        FROM Medicine
        WHERE stock_quantity <= p_threshold
           OR (expiry_date IS NOT NULL AND expiry_date < CURDATE())
        ORDER BY medicine_name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_medicines;

    medicine_loop: LOOP
        FETCH cur_medicines INTO v_name, v_stock, v_expiry;

        IF v_done = 1 THEN
            LEAVE medicine_loop;
        END IF;

        SET v_count = v_count + 1;
        SET v_report = CONCAT(
            v_report,
            IF(v_report = '', '', '\n'),
            v_count, '. ', v_name,
            ' | Stock: ', v_stock,
            ' | Expiry: ', COALESCE(DATE_FORMAT(v_expiry, '%Y-%m-%d'), 'Not set')
        );
    END LOOP;

    CLOSE cur_medicines;

    SELECT v_count AS medicines_flagged,
           p_threshold AS stock_threshold,
           IF(v_count = 0, 'No low-stock or expired medicines found', v_report) AS stock_report;
END//

DELIMITER ;

-- =========================================================
-- PART J: VERIFICATION AND DEMONSTRATION COMMANDS
-- Run these separately after the full script has completed.
-- Do not rerun the DROP DATABASE section just to test a program.
-- =========================================================

SHOW TABLES;

SELECT 'Department' AS table_name, COUNT(*) AS total_records FROM Department
UNION ALL SELECT 'Patient', COUNT(*) FROM Patient
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Admission', COUNT(*) FROM Admission
UNION ALL SELECT 'Room', COUNT(*) FROM Room
UNION ALL SELECT 'Room_Allocation', COUNT(*) FROM Room_Allocation
UNION ALL SELECT 'Medicine', COUNT(*) FROM Medicine
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Prescription_Medicine', COUNT(*) FROM Prescription_Medicine
UNION ALL SELECT 'Laboratory_Test', COUNT(*) FROM Laboratory_Test
UNION ALL SELECT 'Bill', COUNT(*) FROM Bill
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment
UNION ALL SELECT 'Medical_Record', COUNT(*) FROM Medical_Record
UNION ALL SELECT 'Patient_Emergency_Contact', COUNT(*) FROM Patient_Emergency_Contact;

-- Cursor demonstrations:
CALL cursor_patient_appointment_report();
CALL cursor_medicine_stock_report(70);

-- Function demonstrations:
SELECT fn_outstanding_amount(901) AS outstanding_bill_901;
SELECT fn_patient_age(101) AS patient_101_age;

-- Procedure 1 demonstration:
SET @discharge_result = '';
CALL sp_discharge_patient(401, 'Patient stable and discharged after treatment', @discharge_result);
SELECT @discharge_result AS discharge_result;
SELECT admission_id, status, discharge_date FROM Admission WHERE admission_id = 401;
SELECT room_id, availability_status FROM Room WHERE room_id = 501;

-- Procedure 2 demonstration:
SET @remaining_amount = 0;
CALL sp_process_bill_payment(901, 500.00, 'UPI', 'TXN-HMS-PH4-901', @remaining_amount);
SELECT @remaining_amount AS remaining_amount;
SELECT bill_id, bill_status FROM Bill WHERE bill_id = 901;

-- Trigger demonstration (expected to raise SQLSTATE 45000):
-- Bill 901 has net_amount 4725 and already has successful payments of 3000.
-- This 2000 payment would exceed the remaining 1725, so the trigger rejects it.
-- Execute separately to see the error:
-- INSERT INTO Payment (bill_id, amount, payment_method, transaction_reference, payment_status)
-- VALUES (901, 2000, 'UPI', 'TXN-OVERPAY-TEST', 'Successful');

-- Trigger UPDATE demonstration (expected to raise SQLSTATE 45000):
-- First identify a pending/failed payment row, then change it to Successful
-- with an amount that would exceed its bill's outstanding amount.
-- Example (only if payment_id 1001 remains at 3000 and no extra payments):
-- UPDATE Payment SET amount = 5000 WHERE payment_id = 1001;
