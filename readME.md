# Hospital Management System Database

A comprehensive MySQL database schema designed for hospital management systems in Kenya, incorporating local healthcare requirements including SHA (Social Health Authority) integration and compliance with Kenyan healthcare standards.

## Overview

This database system provides a complete solution for managing hospital operations including patient registration, medical records, staff management, appointments, admissions, laboratory services, pharmacy operations, and billing.

## Features

### 🏥 Core Modules

- **Patient Management**: Complete patient registration with Kenyan National ID and SHA integration
- **Staff Management**: Employee records, departments, and shift scheduling
- **Facility Management**: Wards, rooms, and bed management
- **Medical Services**: Appointments, consultations, and medical history
- **Laboratory System**: Test requests, sample tracking, and results management
- **Pharmacy Management**: Drug inventory, prescriptions, and dispensing
- **Billing System**: Service charges, insurance processing, and payment tracking
- **Asset Management**: Medical equipment and hospital assets

### 🇰🇪 Kenya-Specific Features

- **SHA Integration**: Social Health Authority number support
- **National ID Validation**: Kenyan National ID integration
- **Regulatory Compliance**: MOH notifiable diseases tracking
- **Local Payment Methods**: M-Pesa and other local payment options

## Database Structure

### Core Tables

#### Patient Management
- `patients` - Main patient registry
- `patient_medical_history` - Medical history and conditions
- `patient_next_of_kin` - Emergency contacts and next of kin

#### Staff & Departments
- `departments` - Hospital departments and locations
- `staff` - Employee information and credentials
- `staff_shifts` - Duty rosters and shift schedules

#### Facility Management
- `wards` - Hospital wards by specialty
- `rooms` - Individual rooms within wards
- `beds` - Bed inventory and occupancy tracking

#### Medical Services
- `appointments` - Patient appointment scheduling
- `diseases` - ICD-10 compatible disease classification
- `consultations` - Patient encounters and clinical notes
- `consultation_diagnoses` - Diagnosis linking to consultations
- `admissions` - Patient admissions and discharge records

#### Laboratory Services
- `lab_tests` - Master list of available tests
- `lab_requests` - Test requests from physicians
- `lab_request_items` - Individual tests within requests
- `lab_results` - Test results and values

#### Pharmacy & Inventory
- `drugs` - Medication master list
- `drug_stock` - Inventory and stock management
- `prescriptions` - Patient prescriptions
- `prescription_items` - Individual medications prescribed
- `pharmacy_transactions` - Dispensing records

#### Billing & Finance
- `service_types` - Hospital services and pricing
- `patient_bills` - Patient billing records
- `bill_items` - Individual bill line items
- `payments` - Payment transactions and receipts

#### Assets
- `equipment` - Medical equipment and asset tracking

## Installation

### Prerequisites
- MySQL 8.0 or higher
- Appropriate database user privileges

### Setup Instructions

1. **Create Database**
   ```sql
   CREATE DATABASE hospital;
   USE hospital;
   ```

2. **Execute Schema**
   ```bash
   mysql -u username -p hospital < hospital_schema.sql
   ```

3. **Verify Installation**
   ```sql
   SHOW TABLES;
   SELECT COUNT(*) as table_count FROM information_schema.tables 
   WHERE table_schema = 'hospital';
   ```

## Key Relationships

- **Patients** are central to the system, linking to medical history, appointments, consultations, admissions, prescriptions, lab requests, and bills
- **Staff** members are linked to departments and can be doctors, nurses, pharmacists, or lab technicians
- **Consultations** connect patients with doctors and can generate prescriptions, lab requests, and admissions
- **Admissions** link patients to specific beds and track their hospital stay
- **Prescriptions** connect to pharmacy transactions for medication dispensing
- **Bills** aggregate all services provided to patients with payment tracking

## Sample Queries

### Patient Registration
```sql
INSERT INTO patients (
    patient_number, national_id, sha_number,
    first_name, last_name, gender, date_of_birth,
    phone_no_primary, county_id
) VALUES (
    'HOS2024001', '12345678', 'SHA123456',
    'John', 'Doe', 'M', '1990-05-15',
    '+254712345678', 1
);
```

### Find Available Beds
```sql
SELECT w.ward_name, r.room_number, b.bed_number
FROM beds b
JOIN rooms r ON b.room_id = r.room_id
JOIN wards w ON r.ward_id = w.ward_id
WHERE b.is_occupied = FALSE 
AND b.is_maintenance = FALSE
AND w.is_active = TRUE;
```

### Patient Consultation Summary
```sql
SELECT 
    p.first_name, p.last_name,
    c.consultation_date,
    s.first_name as doctor_first_name,
    s.last_name as doctor_last_name,
    c.chief_compliant,
    d.disease_name
FROM consultations c
JOIN patients p ON c.patient_id = p.patient_id
JOIN staff s ON c.doctor_id = s.staff_id
LEFT JOIN consultation_diagnoses cd ON c.consultation_id = cd.consultation_id
LEFT JOIN diseases d ON cd.disease_id = d.disease_id
WHERE p.patient_id = ?;
```

### Drug Inventory Status
```sql
SELECT 
    d.drug_name,
    d.strength,
    SUM(ds.quantity_available) as total_available,
    d.reorder_level,
    CASE 
        WHEN SUM(ds.quantity_available) <= d.reorder_level 
        THEN 'REORDER REQUIRED' 
        ELSE 'SUFFICIENT' 
    END as stock_status
FROM drugs d
LEFT JOIN drug_stock ds ON d.drug_id = ds.drug_id
WHERE d.is_active = TRUE
GROUP BY d.drug_id, d.drug_name, d.strength, d.reorder_level;
```

## Security Considerations

- All sensitive fields (National ID, SHA numbers) should be encrypted at application level
- Implement proper user authentication and role-based access control
- Regular database backups are essential
- Audit trails should be implemented for critical operations
- PHI (Protected Health Information) compliance measures required

## Performance Optimization

- Indexes are strategically placed on frequently queried columns
- Consider partitioning large tables (consultations, lab_results) by date
- Implement proper connection pooling
- Regular ANALYZE TABLE operations recommended
- Monitor slow query log for optimization opportunities

## Backup Strategy

```bash
# Daily backup
mysqldump --single-transaction --routines --triggers hospital > hospital_backup_$(date +%Y%m%d).sql

# Incremental backup using binary logs
mysqlbinlog --start-datetime="YYYY-MM-DD HH:MM:SS" /path/to/binlog
```

## Compliance & Standards

- **ICD-10**: Disease classification compatibility
- **MOH Kenya**: Notifiable diseases tracking
- **Data Protection**: Compliance with Kenya Data Protection Act
- **Medical Records**: Retention policies as per Kenyan law

## Version History

- **v1.0**: Initial schema with core hospital management features
- Supports MySQL 8.0+
- Kenya healthcare system integration

## Support

For technical support or feature requests, please refer to your system administrator or database development team.

## License

This database schema is designed for healthcare institutions and should be used in compliance with local healthcare regulations and data protection laws.

