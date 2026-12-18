CREATE DATABASE IF NOT EXISTS MediSync_Phase4_Demo;
USE MediSync_Phase4_Demo;

CREATE TABLE IF NOT EXISTS Patient (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Full_Name VARCHAR(100) NOT NULL,
    Password_Hash VARCHAR(255) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(20),
    Contact_Number VARCHAR(20) NOT NULL,
    Street VARCHAR(150) NOT NULL,
    City VARCHAR(80) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Registration_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS Specialty (
    Specialty_ID INT AUTO_INCREMENT PRIMARY KEY,
    Specialty_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(500)
);

CREATE TABLE IF NOT EXISTS Doctor (
    Doctor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Password_Hash VARCHAR(255) NOT NULL,
    Specialty_ID INT NOT NULL,
    Experience_Years SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    Consultation_Fee DECIMAL(10,2) NOT NULL,
    Availability_Status VARCHAR(20) NOT NULL DEFAULT 'available',
    CONSTRAINT FK_Doctor_Specialty
        FOREIGN KEY (Specialty_ID) REFERENCES Specialty(Specialty_ID),
    CONSTRAINT CHK_Doctor_Fee CHECK (Consultation_Fee > 0),
    CONSTRAINT CHK_Doctor_Availability
        CHECK (Availability_Status IN ('available','offline'))
);

CREATE TABLE IF NOT EXISTS Appointment (
    Appointment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Slot_Time TIME NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'confirmed',
    CONSTRAINT FK_Appointment_Patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT FK_Appointment_Doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CONSTRAINT CHK_Appointment_Status
        CHECK (Status IN ('confirmed','completed','cancelled')),
    CONSTRAINT UQ_Doctor_Slot
        UNIQUE (Doctor_ID, Appointment_Date, Slot_Time)
);
CREATE TABLE IF NOT EXISTS Consultation (
    Consultation_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_ID INT NULL UNIQUE,
    Mode VARCHAR(10) NOT NULL,
    Start_Time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    End_Time DATETIME NULL,
    Fee_Charged DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Consultation_Patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT FK_Consultation_Doctor
        FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CONSTRAINT FK_Consultation_Appointment
        FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID),
    CONSTRAINT CHK_Consultation_Mode
        CHECK (Mode IN ('video','voice','chat')),
    CONSTRAINT CHK_Consultation_Times
        CHECK (End_Time IS NULL OR End_Time >= Start_Time)
);

CREATE TABLE IF NOT EXISTS Prescription (
    Consultation_ID INT NOT NULL,
    Line_No SMALLINT UNSIGNED NOT NULL,
    Medicine_Name VARCHAR(150) NOT NULL,
    Dosage_Instructions VARCHAR(500) NOT NULL,
    PRIMARY KEY (Consultation_ID, Line_No),
    CONSTRAINT FK_Prescription_Consultation
        FOREIGN KEY (Consultation_ID)
        REFERENCES Consultation(Consultation_ID) ON DELETE CASCADE,
    CONSTRAINT CHK_Prescription_Line CHECK (Line_No >= 1)
);

CREATE TABLE IF NOT EXISTS Medicine (
    Medicine_ID INT AUTO_INCREMENT PRIMARY KEY,
    Medicine_Name VARCHAR(150) NOT NULL,
    Category VARCHAR(80) NOT NULL,
    Unit_Price DECIMAL(10,2) NOT NULL,
    CONSTRAINT CHK_Medicine_Price CHECK (Unit_Price > 0)
);

