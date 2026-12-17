
-- HOSPITAL PATIENT MANAGEMENT SYSTEM
-- Phase 3: Database, tables and sample data
-- Run this section first. Then run the Phase 4 section below.

CREATE DATABASE IF NOT EXISTS HospitalPatientManagement;
USE HospitalPatientManagement;

CREATE TABLE Patient (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Gender ENUM('Male','Female','Other') NOT NULL,
    DOB DATE NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Street VARCHAR(120) NULL,
    City VARCHAR(80) NULL,
    State VARCHAR(80) NULL,
    Pincode VARCHAR(10) NULL
);

CREATE TABLE Department (
    Department_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Location_Block VARCHAR(80) NOT NULL
);

CREATE TABLE Doctor (
    Doctor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    License_No VARCHAR(50) NOT NULL UNIQUE,
    Department_ID INT NOT NULL,
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Appointment (
    Appointment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Slot_Time TIME NOT NULL,
    Status ENUM('Scheduled','Completed','Cancelled','No_Show')
        NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CONSTRAINT uq_doctor_slot
        UNIQUE (Doctor_ID, Appointment_Date, Slot_Time)
);

CREATE TABLE Medical_Record (
    Record_ID INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Diagnosis TEXT NOT NULL,
    Notes TEXT NULL,
    Record_Date DATETIME NOT NULL,
    CONSTRAINT fk_record_appointment
        FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);

CREATE TABLE Prescription (
    Prescription_ID INT AUTO_INCREMENT PRIMARY KEY,
    Record_ID INT NOT NULL UNIQUE,
    Issue_Date DATE NOT NULL,
    Doctor_Notes TEXT NULL,
    CONSTRAINT fk_prescription_record
        FOREIGN KEY (Record_ID) REFERENCES Medical_Record(Record_ID)
);

CREATE TABLE Prescription_Detail (
    Detail_ID INT AUTO_INCREMENT PRIMARY KEY,
    Prescription_ID INT NOT NULL,
    Medicine_Name VARCHAR(120) NOT NULL,
    Dosage DECIMAL(8,2) NOT NULL,
    Duration VARCHAR(50) NOT NULL,
    CONSTRAINT fk_detail_prescription
        FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID)
        ON DELETE CASCADE,
    CONSTRAINT chk_dosage CHECK (Dosage > 0)
);


CREATE TABLE Invoice (
    Invoice_ID INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Total_Amount DECIMAL(10,2) NOT NULL,
    Invoice_Date DATE NOT NULL,
    Payment_Status ENUM('Unpaid','Partially_Paid','Paid')
        NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT fk_invoice_appointment
        FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID),
    CONSTRAINT chk_total_amount CHECK (Total_Amount > 0)
);

CREATE TABLE Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Invoice_ID INT NOT NULL,
    Paid_Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(40) NOT NULL,
    Transaction_Date DATETIME NOT NULL,
    CONSTRAINT fk_payment_invoice
        FOREIGN KEY (Invoice_ID) REFERENCES Invoice(Invoice_ID),
    CONSTRAINT chk_paid_amount CHECK (Paid_Amount > 0),
    CONSTRAINT chk_payment_method
        CHECK (Payment_Method IN ('Cash','Card','UPI','Net_Banking'))
);

CREATE TABLE Emergency_Contact (
    Contact_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Contact_Name VARCHAR(100) NOT NULL,
    Relationship VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    CONSTRAINT fk_contact_patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
        ON DELETE CASCADE
);


INSERT INTO Patient
(Patient_ID, Name, Gender, DOB, Phone, Street, City, State, Pincode) VALUES
(1, 'Gurpreet Singh', 'Male', '1985-04-12', '9876500101', '12 Model Town', 'Bathinda', 'Punjab', '151001'),
(2, 'Manpreet Kaur', 'Female', '1992-09-30', '9876500102', '45 Sector 17', 'Chandigarh', 'Chandigarh', '160017'),
(3, 'Aarav Sharma', 'Male', '2018-06-15', '9876500103', '7 Civil Lines', 'Ludhiana', 'Punjab', '141001'),
(4, 'Simran Dhillon', 'Female', '1978-01-22', '9876500104', '88 Green Avenue', 'Amritsar', 'Punjab', '143001'),
(5, 'Harjot Gill', 'Male', '1969-11-05', '9876500105', NULL, NULL, NULL, NULL);

INSERT INTO Department (Department_ID, Department_Name, Location_Block) VALUES
(1, 'Cardiology', 'Block A'),
(2, 'General Medicine', 'Block B'),
(3, 'Pediatrics', 'Block C'),
(4, 'Orthopedics', 'Block D');

