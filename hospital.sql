CREATE DATABASE hospital;
USE hospital;

/* A database created for a basic hospital management system for a hospital in Kenya*/

/* 1. PATIENT MANAGEMENT */
-- Patients table
CREATE TABLE patients (
patient_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_number VARCHAR(20) NOT NULL UNIQUE COMMENT 'Hospital patient number',
national_id VARCHAR(20) UNIQUE COMMENT 'Kenyan National ID',
sha_number VARCHAR(20) UNIQUE COMMENT 'Social Health Authority Number',
first_name VARCHAR(100) NOT NULL,
middle_name VARCHAR(100),
last_name VARCHAR(100) NOT NULL,
gender ENUM('M', 'F') NOT NULL COMMENT 'Male, Female',
date_of_birth DATE,
phone_no_primary VARCHAR(15),
phone_no_secondary VARCHAR(15),
county_id TINYINT UNSIGNED,
email VARCHAR(100),
postal_address TEXT,
occupation VARCHAR(100),
marital_status ENUM('Single', 'Married', 'Divorced', 'Widowed', 'Separated'),
blood_group ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'),
emergency_contact_name VARCHAR(150),
emergency_contact_number VARCHAR(15),
emergency_contact_relationship VARCHAR(50),
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

-- Constraints
CONSTRAINT chk_phone_no_primary CHECK (phone_no_primary REGEXP '^[0-9+\\-\\s()]+$'),
CONSTRAINT chk_email CHECK (email IS NULL OR email REGEXP '^[A-Za-z0-9._%-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}$'),

-- Indexes
INDEX idx_patient_number (patient_number),
INDEX idx_national_id (national_id),
INDEX idx_sha_number (sha_number),
INDEX idx_patient_name (first_name, last_name),
INDEX idx_phone_no (phone_no_primary),
INDEX idx_dob (date_of_birth)
) ENGINE=InnoDB COMMENT='Main patients registry';


/* 2. PATIENT MEDICAL HISTORY */
CREATE TABLE patient_medical_history (
history_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
condition_type ENUM('Allergy', 'Chronic Illness', 'Surgery', 'Immunization','Other') NOT NULL,
condition_name VARCHAR(255) NOT NULL,
severity ENUM('Mild', 'Moderate', 'Severe') NULL,
diagnosis_date DATE,
is_active BOOLEAN DEFAULT TRUE,
recorded_by INT UNSIGNED,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

-- Foreign keys
FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,

-- Indexes
INDEX idx_patient_history (patient_id),
INDEX idx_condition_type (condition_type)
) ENGINE=InnoDB COMMENT='Patient Medical history';

-- NEXT OF KIN DETAILS
CREATE TABLE patient_next_of_kin(
kin_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
kin_name VARCHAR(200) NOT NULL,
relationship VARCHAR(50) NOT NULL,
phone_number VARCHAR(15),
id_number VARCHAR(20),
address TEXT,
is_primary BOOLEAN DEFAULT FALSE COMMENT 'Primary next of kin',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
INDEX idx_patient_kin (patient_id)
)ENGINE=InnoDB COMMENT='Patient next of kin information';

/* 3. DEPARTMENTS AND STAFF MANAGEMENT */

-- Departments table
CREATE TABLE departments (
department_id SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
department_name VARCHAR(100) NOT NULL UNIQUE,
department_code VARCHAR(10) NOT NULL UNIQUE,
head_of_department INT UNSIGNED NULL,
location VARCHAR(100),
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
INDEX idx_dept_code (department_code)
) ENGINE=InnoDB COMMENT='Hospital departments';