CREATE TABLE IF NOT EXISTS Medicine_Symptom_Tag (
    Medicine_ID INT NOT NULL,
    Symptom_Tag VARCHAR(100) NOT NULL,
    PRIMARY KEY (Medicine_ID, Symptom_Tag),
    CONSTRAINT FK_SymptomTag_Medicine
        FOREIGN KEY (Medicine_ID)
        REFERENCES Medicine(Medicine_ID) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS MedicineOrder (
    Order_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Order_Date_Time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Delivery_Status VARCHAR(30) NOT NULL DEFAULT 'placed',
    CONSTRAINT FK_Order_Patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT CHK_Order_Status
        CHECK (Delivery_Status IN ('placed','out_for_delivery','delivered'))
);

CREATE TABLE IF NOT EXISTS OrderItem (
    Order_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Quantity INT NOT NULL,
    Price_At_Order DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (Order_ID, Medicine_ID),
    CONSTRAINT FK_OrderItem_Order
        FOREIGN KEY (Order_ID)
        REFERENCES MedicineOrder(Order_ID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItem_Medicine
        FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID),
    CONSTRAINT CHK_OrderItem_Quantity CHECK (Quantity >= 1),
    CONSTRAINT CHK_OrderItem_Price CHECK (Price_At_Order > 0)
);

CREATE TABLE IF NOT EXISTS Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Consultation_ID INT NULL UNIQUE,
    Order_ID INT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Date_Time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Payment_Mode VARCHAR(30) NOT NULL,
    Payment_Status VARCHAR(20) NOT NULL DEFAULT 'pending',
    CONSTRAINT FK_Payment_Patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT FK_Payment_Consultation
        FOREIGN KEY (Consultation_ID) REFERENCES Consultation(Consultation_ID),
    CONSTRAINT FK_Payment_Order
        FOREIGN KEY (Order_ID) REFERENCES MedicineOrder(Order_ID),
    CONSTRAINT CHK_Payment_Status
        CHECK (Payment_Status IN ('pending','success','failed')),
    CONSTRAINT CHK_Payment_Amount CHECK (Amount >= 0),
    CONSTRAINT CHK_Payment_Target CHECK (
        (Consultation_ID IS NOT NULL AND Order_ID IS NULL) OR
        (Consultation_ID IS NULL AND Order_ID IS NOT NULL)
    )
);

CREATE TABLE IF NOT EXISTS Hospital (
    Hospital_ID INT AUTO_INCREMENT PRIMARY KEY,
    Hospital_Name VARCHAR(150) NOT NULL,
    Street VARCHAR(150) NOT NULL,
    City VARCHAR(80) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Total_Beds INT UNSIGNED NOT NULL,
    Available_Beds INT UNSIGNED NOT NULL,
    Emergency_Service_Available BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT CHK_Hospital_Beds CHECK (Available_Beds <= Total_Beds)
);
CREATE TABLE IF NOT EXISTS Hospital_Specialty (
    Hospital_ID INT NOT NULL,
    Specialty_ID INT NOT NULL,
    PRIMARY KEY (Hospital_ID, Specialty_ID),
    CONSTRAINT FK_HS_Hospital
        FOREIGN KEY (Hospital_ID)
        REFERENCES Hospital(Hospital_ID) ON DELETE CASCADE,
    CONSTRAINT FK_HS_Specialty
        FOREIGN KEY (Specialty_ID) REFERENCES Specialty(Specialty_ID)
);

CREATE TABLE IF NOT EXISTS SOSReport (
    SOS_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Hospital_ID INT NOT NULL,
    Severity_Level VARCHAR(20) NOT NULL,
    Description VARCHAR(1000),
    Report_Time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(30) NOT NULL DEFAULT 'reported',
    CONSTRAINT FK_SOS_Patient
        FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CONSTRAINT FK_SOS_Hospital
        FOREIGN KEY (Hospital_ID) REFERENCES Hospital(Hospital_ID),
    CONSTRAINT CHK_SOS_Severity
        CHECK (Severity_Level IN ('Minor','Serious','Critical'))
);

INSERT INTO Specialty (Specialty_ID, Specialty_Name, Description)
SELECT 1, 'Cardiologist', 'Heart and blood vessel problems'
WHERE NOT EXISTS (SELECT 1 FROM Specialty WHERE Specialty_ID = 1);
INSERT INTO Specialty (Specialty_ID, Specialty_Name, Description)
SELECT 2, 'Dermatologist', 'Skin, hair and nail problems'
WHERE NOT EXISTS (SELECT 1 FROM Specialty WHERE Specialty_ID = 2);
INSERT INTO Specialty (Specialty_ID, Specialty_Name, Description)
SELECT 3, 'General Physician', 'Common illnesses and general check-ups'
WHERE NOT EXISTS (SELECT 1 FROM Specialty WHERE Specialty_ID = 3);