INSERT INTO Doctor
(Doctor_ID, Name, Specialization, Phone, License_No, Department_ID) VALUES
(1, 'Dr. Harpreet Singh', 'Cardiologist', '9815000101', 'PB-MC-10234', 1),
(2, 'Dr. Anjali Mehra', 'General Physician', '9815000102', 'PB-MC-20456', 2),
(3, 'Dr. Rajesh Kumar', 'Pediatrician', '9815000103', 'PB-MC-30567', 3),
(4, 'Dr. Simran Kaur', 'Orthopedic Surgeon', '9815000104', 'PB-MC-40678', 4);

INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status) VALUES
(1, 1, 1, '2026-10-20', '10:00:00', 'Completed'),
(2, 2, 2, '2026-10-22', '11:30:00', 'Completed'),
(3, 3, 3, '2026-10-25', '09:30:00', 'Completed'),
(4, 1, 4, '2026-11-03', '14:00:00', 'Completed'),
(5, 4, 2, '2026-11-05', '12:00:00', 'Completed'),
(6, 5, 1, '2026-11-10', '10:30:00', 'Cancelled'),
(7, 2, 2, '2026-11-20', '11:30:00', 'Scheduled');

INSERT INTO Medical_Record
(Record_ID, Appointment_ID, Diagnosis, Notes, Record_Date) VALUES
(1, 1, 'Stage 1 hypertension', 'Low-salt diet advised; review in 4 weeks', '2026-10-20 10:30:00'),
(2, 2, 'Viral fever', 'Rest and fluids advised', '2026-10-22 12:00:00'),
(3, 3, 'Acute tonsillitis', 'Warm saline gargles', '2026-10-25 10:00:00'),
(4, 4, 'Lumbar muscle strain', 'Avoid heavy lifting for two weeks', '2026-11-03 14:30:00'),
(5, 5, 'Routine health check, no abnormality', NULL, '2026-11-05 12:20:00');

INSERT INTO Prescription (Prescription_ID, Record_ID, Issue_Date, Doctor_Notes) VALUES
(1, 1, '2026-10-20', 'Take in the morning after food'),
(2, 2, '2026-10-22', 'Return if fever lasts beyond 3 days'),
(3, 3, '2026-10-25', 'Complete the full course'),
(4, 4, '2026-11-03', NULL);

INSERT INTO Prescription_Detail
(Detail_ID, Prescription_ID, Medicine_Name, Dosage, Duration) VALUES
(1, 1, 'Amlodipine', 5.00, '30 days'),
(2, 1, 'Telmisartan', 40.00, '30 days'),
(3, 2, 'Paracetamol', 500.00, '5 days'),
(4, 2, 'Cetirizine', 10.00, '5 days'),
(5, 3, 'Amoxicillin', 250.00, '7 days'),
(6, 3, 'Paracetamol', 250.00, '3 days'),
(7, 4, 'Diclofenac', 50.00, '5 days');

INSERT INTO Invoice
(Invoice_ID, Appointment_ID, Total_Amount, Invoice_Date, Payment_Status) VALUES
(1, 1, 800.00, '2026-10-20', 'Paid'),
(2, 2, 600.00, '2026-10-22', 'Paid'),
(3, 3, 700.00, '2026-10-25', 'Partially_Paid'),
(4, 4, 1500.00, '2026-11-03', 'Paid'),
(5, 5, 500.00, '2026-11-05', 'Unpaid'),
(6, 7, 600.00, '2026-11-17', 'Unpaid');

INSERT INTO Payment
(Payment_ID, Invoice_ID, Paid_Amount, Payment_Method, Transaction_Date) VALUES
(1, 1, 800.00, 'UPI', '2026-10-20 10:45:00'),
(2, 2, 600.00, 'Cash', '2026-10-22 12:15:00'),
(3, 3, 300.00, 'Card', '2026-10-25 10:15:00'),
(4, 4, 1000.00, 'UPI', '2026-11-03 14:45:00'),
(5, 4, 500.00, 'Cash', '2026-11-03 14:50:00');

INSERT INTO Emergency_Contact
(Contact_ID, Patient_ID, Contact_Name, Relationship, Phone) VALUES
(1, 1, 'Jaspreet Kaur', 'Spouse', '9876511111'),
(2, 1, 'Balwinder Singh', 'Brother', '9876522222'),
(3, 2, 'Kuldeep Kaur', 'Mother', '9876533333'),
(4, 3, 'Rohit Sharma', 'Father', '9876544444'),
(5, 4, 'Davinder Dhillon', 'Husband', '9876555555'),
(6, 5, 'Mandeep Gill', 'Son', '9876566666');

SHOW TABLES;