-- Staff members table 
CREATE TABLE staff(
staff_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
employee_number VARCHAR(20) NOT NULL UNIQUE,
national_id VARCHAR(20) NOT NULL UNIQUE,
first_name VARCHAR(100) NOT NULL,
middle_name VARCHAR(100),
last_name VARCHAR(100) NOT NULL,
date_of_birth DATE NOT NULL,
gender ENUM('M', 'F') NOT NULL,
phone_no_primary VARCHAR(15),
email VARCHAR(100) UNIQUE,
department_id SMALLINT UNSIGNED NOT NULL,
job_title VARCHAR(100) NOT NULL,
license_number VARCHAR(50) COMMENT 'Professional license number',
license_expiry DATE COMMENT 'Professional license expiry',
employment_type ENUM('Permanent', 'Contract', 'Locum', 'Intern') DEFAULT 'Permanent',
employment_date DATE NOT NULL,
termination_date DATE NULL,
salary DECIMAL(10,2),
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (department_id) REFERENCES departments(department_id),

INDEX idx_employee_number (employee_number),
INDEX idx_staff_name (first_name, last_name),
INDEX idx_department (department_id),
INDEX idx_license (license_number)
)ENGINE=InnoDB COMMENT='Hospital staff information';

-- Staff duty rosters and shifts
CREATE TABLE staff_shifts(
shift_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
staff_id INT UNSIGNED NOT NULL,
shift_date DATE NOT NULL,
shift_type ENUM('Morning', 'Evening', 'Night', 'Call') NOT NULL,
start_time TIME NOT NULL,
end_time TIME NOT NULL,
department_id SMALLINT UNSIGNED,
notes TEXT,
created_by INT UNSIGNED,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY(staff_id) REFERENCES staff(staff_id),
FOREIGN KEY (department_id) REFERENCES departments(department_id),

INDEX idx_staff_shift_date (staff_id, shift_date),
INDEX idx_shift_date (shift_date)
)ENGINE=InnoDB COMMENT='Staff duty rosters and shift schedules';

/* 4. FACILITY MANANGEMENT(WARDS, ROOMS, BEDS)*/

-- WARDS TABLE
CREATE TABLE wards(
ward_id SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
ward_name VARCHAR(100) NOT NULL,
ward_type ENUM('General', 'ICU', 'Maternity', 'Paediatric', 'Surgical', 'Medical', 'Psychiatric') NOT NULL,
department_id SMALLINT UNSIGNED NOT NULL,
total_beds SMALLINT UNSIGNED NOT NULL DEFAULT 0,
nurse_in_charge INT UNSIGNED,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (department_id) REFERENCES departments(department_id),
FOREIGN KEY (nurse_in_charge) REFERENCES staff(staff_id),

INDEX idx_ward_type (ward_type)
) ENGINE=InnoDB COMMENT='Hospital wards';

-- Rooms table
CREATE TABLE rooms(
room_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
room_number VARCHAR(20) NOT NULL,
ward_id SMALLINT UNSIGNED NOT NULL,
room_type ENUM('Private', 'Semi-Private', 'General', 'ICU', 'Theatre') NOT NULL,
total_beds TINYINT UNSIGNED NOT NULL DEFAULT 1,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (ward_id) REFERENCES wards(ward_id),

UNIQUE KEY unique_room_ward (room_number, ward_id),
INDEX idx_room_ward (ward_id)
) ENGINE=InnoDB COMMENT='Hospital rooms';

-- Beds table
CREATE TABLE beds(
bed_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
bed_number VARCHAR(10) NOT NULL,
room_id INT UNSIGNED NOT NULL,
bed_type ENUM('Standard', 'ICU', 'Pediatric', 'Maternity') DEFAULT 'Standard',
is_occupied BOOLEAN DEFAULT FALSE,
is_maintenance BOOLEAN DEFAULT FALSE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (room_id) REFERENCES rooms(room_id),

UNIQUE KEY unique_bed_room (bed_number, room_id),
INDEX idx_bed_occupancy (is_occupied),
INDEX idx_room_beds (room_id)
)ENGINE=InnoDB  COMMENT='Hospital beds';

/* 5. APPOINTMENTS, DISEASES & CONSULTATIONS */