INSERT INTO Patient
(Patient_ID, Username, Full_Name, Password_Hash, Date_of_Birth, Gender,
 Contact_Number, Street, City, Pincode)
SELECT 1, 'riya01', 'Riya Sharma', 'hash_riya_demo', '2003-05-14', 'Female',
       '9876500001', 'House 12, Model Town', 'Amritsar', '143001'
WHERE NOT EXISTS (SELECT 1 FROM Patient WHERE Patient_ID = 1);
INSERT INTO Patient
(Patient_ID, Username, Full_Name, Password_Hash, Date_of_Birth, Gender,
 Contact_Number, Street, City, Pincode)
SELECT 2, 'karan22', 'Karan Singh', 'hash_karan_demo', '1998-11-02', 'Male',
       '9876500002', '45 Sector 8', 'Ludhiana', '141001'
WHERE NOT EXISTS (SELECT 1 FROM Patient WHERE Patient_ID = 2);
INSERT INTO Patient
(Patient_ID, Username, Full_Name, Password_Hash, Date_of_Birth, Gender,
 Contact_Number, Street, City, Pincode)
SELECT 3, 'simran_k', 'Simran Kaur', 'hash_simran_demo', '2001-02-20', 'Female',
       '9876500003', '7 Lal Bagh Colony', 'Patiala', '147001'
WHERE NOT EXISTS (SELECT 1 FROM Patient WHERE Patient_ID = 3);

INSERT INTO Doctor
(Doctor_ID, Full_Name, Password_Hash, Specialty_ID, Experience_Years,
 Consultation_Fee, Availability_Status)
SELECT 1, 'Dr. Aman Verma', 'hash_aman_demo', 1, 8, 500.00, 'available'
WHERE NOT EXISTS (SELECT 1 FROM Doctor WHERE Doctor_ID = 1);
INSERT INTO Doctor
(Doctor_ID, Full_Name, Password_Hash, Specialty_ID, Experience_Years,
 Consultation_Fee, Availability_Status)
SELECT 2, 'Dr. Neha Kapoor', 'hash_neha_demo', 2, 5, 650.00, 'available'
WHERE NOT EXISTS (SELECT 1 FROM Doctor WHERE Doctor_ID = 2);
INSERT INTO Doctor
(Doctor_ID, Full_Name, Password_Hash, Specialty_ID, Experience_Years,
 Consultation_Fee, Availability_Status)
SELECT 3, 'Dr. Harpreet Gill', 'hash_harpreet_demo', 3, 12, 400.00, 'available'
WHERE NOT EXISTS (SELECT 1 FROM Doctor WHERE Doctor_ID = 3);

INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status)
SELECT 1, 1, 1, '2026-11-05', '11:00:00', 'completed'
WHERE NOT EXISTS (SELECT 1 FROM Appointment WHERE Appointment_ID = 1);
INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status)
SELECT 2, 2, 2, '2026-11-21', '15:00:00', 'confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Appointment WHERE Appointment_ID = 2);
INSERT INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status)
SELECT 3, 1, 1, '2026-11-20', '10:30:00', 'confirmed'
WHERE NOT EXISTS (SELECT 1 FROM Appointment WHERE Appointment_ID = 3);

INSERT INTO Consultation
(Consultation_ID, Patient_ID, Doctor_ID, Appointment_ID, Mode, Start_Time, End_Time, Fee_Charged)
SELECT 1, 1, 1, 1, 'video', '2026-11-05 11:00:00', '2026-11-05 11:20:00', 500.00
WHERE NOT EXISTS (SELECT 1 FROM Consultation WHERE Consultation_ID = 1);
INSERT INTO Consultation
(Consultation_ID, Patient_ID, Doctor_ID, Appointment_ID, Mode, Start_Time, End_Time, Fee_Charged)
SELECT 2, 3, 3, NULL, 'chat', '2026-11-08 18:10:00', '2026-11-08 18:25:00', 400.00
WHERE NOT EXISTS (SELECT 1 FROM Consultation WHERE Consultation_ID = 2);