SELECT 'Patient' AS Table_Name, COUNT(*) AS Total_Rows FROM Patient
UNION ALL SELECT 'Department', COUNT(*) FROM Department
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Medical_Record', COUNT(*) FROM Medical_Record
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Prescription_Detail', COUNT(*) FROM Prescription_Detail
UNION ALL SELECT 'Invoice', COUNT(*) FROM Invoice
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment
UNION ALL SELECT 'Emergency_Contact', COUNT(*) FROM Emergency_Contact;


USE HospitalPatientManagement;

-- =====================================================
-- PHASE 4: APPLIED STORED PROGRAMS IN MYSQL
-- =====================================================
-- 1. CURSOR PROCEDURE: PATIENT APPOINTMENT REPORT

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `cursor_patient_appointment_report`(
    IN p_patient_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_doctor VARCHAR(100);
    DECLARE v_department VARCHAR(100);
    DECLARE v_date DATE;
    DECLARE v_time TIME;
    DECLARE v_status VARCHAR(20);

    DECLARE cur CURSOR FOR
        SELECT
            a.Appointment_ID,
            d.Name,
            dp.Department_Name,
            a.Appointment_Date,
            a.Slot_Time,
            a.Status
        FROM Appointment a
        JOIN Doctor d
            ON d.Doctor_ID = a.Doctor_ID
        JOIN Department dp
            ON dp.Department_ID = d.Department_ID
        WHERE a.Patient_ID = p_patient_id
        ORDER BY a.Appointment_Date, a.Slot_Time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_appt_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_appt_report;

    CREATE TEMPORARY TABLE tmp_appt_report (
        Appointment_ID INT,
        Doctor_Name VARCHAR(100),
        Department_Name VARCHAR(100),
        Appointment_Date DATE,
        Slot_Time TIME,
        Status VARCHAR(20)
    );

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO
            v_id, v_doctor, v_department,
            v_date, v_time, v_status;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO tmp_appt_report
        VALUES (
            v_id, v_doctor, v_department,
            v_date, v_time, v_status
        );
    END LOOP;

    CLOSE cur;

    SELECT * FROM tmp_appt_report;

    DROP TEMPORARY TABLE tmp_appt_report;
END$$

DELIMITER ;


-- 2. CURSOR PROCEDURE: OUTSTANDING INVOICE REPORT

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `cursor_outstanding_invoice_report`(
    IN p_min_balance DECIMAL(10,2)
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_patient VARCHAR(100);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);

    DECLARE cur CURSOR FOR
        SELECT
            i.Invoice_ID,
            p.Name,
            i.Total_Amount,
            COALESCE(SUM(pay.Paid_Amount), 0),
            i.Total_Amount - COALESCE(SUM(pay.Paid_Amount), 0)
        FROM Invoice i
        JOIN Appointment a
            ON a.Appointment_ID = i.Appointment_ID
        JOIN Patient p
            ON p.Patient_ID = a.Patient_ID
        LEFT JOIN Payment pay
            ON pay.Invoice_ID = i.Invoice_ID
        GROUP BY
            i.Invoice_ID, p.Name, i.Total_Amount
        HAVING
            i.Total_Amount - COALESCE(SUM(pay.Paid_Amount), 0) > p_min_balance;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_invoice_report;

    CREATE TEMPORARY TABLE tmp_invoice_report (
        Invoice_ID INT,
        Patient_Name VARCHAR(100),
        Total_Amount DECIMAL(10,2),
        Amount_Paid DECIMAL(10,2),
        Balance DECIMAL(10,2)
    );

    OPEN cur;

    invoice_loop: LOOP
        FETCH cur INTO
            v_id, v_patient, v_total, v_paid, v_balance;

        IF v_done = 1 THEN
            LEAVE invoice_loop;
        END IF;

        INSERT INTO tmp_invoice_report
        VALUES (v_id, v_patient, v_total, v_paid, v_balance);
    END LOOP;

    CLOSE cur;

    SELECT *
    FROM tmp_invoice_report
    ORDER BY Balance DESC;

    DROP TEMPORARY TABLE tmp_invoice_report;
END$$

DELIMITER ;


-- 3. STORED PROCEDURE: REGISTER APPOINTMENT

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_register_appointment`(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_date DATE,
    IN p_time TIME,
    OUT p_appointment_id INT,
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_appointment_id = NULL;
        SET p_message = 'Appointment could not be registered.';
    END;

    SET p_appointment_id = NULL;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM Patient
    WHERE Patient_ID = p_patient_id;

    IF v_count = 0 THEN
        ROLLBACK;
        SET p_message = 'Patient does not exist.';

    ELSE
        SELECT COUNT(*) INTO v_count
        FROM Doctor
        WHERE Doctor_ID = p_doctor_id;

        IF v_count = 0 THEN
            ROLLBACK;
            SET p_message = 'Doctor does not exist.';

        ELSE
            SELECT COUNT(*) INTO v_count
            FROM Appointment
            WHERE Doctor_ID = p_doctor_id
              AND Appointment_Date = p_date
              AND Slot_Time = p_time
              AND Status <> 'Cancelled';

            IF v_count > 0 THEN
                ROLLBACK;
                SET p_message = 'Doctor already booked in this slot.';

            ELSE
                INSERT INTO Appointment
                    (Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status)
                VALUES
                    (p_patient_id, p_doctor_id, p_date, p_time, 'Scheduled');

                SET p_appointment_id = LAST_INSERT_ID();

                COMMIT;

                SET p_message = 'Appointment registered successfully.';
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;


-- 4. STORED PROCEDURE: RECORD PAYMENT

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_record_payment`(
    IN p_invoice_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_method VARCHAR(40),
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Payment failed. Check invoice, amount and method.';
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM Invoice
    WHERE Invoice_ID = p_invoice_id;

    IF v_count = 0 THEN
        ROLLBACK;
        SET p_message = 'Invoice does not exist.';

    ELSEIF p_amount IS NULL OR p_amount <= 0 THEN
        ROLLBACK;
        SET p_message = 'Payment must be greater than zero.';

    ELSE
        INSERT INTO Payment
            (Invoice_ID, Paid_Amount, Payment_Method, Transaction_Date)
        VALUES
            (p_invoice_id, p_amount, p_method, NOW());

        COMMIT;

        SET p_message = 'Payment recorded successfully.';
    END IF;
END$$

DELIMITER ;


-- 5. FUNCTION: INVOICE BALANCE

DELIMITER $$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_invoice_balance`(
    p_invoice_id INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2) DEFAULT 0;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = 0;

    SELECT Total_Amount
    INTO v_total
    FROM Invoice
    WHERE Invoice_ID = p_invoice_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invoice ID does not exist.';
    END IF;

    SELECT COALESCE(SUM(Paid_Amount), 0)
    INTO v_paid
    FROM Payment
    WHERE Invoice_ID = p_invoice_id;

    RETURN v_total - v_paid;
END$$

DELIMITER ;


-- 6. FUNCTION: PATIENT APPOINTMENT COUNT

DELIMITER $$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_patient_appointment_count`(
    p_patient_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_count
    FROM Appointment
    WHERE Patient_ID = p_patient_id;

    RETURN v_count;
END$$

DELIMITER ;


-- 7. TRIGGER: VALIDATE PAYMENT (BEFORE INSERT)

DELIMITER $$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_validate_payment`
BEFORE INSERT ON `payment`
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);

    IF NEW.Paid_Amount IS NULL OR NEW.Paid_Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero.';
    END IF;

    SELECT Total_Amount
    INTO v_total
    FROM Invoice
    WHERE Invoice_ID = NEW.Invoice_ID;

    SELECT COALESCE(SUM(Paid_Amount), 0)
    INTO v_paid
    FROM Payment
    WHERE Invoice_ID = NEW.Invoice_ID;

    IF v_paid + NEW.Paid_Amount > v_total THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds the invoice balance.';
    END IF;
END$$

DELIMITER ;


-- 8. TRIGGER: AFTER PAYMENT INSERT

DELIMITER $$

CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);

    SELECT Total_Amount
    INTO v_total
    FROM Invoice
    WHERE Invoice_ID = NEW.Invoice_ID;

    SELECT COALESCE(SUM(Paid_Amount), 0.00)
    INTO v_paid
    FROM Payment
    WHERE Invoice_ID = NEW.Invoice_ID;

    UPDATE Invoice
    SET Payment_Status =
        CASE
            WHEN v_paid >= v_total THEN 'Paid'
            WHEN v_paid > 0 THEN 'Partially_Paid'
            ELSE 'Unpaid'
        END
    WHERE Invoice_ID = NEW.Invoice_ID;
END$$

DELIMITER ;


-- =====================================================
-- VERIFICATION COMMANDS

-- =====================================================
SHOW PROCEDURE STATUS
WHERE Db = 'HospitalPatientManagement';

SHOW FUNCTION STATUS
WHERE Db = 'HospitalPatientManagement';

SHOW TRIGGERS FROM HospitalPatientManagement;

SELECT fn_invoice_balance(3) AS Remaining_Balance;

SELECT fn_patient_appointment_count(1) AS Total_Appointments;



SHOW TRIGGERS
WHERE `Trigger` IN (
    'trg_validate_payment',
    'trg_after_payment_insert'
);

SHOW CREATE PROCEDURE cursor_patient_appointment_report;
SHOW CREATE PROCEDURE cursor_outstanding_invoice_report;
SHOW CREATE PROCEDURE sp_register_appointment;
SHOW CREATE PROCEDURE sp_record_payment;

SHOW CREATE TRIGGER trg_validate_payment;
SHOW CREATE TRIGGER trg_after_payment_insert;