-- Appointments table
CREATE TABLE appointments(
appointment_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
doctor_id INT UNSIGNED NOT NULL,
appointment_date DATE NOT NULL,
appointment_time TIME NOT NULL,
appointment_type ENUM('Consultation', 'Follow-up', 'Procedure', 'Emergency') DEFAULT 'Consultation',
status ENUM('Scheduled', 'In Progress', 'Completed', 'Cancelled', 'No Show') DEFAULT 'Scheduled',
reason TEXT,
notes TEXT,
created_by INT UNSIGNED,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
FOREIGN KEY (doctor_id) REFERENCES staff(staff_id),

INDEX idx_appointment_date (appointment_date),
INDEX idx_patient_appointments (patient_id),
INDEX idx_doctor_appointments (doctor_id),
INDEX idx_appointment_datetime (appointment_date, appointment_time)
) ENGINE=InnoDB COMMENT='Patient appointments';

-- Diseases table (ICD-10 compatible)
CREATE TABLE diseases(
disease_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
icd10_code VARCHAR(10) NOT NULL UNIQUE,
disease_name VARCHAR(255) NOT NULL,
disease_category VARCHAR(100),
is_notifiable BOOLEAN DEFAULT FALSE COMMENT 'Must be reported to MOH',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

INDEX idx_icd10_code (icd10_code),
INDEX idx_disease_name ( disease_name)
) ENGINE=InnoDB COMMENT='ICD-10 diseases classification';

-- Consultations/Encounters table
CREATE TABLE consultations(
consultation_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
appointment_id INT UNSIGNED NULL,
doctor_id INT UNSIGNED NOT NULL,
consultation_date DATE NOT NULL,
consultation_time TIME NOT NULL,
chief_compliant TEXT,
history_present_illness TEXT,
physical_examination TEXT,
clinical_notes TEXT,
treatment_plan TEXT,
follow_up_date DATE,
consultation_type ENUM('Outpatient', 'Inpatient', 'Emergency') DEFAULT 'Outpatient',
status ENUM('Active', 'Completed') DEFAULT 'Active',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
FOREIGN KEY (doctor_id) REFERENCES staff(staff_id),

INDEX idx_consultation_date (consultation_date),
INDEX idx_patient_consultaions (patient_id),
INDEX idx_doctor_consultations (doctor_id)
)ENGINE=InnoDB COMMENT='Patient consultations and encounters';

-- Consultation diagnoses (many-to-many with diseases)
CREATE TABLE consultation_diagnoses (
consultation_diagnosis_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
consultation_id INT UNSIGNED NOT NULL,
disease_id INT UNSIGNED NOT NULL,
diagnosis_type ENUM('Primary', 'Secondary', 'Differential') DEFAULT 'Primary',
notes TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id) ON DELETE CASCADE,
FOREIGN KEY (disease_id) REFERENCES diseases(disease_id),
    
UNIQUE KEY unique_consultation_disease (consultation_id, disease_id, diagnosis_type),
INDEX idx_consultation_diagnoses (consultation_id)
) ENGINE=InnoDB COMMENT='Diagnoses linked to consultations';

/* 6. ADMISSIONS & DISCHARGES */
CREATE TABLE admissions(
admission_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
consultation_id INT UNSIGNED,
admission_number VARCHAR(20) NOT NULL UNIQUE,
admission_date DATE NOT NULL,
admission_time TIME NOT NULL,
admitting_doctor_id INT UNSIGNED NOT NULL,
bed_id INT UNSIGNED NOT NULL,
admission_type ENUM('Emergency', 'Elective', 'Transfer') DEFAULT 'Emergency',
admission_reason TEXT NOT NULL,
expected_discharge_date DATE,
is_discharged BOOLEAN DEFAULT FALSE,
discharge_date DATE NULL,
discharge_time TIME NULL,
discharging_doctor_id INT UNSIGNED NULL,
discharge_type ENUM('Home', 'Transfer', 'AMA', 'Death', 'Absconded') NULL,
discharge_summary TEXT NULL,
discharge_instructions TEXT NULL,
follow_up_required BOOLEAN DEFAULT FALSE,
follow_up_date DATE NULL,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id),
FOREIGN KEY (admitting_doctor_id) REFERENCES staff(staff_id),
FOREIGN KEY (discharging_doctor_id) REFERENCES staff(staff_id),
FOREIGN KEY (bed_id) REFERENCES beds(bed_id),