INSERT INTO Prescription (Consultation_ID, Line_No, Medicine_Name, Dosage_Instructions)
SELECT 1, 1, 'Paracetamol 500mg', '1 tablet twice a day after food for 3 days'
WHERE NOT EXISTS (SELECT 1 FROM Prescription WHERE Consultation_ID = 1 AND Line_No = 1);
INSERT INTO Prescription (Consultation_ID, Line_No, Medicine_Name, Dosage_Instructions)
SELECT 1, 2, 'Cetirizine 10mg', '1 tablet at night for 5 days'
WHERE NOT EXISTS (SELECT 1 FROM Prescription WHERE Consultation_ID = 1 AND Line_No = 2);
INSERT INTO Prescription (Consultation_ID, Line_No, Medicine_Name, Dosage_Instructions)
SELECT 2, 1, 'ORS Powder', '1 sachet in 1 litre of water, sip through the day'
WHERE NOT EXISTS (SELECT 1 FROM Prescription WHERE Consultation_ID = 2 AND Line_No = 1);

INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Unit_Price)
SELECT 1, 'Paracetamol 500mg Tablet', 'Fever and Pain', 30.00
WHERE NOT EXISTS (SELECT 1 FROM Medicine WHERE Medicine_ID = 1);
INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Unit_Price)
SELECT 2, 'Cetirizine 10mg Tablet', 'Allergy', 25.00
WHERE NOT EXISTS (SELECT 1 FROM Medicine WHERE Medicine_ID = 2);
INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Unit_Price)
SELECT 3, 'ORS Powder Sachet', 'Hydration', 20.00
WHERE NOT EXISTS (SELECT 1 FROM Medicine WHERE Medicine_ID = 3);
INSERT INTO Medicine (Medicine_ID, Medicine_Name, Category, Unit_Price)
SELECT 4, 'Cough Syrup 100ml', 'Cough and Cold', 85.00
WHERE NOT EXISTS (SELECT 1 FROM Medicine WHERE Medicine_ID = 4);

INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 1, 'fever' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=1 AND Symptom_Tag='fever');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 1, 'pain' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=1 AND Symptom_Tag='pain');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 1, 'headache' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=1 AND Symptom_Tag='headache');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 2, 'allergy' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=2 AND Symptom_Tag='allergy');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 2, 'sneezing' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=2 AND Symptom_Tag='sneezing');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 3, 'dehydration' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=3 AND Symptom_Tag='dehydration');
INSERT INTO Medicine_Symptom_Tag (Medicine_ID, Symptom_Tag)
SELECT 4, 'cough' WHERE NOT EXISTS (SELECT 1 FROM Medicine_Symptom_Tag WHERE Medicine_ID=4 AND Symptom_Tag='cough');

INSERT INTO MedicineOrder (Order_ID, Patient_ID, Order_Date_Time, Delivery_Status)
SELECT 1, 1, '2026-11-05 14:00:00', 'delivered'
WHERE NOT EXISTS (SELECT 1 FROM MedicineOrder WHERE Order_ID = 1);
INSERT INTO MedicineOrder (Order_ID, Patient_ID, Order_Date_Time, Delivery_Status)
SELECT 2, 2, '2026-11-12 09:30:00', 'placed'
WHERE NOT EXISTS (SELECT 1 FROM MedicineOrder WHERE Order_ID = 2);

INSERT INTO OrderItem (Order_ID, Medicine_ID, Quantity, Price_At_Order)
SELECT 1, 1, 2, 30.00
WHERE NOT EXISTS (SELECT 1 FROM OrderItem WHERE Order_ID=1 AND Medicine_ID=1);
INSERT INTO OrderItem (Order_ID, Medicine_ID, Quantity, Price_At_Order)
SELECT 1, 2, 1, 25.00
WHERE NOT EXISTS (SELECT 1 FROM OrderItem WHERE Order_ID=1 AND Medicine_ID=2);
INSERT INTO OrderItem (Order_ID, Medicine_ID, Quantity, Price_At_Order)
SELECT 2, 4, 1, 85.00
WHERE NOT EXISTS (SELECT 1 FROM OrderItem WHERE Order_ID=2 AND Medicine_ID=4);
INSERT INTO OrderItem (Order_ID, Medicine_ID, Quantity, Price_At_Order)
SELECT 2, 3, 3, 20.00
WHERE NOT EXISTS (SELECT 1 FROM OrderItem WHERE Order_ID=2 AND Medicine_ID=3);

INSERT INTO Payment
(Payment_ID, Patient_ID, Consultation_ID, Order_ID, Amount, Payment_Date_Time, Payment_Mode, Payment_Status)
SELECT 1, 1, 1, NULL, 500.00, '2026-11-05 10:55:00', 'UPI', 'success'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE Payment_ID = 1);
INSERT INTO Payment
(Payment_ID, Patient_ID, Consultation_ID, Order_ID, Amount, Payment_Date_Time, Payment_Mode, Payment_Status)
SELECT 2, 3, 2, NULL, 400.00, '2026-11-08 18:05:00', 'Card', 'success'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE Payment_ID = 2);
INSERT INTO Payment
(Payment_ID, Patient_ID, Consultation_ID, Order_ID, Amount, Payment_Date_Time, Payment_Mode, Payment_Status)
SELECT 3, 1, NULL, 1, 85.00, '2026-11-05 14:01:00', 'UPI', 'success'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE Payment_ID = 3);
INSERT INTO Payment
(Payment_ID, Patient_ID, Consultation_ID, Order_ID, Amount, Payment_Date_Time, Payment_Mode, Payment_Status)
SELECT 4, 2, NULL, 2, 145.00, '2026-11-12 09:31:00', 'Net Banking', 'pending'
WHERE NOT EXISTS (SELECT 1 FROM Payment WHERE Payment_ID = 4);

INSERT INTO Hospital
(Hospital_ID, Hospital_Name, Street, City, Pincode, Total_Beds, Available_Beds, Emergency_Service_Available)
SELECT 1, 'City Care Hospital', 'GT Road', 'Amritsar', '143001', 120, 35, TRUE
WHERE NOT EXISTS (SELECT 1 FROM Hospital WHERE Hospital_ID = 1);
INSERT INTO Hospital
(Hospital_ID, Hospital_Name, Street, City, Pincode, Total_Beds, Available_Beds, Emergency_Service_Available)
SELECT 2, 'Sunrise Multispeciality Hospital', 'Ferozepur Road', 'Ludhiana', '141001', 200, 60, TRUE
WHERE NOT EXISTS (SELECT 1 FROM Hospital WHERE Hospital_ID = 2);
INSERT INTO Hospital
(Hospital_ID, Hospital_Name, Street, City, Pincode, Total_Beds, Available_Beds, Emergency_Service_Available)
SELECT 3, 'Green Valley Hospital', 'Mall Road', 'Patiala', '147001', 80, 12, TRUE
WHERE NOT EXISTS (SELECT 1 FROM Hospital WHERE Hospital_ID = 3);

INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 1, 1 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=1 AND Specialty_ID=1);
INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 1, 3 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=1 AND Specialty_ID=3);
INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 2, 1 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=2 AND Specialty_ID=1);
INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 2, 2 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=2 AND Specialty_ID=2);
INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 2, 3 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=2 AND Specialty_ID=3);
INSERT INTO Hospital_Specialty (Hospital_ID, Specialty_ID)
SELECT 3, 3 WHERE NOT EXISTS (SELECT 1 FROM Hospital_Specialty WHERE Hospital_ID=3 AND Specialty_ID=3);

INSERT INTO SOSReport (SOS_ID, Patient_ID, Hospital_ID, Severity_Level, Description, Report_Time, Status)
SELECT 1, 2, 2, 'Critical', 'Emergency assistance requested', '2026-11-09 22:40:00', 'dispatched'
WHERE NOT EXISTS (SELECT 1 FROM SOSReport WHERE SOS_ID = 1);
INSERT INTO SOSReport (SOS_ID, Patient_ID, Hospital_ID, Severity_Level, Description, Report_Time, Status)
SELECT 2, 3, 3, 'Minor', 'Medical assistance requested', '2026-11-11 08:15:00', 'reported'
WHERE NOT EXISTS (SELECT 1 FROM SOSReport WHERE SOS_ID = 2);