INDEX idx_admission_date (admission_date),
INDEX idx_patient_admissions (patient_id),
INDEX idx_admission_status (is_discharged),
INDEX idx_bed_admissions (bed_id)
) ENGINE=InnoDB COMMENT='Patient admissions and discharges';

/* 7. PHARMACY & INVENTORY*/

-- Drugs and medications table
CREATE TABLE drugs(
drug_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
drug_name VARCHAR(255) NOT NULL,
generic_name VARCHAR(255),
brand_name VARCHAR(255),
dosage_form ENUM('Tablet', 'Capsule', 'Syrup', 'Injection', 'Cream', 'Drops', 'Other') NOT NULL,
strength VARCHAR(50),
unit_of_measure VARCHAR(20) DEFAULT 'pieces',
manufacturer VARCHAR(100),
drug_category VARCHAR(100),
requires_prescription BOOLEAN DEFAULT TRUE,
is_controlled BOOLEAN DEFAULT FALSE COMMENT 'Controlled substance',
reorder_level INT UNSIGNED DEFAULT 10,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

INDEX idx_drug_name (drug_name),
INDEX idx_generic_name (generic_name),
INDEX idx_drug_category (drug_category)
) ENGINE=InnoDB COMMENT='Drugs and medications master list';

-- Drug inventory
CREATE TABLE drug_stock(
stock_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
drug_id INT UNSIGNED NOT NULL,
batch_number VARCHAR(50) NOT NULL,
expiry_date DATE NOT NULL,
quantity_received INT UNSIGNED NOT NULL,
quantity_available INT UNSIGNED NOT NULL,
unit_cost DECIMAL(10,2),
supplier_name VARCHAR(200),
received_date DATE NOT NULL,
received_by INT UNSIGNED,

FOREIGN KEY (drug_id) REFERENCES drugs(drug_id),
FOREIGN KEY (received_by) REFERENCES staff(staff_id),
 
INDEX idx_drug_stock (drug_id),
INDEX idx_expiry_date (expiry_date),
INDEX idx_batch_number (batch_number)
 ) ENGINE=InnoDB COMMENT='Drug stock and inventory management';
 
 -- Prescriptions table
 CREATE TABLE prescriptions(
 prescription_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
 consultation_id INT UNSIGNED NOT NULL,
 patient_id INT UNSIGNED NOT NULL,
 prescribing_doctor_id INT UNSIGNED NOT NULL,
 prescription_date DATE NOT NULL,
 status ENUM('Pending', 'Dispensed', 'Partially Dispensed', 'Cancelled') DEFAULT 'Pending',
 notes TEXT,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 
 FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id),
 FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
 FOREIGN KEY (prescribing_doctor_id) REFERENCES staff(staff_id),
 
 INDEX idx_prescription_date (prescription_date),
 INDEX idx_patient_prescriptions (patient_id),
 INDEX idx_prescription_status (status)
 ) ENGINE=InnoDB COMMENT='Patient prescriptions';
 
 -- Prescription items/details
CREATE TABLE prescription_items (
prescription_item_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
prescription_id INT UNSIGNED NOT NULL,
drug_id INT UNSIGNED NOT NULL,
quantity_prescribed INT UNSIGNED NOT NULL,
quantity_dispensed INT UNSIGNED DEFAULT 0,
dosage_instructions TEXT NOT NULL,
frequency VARCHAR(100) NOT NULL,
duration_days INT UNSIGNED,
route VARCHAR(50) DEFAULT 'Oral',
special_instructions TEXT,
    
FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
FOREIGN KEY (drug_id) REFERENCES drugs(drug_id),
    
INDEX idx_prescription_items (prescription_id)
) ENGINE=InnoDB COMMENT='Individual items in prescriptions';

-- Pharmacy transactions (dispensing)
CREATE TABLE pharmacy_transactions(
transaction_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
prescription_id INT UNSIGNED NOT NULL,
patient_id INT UNSIGNED NOT NULL,
pharmacist_id INT UNSIGNED NOT NULL,
transaction_date DATE NOT NULL,
transaction_time TIME NOT NULL,
total_amount DECIMAL(10,2) DEFAULT 0.00,
payment_status ENUM('Paid', 'Pending', 'SHA Covered', 'Insurance') DEFAULT 'Pending',
notes TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id),
FOREIGN KEY (patient_id) REFERENCES patients (patient_id),
FOREIGN KEY (pharmacist_id) REFERENCES staff(staff_id),