DROP PROCEDURE IF EXISTS sp_patient_appointment_cursor;
DROP PROCEDURE IF EXISTS sp_order_total_cursor;
DROP PROCEDURE IF EXISTS sp_book_appointment;
DROP PROCEDURE IF EXISTS sp_update_delivery_status;
DROP FUNCTION IF EXISTS fn_order_total;
DROP FUNCTION IF EXISTS fn_patient_age;
DROP TRIGGER IF EXISTS trg_before_appointment_insert;
DROP TRIGGER IF EXISTS trg_before_payment_insert;

DELIMITER $$

CREATE PROCEDURE sp_patient_appointment_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_patient_id INT;
    DECLARE v_patient_name VARCHAR(100);
    DECLARE v_appointment_count INT DEFAULT 0;

    DECLARE cur_patients CURSOR FOR
        SELECT Patient_ID, Full_Name
        FROM Patient
        ORDER BY Patient_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

DROP TEMPORARY TABLE IF EXISTS tmp_patient_appointments;
    CREATE TEMPORARY TABLE tmp_patient_appointments (
        Patient_ID INT,
        Patient_Name VARCHAR(100),
        Appointment_Count INT
    );

    OPEN cur_patients;

    read_loop: LOOP
        FETCH cur_patients INTO v_patient_id, v_patient_name;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(*) INTO v_appointment_count
        FROM Appointment
        WHERE Patient_ID = v_patient_id;

        INSERT INTO tmp_patient_appointments
        VALUES (v_patient_id, v_patient_name, v_appointment_count);
    END LOOP;

    CLOSE cur_patients;

    SELECT * FROM tmp_patient_appointments ORDER BY Patient_ID;
END$$

CREATE PROCEDURE sp_order_total_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_patient_id INT;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    DECLARE cur_orders CURSOR FOR
        SELECT Order_ID, Patient_ID
        FROM MedicineOrder
        ORDER BY Order_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;


    DROP TEMPORARY TABLE IF EXISTS tmp_order_totals;
    CREATE TEMPORARY TABLE tmp_order_totals (
        Order_ID INT,
        Patient_ID INT,
        Order_Total DECIMAL(10,2)
    );

    OPEN cur_orders;

    order_loop: LOOP
        FETCH cur_orders INTO v_order_id, v_patient_id;

        IF v_done = 1 THEN
            LEAVE order_loop;
        END IF;

        SELECT COALESCE(SUM(Quantity * Price_At_Order), 0.00)
        INTO v_total
        FROM OrderItem
        WHERE Order_ID = v_order_id;

        INSERT INTO tmp_order_totals
        VALUES (v_order_id, v_patient_id, v_total);
    END LOOP;

    CLOSE cur_orders;

    SELECT * FROM tmp_order_totals ORDER BY Order_ID;
END$$

CREATE PROCEDURE sp_book_appointment(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_date DATE,
    IN p_slot_time TIME,
    OUT p_message VARCHAR(200),
    OUT p_new_appointment_id INT
)
BEGIN
    DECLARE v_availability VARCHAR(20);
    DECLARE v_patient_count INT DEFAULT 0;
    DECLARE v_doctor_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Appointment could not be created.';
        SET p_new_appointment_id = NULL;
    END;

    SET p_message = NULL;
    SET p_new_appointment_id = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_patient_count
    FROM Patient WHERE Patient_ID = p_patient_id;

    IF v_patient_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_doctor_count
    FROM Doctor WHERE Doctor_ID = p_doctor_id;

    IF v_doctor_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Doctor does not exist.';
    END IF;

    SELECT Availability_Status INTO v_availability
    FROM Doctor WHERE Doctor_ID = p_doctor_id;

    IF v_availability <> 'available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Selected doctor is offline.';
    END IF;

    INSERT INTO Appointment
        (Patient_ID, Doctor_ID, Appointment_Date, Slot_Time, Status)
    VALUES
        (p_patient_id, p_doctor_id, p_appointment_date,
         p_slot_time, 'confirmed');

    SET p_new_appointment_id = LAST_INSERT_ID();
    SET p_message = 'Appointment created successfully.';
    COMMIT;
END$$