INDEX idx_transaction_date (transaction_date),
INDEX idx_patient_transactions (patient_id)
) ENGINE=InnoDB COMMENT='Pharmacy dispensing transactions';

-- EQUIPMENT AND ASSETS
CREATE TABLE equipment(
equipment_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
equipment_name VARCHAR(255) NOT NULL,
equipment_type VARCHAR(100),
serial_number VARCHAR(100) UNIQUE,
model VARCHAR(100),
manufacturer VARCHAR(100),
purchase_date DATE,
purchase_cost DECIMAL(12,2),
warranty_expiry DATE,
department_id SMALLINT UNSIGNED,
current_location VARCHAR(100),
status ENUM('Active', 'Maintenance', 'Broken', 'Decommissioned') DEFAULT 'Active',
last_maintenance_date DATE,
next_maintenance_date DATE,
notes TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY(department_id) REFERENCES departments(department_id),

INDEX idx_equipment_serial (serial_number),
INDEX idx_equipment_status (status),
INDEX idx_equipment_dept (department_id)
) ENGINE=InnoDB COMMENT='Medical equipment and hospital assets';

/* 8.LABORATORY */

-- LAB TESTS MASTER TABLE
CREATE TABLE lab_tests(
test_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
test_name VARCHAR(255) NOT NULL,
test_code VARCHAR(20) UNIQUE,
test_category VARCHAR(100),
department_id SMALLINT UNSIGNED NOT NULL,
normal_range_text TEXT COMMENT 'Normal range description',
specimen_type VARCHAR(100),
cost DECIMAL(8,2) DEFAULT 0.00,
turnaround_time_hours INT UNSIGNED DEFAULT 24,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (department_id) REFERENCES departments(department_id),

INDEX idx_test_name (test_name),
INDEX idx_test_code (test_code),
INDEX idx_test_category (test_category)
) ENGINE=InnoDB COMMENT='Laboratory tests master list';

-- Lab requests
CREATE TABLE lab_requests (
request_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
consultation_id INT UNSIGNED,
requesting_doctor_id INT UNSIGNED NOT NULL,
request_date DATE NOT NULL,
request_time TIME NOT NULL,
clinical_notes TEXT,
urgency ENUM('Routine', 'Urgent', 'STAT') DEFAULT 'Routine',
status ENUM('Pending', 'Sample Collected', 'In Progress', 'Completed', 'Cancelled') DEFAULT 'Pending',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id),
FOREIGN KEY (requesting_doctor_id) REFERENCES staff(staff_id),

INDEX idx_request_date (request_date),
INDEX idx_patient_lab_requests (patient_id),
INDEX idx_request_status (status)
) ENGINE=InnoDB COMMENT='Laboratory test requests';

-- Lab request items
CREATE TABLE lab_request_items (
request_item_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
request_id INT UNSIGNED NOT NULL,
test_id INT UNSIGNED NOT NULL,
status ENUM('Pending', 'Sample Collected', 'In Progress', 'Completed', 'Cancelled') DEFAULT 'Pending',
sample_collected_at TIMESTAMP NULL,
collected_by INT UNSIGNED NULL,
    
FOREIGN KEY (request_id) REFERENCES lab_requests(request_id) ON DELETE CASCADE,
FOREIGN KEY (test_id) REFERENCES lab_tests(test_id),
FOREIGN KEY (collected_by) REFERENCES staff(staff_id),
    
INDEX idx_request_items (request_id)
) ENGINE=InnoDB COMMENT='Individual tests in lab requests';

-- Lab results
CREATE TABLE lab_results (
result_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
request_item_id INT UNSIGNED NOT NULL,
result_value VARCHAR(500),
result_unit VARCHAR(50),
reference_range VARCHAR(200),
is_abnormal BOOLEAN DEFAULT FALSE,
result_comment TEXT,
tested_by INT UNSIGNED NOT NULL,
verified_by INT UNSIGNED,
result_date DATE NOT NULL,
result_time TIME NOT NULL,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
FOREIGN KEY (request_item_id) REFERENCES lab_request_items(request_item_id) ON DELETE CASCADE,
FOREIGN KEY (tested_by) REFERENCES staff(staff_id),
FOREIGN KEY (verified_by) REFERENCES staff(staff_id),
    
INDEX idx_result_date (result_date),
INDEX idx_request_results (request_item_id)
) ENGINE=InnoDB COMMENT='Laboratory test results';

/* 9.BILLING & INSURANCE */

-- Service types and charges
CREATE TABLE service_types(
service_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
service_name VARCHAR(255) NOT NULL,
service_code VARCHAR(20) UNIQUE,
service_category VARCHAR(100),
department_id SMALLINT UNSIGNED,
unit_cost DECIMAL(10,2) NOT NULL,
sha_covered BOOLEAN DEFAULT TRUE COMMENT 'Covered under SHA',
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (department_id) REFERENCES departments(department_id),

INDEX idx_service_name (service_name),
INDEX idx_service_code (service_code),
INDEX idx_service_category (service_category)
)ENGINE=InnoDB COMMENT='Hospital services and their charges';

-- Patient bills
CREATE TABLE patient_bills(
bill_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
patient_id INT UNSIGNED NOT NULL,
admission_id INT UNSIGNED NULL,
consultation_id INT UNSIGNED NULL,
bill_number VARCHAR(20) NOT NULL UNIQUE,
bill_date DATE NOT NULL,
total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
discount_amount DECIMAL(10,2) DEFAULT 0.00,
tax_amount DECIMAL(10,2) DEFAULT 0.00,
net_amount DECIMAL(12,2) GENERATED ALWAYS AS (total_amount-discount_amount+ tax_amount) STORED,
payment_status ENUM('Unpaid', 'Partially Paid', 'Paid', 'SHA Processed', 'Insurance Processed') DEFAULT 'Unpaid',
due_date DATE,
created_by INT UNSIGNED,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
FOREIGN KEY (admission_id) REFERENCES admissions(admission_id),
FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id),

INDEX idx_bill_number(bill_number),
INDEX idx_patient_bills(patient_id),
INDEX idx_bill_status(payment_status),
INDEX idx_bill_date (bill_date)
)ENGINE=InnoDB COMMENT='Patient billing information';

-- Bill items/line items
CREATE TABLE bill_items(
bill_item_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
bill_id INT UNSIGNED NOT NULL,
service_id INT UNSIGNED NOT NULL,
quantity INT UNSIGNED DEFAULT 1,
unit_cost DECIMAL(10,2) NOT NULL,
total_cost DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_cost) STORED,
item_date DATE NOT NULL,
notes TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
FOREIGN KEY (bill_id) REFERENCES patient_bills(bill_id) ON DELETE CASCADE,
FOREIGN KEY (service_id) REFERENCES service_types(service_id),
    
INDEX idx_bill_items (bill_id)
) ENGINE=InnoDB COMMENT='Individual items in patient bills';

-- Payments table
CREATE TABLE payments (
payment_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
bill_id INT UNSIGNED NOT NULL,
payment_number VARCHAR(20) NOT NULL UNIQUE,
payment_date DATE NOT NULL,
payment_time TIME NOT NULL,
amount_paid DECIMAL(10,2) NOT NULL,
payment_method ENUM('Cash', 'M-Pesa', 'Bank Transfer', 'Card', 'SHA', 'Insurance') NOT NULL,
reference_number VARCHAR(100),
received_by INT UNSIGNED NOT NULL,
notes TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
FOREIGN KEY (bill_id) REFERENCES patient_bills(bill_id),
FOREIGN KEY (received_by) REFERENCES staff(staff_id),
    
INDEX idx_payment_date (payment_date),
INDEX idx_payment_method (payment_method),
INDEX idx_bill_payments (bill_id)
) ENGINE=InnoDB COMMENT='Payment transactions';
 