CREATE PROCEDURE sp_update_delivery_status(
    IN p_order_id INT,
    IN p_new_status VARCHAR(30),
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_order_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Delivery status update failed.';
    END;

    SET p_message = NULL;
    START TRANSACTION;

    IF p_new_status NOT IN ('placed', 'out_for_delivery', 'delivered') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid delivery status.';
    END IF;

    SELECT COUNT(*) INTO v_order_count
    FROM MedicineOrder
    WHERE Order_ID = p_order_id;

    IF v_order_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Medicine order does not exist.';
    END IF;

    UPDATE MedicineOrder
    SET Delivery_Status = p_new_status
    WHERE Order_ID = p_order_id;

    COMMIT;
    SET p_message = 'Delivery status updated successfully.';
END$$

CREATE FUNCTION fn_order_total(p_order_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(Quantity * Price_At_Order), 0.00)
    INTO v_total
    FROM OrderItem
    WHERE Order_ID = p_order_id;

    RETURN v_total;
END$$

CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_dob DATE DEFAULT NULL;
    DECLARE v_age INT DEFAULT -1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_dob = NULL;

    SELECT Date_of_Birth
    INTO v_dob
    FROM Patient
    WHERE Patient_ID = p_patient_id;

    IF v_dob IS NULL THEN
        RETURN -1;
    END IF;

    SET v_age = TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
    RETURN v_age;
END$$

CREATE TRIGGER trg_before_appointment_insert
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    DECLARE v_availability VARCHAR(20);

    SELECT Availability_Status
    INTO v_availability
    FROM Doctor
    WHERE Doctor_ID = NEW.Doctor_ID;

    IF v_availability IS NULL OR v_availability <> 'available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Appointment rejected: doctor is not available.';
    END IF;
END$$

CREATE TRIGGER trg_before_payment_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_expected_amount DECIMAL(10,2) DEFAULT NULL;

    IF NEW.Consultation_ID IS NOT NULL THEN
        SELECT Fee_Charged
        INTO v_expected_amount
        FROM Consultation
        WHERE Consultation_ID = NEW.Consultation_ID;

    ELSEIF NEW.Order_ID IS NOT NULL THEN
        SELECT COALESCE(SUM(Quantity * Price_At_Order), 0.00)
        INTO v_expected_amount
        FROM OrderItem
        WHERE Order_ID = NEW.Order_ID;
    END IF;

    IF v_expected_amount IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment rejected: linked consultation/order not found.';
    END IF;

    IF NEW.Amount <> v_expected_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment rejected: amount does not match expected total.';
    END IF;
END$$

DELIMITER ;

CALL sp_patient_appointment_cursor();

CALL sp_order_total_cursor();

SET @msg = '';
SET @new_id = NULL;
CALL sp_book_appointment(
    3, 2, '2026-12-22', '16:00:00', @msg, @new_id
);
SELECT @msg AS Message, @new_id AS New_Appointment_ID;

SET @status_msg = '';
CALL sp_update_delivery_status(2, 'out_for_delivery', @status_msg);
SELECT @status_msg AS Message;
SELECT Order_ID, Delivery_Status
FROM MedicineOrder
WHERE Order_ID = 2;

SELECT fn_order_total(1) AS Order_1_Total;
SELECT fn_order_total(2) AS Order_2_Total;

SELECT fn_patient_age(1) AS Patient_Age;
SELECT fn_patient_age(999) AS Missing_Patient_Result;

SHOW TABLES;

SELECT 'Patient' AS Table_Name, COUNT(*) AS Total_Rows FROM Patient
UNION ALL SELECT 'Specialty', COUNT(*) FROM Specialty
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Consultation', COUNT(*) FROM Consultation
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Medicine', COUNT(*) FROM Medicine
UNION ALL SELECT 'Medicine_Symptom_Tag', COUNT(*) FROM Medicine_Symptom_Tag
UNION ALL SELECT 'MedicineOrder', COUNT(*) FROM MedicineOrder
UNION ALL SELECT 'OrderItem', COUNT(*) FROM OrderItem
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment
UNION ALL SELECT 'Hospital', COUNT(*) FROM Hospital
UNION ALL SELECT 'Hospital_Specialty', COUNT(*) FROM Hospital_Specialty
UNION ALL SELECT 'SOSReport', COUNT(*) FROM SOSReport;

SELECT * FROM Patient;
SELECT * FROM Doctor;
SELECT * FROM Appointment ORDER BY Appointment_ID;
SELECT * FROM MedicineOrder;
SELECT * FROM Payment;
