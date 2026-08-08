-- ============================================================
-- ClinicX Automation System
-- Complete Setup Script  —  Schema + Constraints + Seed Data
--
-- Run against a blank SQL Server / LocalDB instance:
--   sqlcmd -S "(localdb)\MSSQLLocalDB" -i "ClinicX_Setup.sql"
--
-- Safe to run on a fresh database only.
-- Insertion order respects all FK dependencies:
--   physicians -> patients -> chemists -> suppliers -> drugs
--   -> symptoms -> User -> Appointment -> advice -> prescription
--   -> PatientSymptoms -> patientHistory -> patientReports
--   -> POHeader -> PODrugLine
-- ============================================================

-- ============================================================
-- PART 1 — CREATE DATABASE
-- ============================================================
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'ClinicDB')
    CREATE DATABASE [ClinicDB];
GO

USE [ClinicDB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

-- ============================================================
-- PART 2 — TABLES
-- ============================================================

-- physicians
CREATE TABLE [dbo].[physicians] (
    [physicianID]   INT           IDENTITY(1,1) NOT NULL,
    [name]          VARCHAR(50)   NOT NULL,
    [Specialisation] VARCHAR(50)  NOT NULL,
    [contact]       VARCHAR(50)   NOT NULL,
    [email]         VARCHAR(50)   NOT NULL,
    [address]       VARCHAR(255)  NULL,
    [regNO]         INT           NOT NULL,
    CONSTRAINT [PK_physicians] PRIMARY KEY CLUSTERED ([physicianID] ASC)
);
GO

-- patients
CREATE TABLE [dbo].[patients] (
    [patientID] INT          IDENTITY(1,1) NOT NULL,
    [name]      VARCHAR(50)  NOT NULL,
    [DOB]       DATE         NOT NULL,
    [contact]   VARCHAR(50)  NOT NULL,
    [email]     VARCHAR(50)  NOT NULL,
    [address]   VARCHAR(50)  NOT NULL,
    [gender]    VARCHAR(50)  NOT NULL,
    [status]    VARCHAR(50)  NOT NULL,
    [account]   VARCHAR(50)  NOT NULL,
    PRIMARY KEY CLUSTERED ([patientID] ASC)
);
GO

-- chemists
CREATE TABLE [dbo].[chemists] (
    [chemistID] INT         IDENTITY(1,1) NOT NULL,
    [name]      VARCHAR(50) NOT NULL,
    [contact]   VARCHAR(50) NOT NULL,
    [email]     VARCHAR(50) NULL,
    PRIMARY KEY CLUSTERED ([chemistID] ASC)
);
GO

-- suppliers
CREATE TABLE [dbo].[suppliers] (
    [supplierID] INT         IDENTITY(1,1) NOT NULL,
    [name]       VARCHAR(50) NOT NULL,
    [address]    VARCHAR(50) NULL,
    [contact]    VARCHAR(50) NOT NULL,
    [email]      VARCHAR(50) NOT NULL,
    CONSTRAINT [PK_suppliers] PRIMARY KEY CLUSTERED ([supplierID] ASC)
);
GO

-- drugs
CREATE TABLE [dbo].[drugs] (
    [drugID]      INT           IDENTITY(1,1) NOT NULL,
    [name]        VARCHAR(50)   NOT NULL,
    [description] VARCHAR(255)  NOT NULL,
    [price]       MONEY         NOT NULL,
    [Stock]       VARCHAR(50)   NOT NULL,
    [expiry]      DATE          NOT NULL,
    PRIMARY KEY CLUSTERED ([drugID] ASC)
);
GO

-- symptoms
CREATE TABLE [dbo].[symptoms] (
    [symptomID]   INT          IDENTITY(1,1) NOT NULL,
    [symptomName] VARCHAR(100) NULL,
    [Category]    VARCHAR(50)  NULL,
    PRIMARY KEY CLUSTERED ([symptomID] ASC)
);
GO

-- User (system credentials)
CREATE TABLE [dbo].[User] (
    [UserId]      INT         IDENTITY(1,1) NOT NULL,
    [UserName]    VARCHAR(50) NOT NULL,
    [Password]    VARCHAR(50) NOT NULL,
    [Role]        VARCHAR(50) NULL,
    [ReferenceId] INT         NULL,
    CONSTRAINT [PK_User] PRIMARY KEY CLUSTERED ([UserId] ASC)
);
GO

-- Appointment
CREATE TABLE [dbo].[Appointment] (
    [AppointmentID]    INT          IDENTITY(1,1) NOT NULL,
    [patientID]        INT          NULL,
    [physicianID]      INT          NULL,
    [AppointmentDate]  DATE         NULL,
    [Criticality]      VARCHAR(50)  NULL,
    [Reason]           VARCHAR(255) NULL,
    [Note]             TEXT         NULL,
    [Status]           VARCHAR(50)  NULL,
    [ScheduleDateTime] DATETIME     NULL,
    PRIMARY KEY CLUSTERED ([AppointmentID] ASC)
);
GO

-- advice
CREATE TABLE [dbo].[advice] (
    [adviceID]      INT  IDENTITY(1,1) NOT NULL,
    [AppointmentID] INT  NULL,
    [advice]        TEXT NULL,
    CONSTRAINT [PK__advice__EFAD50E90FA3622D] PRIMARY KEY CLUSTERED ([adviceID] ASC)
);
GO

-- prescription
CREATE TABLE [dbo].[prescription] (
    [prescriptionID] INT          IDENTITY(1,1) NOT NULL,
    [adviceID]       INT          NULL,
    [drugID]         INT          NULL,
    [dosage]         VARCHAR(255) NULL,
    [note]           TEXT         NULL,
    PRIMARY KEY CLUSTERED ([prescriptionID] ASC)
);
GO

-- PatientSymptoms
CREATE TABLE [dbo].[PatientSymptoms] (
    [PatientSymptomID] INT IDENTITY(1,1) NOT NULL,
    [PatientID]        INT NOT NULL,
    [SymptomID]        INT NOT NULL,
    PRIMARY KEY CLUSTERED ([PatientSymptomID] ASC),
    UNIQUE NONCLUSTERED ([PatientID] ASC, [SymptomID] ASC)
);
GO

-- patientHistory
CREATE TABLE [dbo].[patientHistory] (
    [historyID] INT          IDENTITY(1,1) NOT NULL,
    [patientID] INT          NULL,
    [artifacts] VARCHAR(150) NULL,
    [notes]     VARCHAR(150) NULL,
    CONSTRAINT [PK__patientH__19BDBDB3D2CD0E10] PRIMARY KEY CLUSTERED ([historyID] ASC)
);
GO

-- patientReports
CREATE TABLE [dbo].[patientReports] (
    [reportID]      INT         IDENTITY(1,1) NOT NULL,
    [patientID]     INT         NOT NULL,
    [reportType]    VARCHAR(50) NULL,
    [reportDate]    DATE        NULL,
    [reportDetails] TEXT        NULL,
    PRIMARY KEY CLUSTERED ([reportID] ASC)
);
GO

-- POHeader
CREATE TABLE [dbo].[POHeader] (
    [PoID]        INT      IDENTITY(1,1) NOT NULL,
    [PODate]      DATETIME NOT NULL,
    [SupplierId]  INT      NOT NULL,
    [Description] TEXT     NULL,
    CONSTRAINT [PK_POHeader_1] PRIMARY KEY CLUSTERED ([PoID] ASC)
);
GO

-- PODrugLine
CREATE TABLE [dbo].[PODrugLine] (
    [POId]        INT          NOT NULL,
    [PODrugId]    INT          IDENTITY(1,1) NOT NULL,
    [DrugId]      INT          NOT NULL,
    [Qty]         INT          NOT NULL,
    [Rate]        MONEY        NULL,
    [orderStatus] VARCHAR(20)  NOT NULL,
    CONSTRAINT [PK_PODrugLine] PRIMARY KEY CLUSTERED ([PODrugId] ASC)
);
GO

-- ============================================================
-- PART 3 — DEFAULTS
-- ============================================================
ALTER TABLE [dbo].[patients]   ADD DEFAULT ('unregister') FOR [account];
ALTER TABLE [dbo].[PODrugLine] ADD DEFAULT ('Pending')    FOR [orderStatus];
GO

-- ============================================================
-- PART 4 — FOREIGN KEYS
-- ============================================================
ALTER TABLE [dbo].[Appointment]     ADD FOREIGN KEY ([patientID])   REFERENCES [dbo].[patients]   ([patientID]);
ALTER TABLE [dbo].[Appointment]     ADD FOREIGN KEY ([physicianID]) REFERENCES [dbo].[physicians] ([physicianID]);
ALTER TABLE [dbo].[advice]          ADD CONSTRAINT [FK__advice__Appointm__4316F928]
    FOREIGN KEY ([AppointmentID]) REFERENCES [dbo].[Appointment] ([AppointmentID]);
ALTER TABLE [dbo].[prescription]    ADD CONSTRAINT [FK__prescript__advic__45F365D3]
    FOREIGN KEY ([adviceID])      REFERENCES [dbo].[advice]       ([adviceID]);
ALTER TABLE [dbo].[prescription]    ADD FOREIGN KEY ([drugID])      REFERENCES [dbo].[drugs]      ([drugID]);
ALTER TABLE [dbo].[PatientSymptoms] ADD FOREIGN KEY ([PatientID])   REFERENCES [dbo].[patients]   ([patientID]);
ALTER TABLE [dbo].[PatientSymptoms] ADD FOREIGN KEY ([SymptomID])   REFERENCES [dbo].[symptoms]   ([symptomID]);
ALTER TABLE [dbo].[patientHistory]  ADD CONSTRAINT [FK__patientHi__patie__6B24EA82]
    FOREIGN KEY ([patientID])     REFERENCES [dbo].[patients]     ([patientID]);
ALTER TABLE [dbo].[patientReports]  ADD FOREIGN KEY ([patientID])   REFERENCES [dbo].[patients]   ([patientID]);
ALTER TABLE [dbo].[POHeader]        ADD CONSTRAINT [FK_POHeader_suppliers]
    FOREIGN KEY ([SupplierId])    REFERENCES [dbo].[suppliers]    ([supplierID]);
ALTER TABLE [dbo].[PODrugLine]      ADD CONSTRAINT [FK_PODrugLine_drugs]
    FOREIGN KEY ([DrugId])        REFERENCES [dbo].[drugs]        ([drugID]);
ALTER TABLE [dbo].[PODrugLine]      ADD CONSTRAINT [FK_PODrugLine_PODHeader]
    FOREIGN KEY ([POId])          REFERENCES [dbo].[POHeader]     ([PoID]);
GO

-- ============================================================
-- PART 5 — CHECK CONSTRAINTS
-- ============================================================
ALTER TABLE [dbo].[Appointment]  ADD CONSTRAINT [chk_appointment_status]
    CHECK ([Status]      IN ('PENDING','CONFIRMED','COMPLETED'));
ALTER TABLE [dbo].[Appointment]  ADD CHECK ([Criticality] IN ('LOW','MED','HIGH'));
ALTER TABLE [dbo].[drugs]        ADD CHECK ([Stock]        IN ('YES','NO'));
ALTER TABLE [dbo].[patients]     ADD CHECK ([gender]       IN ('MALE','FEMALE','OTHER'));
ALTER TABLE [dbo].[patients]     ADD CHECK ([status]       IN ('ACTIVE','INACTIVE'));
ALTER TABLE [dbo].[PODrugLine]   ADD CONSTRAINT [chk_orderStatus]
    CHECK ([orderStatus] IN ('Pending','Accepted','Rejected','Supplied'));
GO

-- ============================================================
-- PART 6 — SEED DATA
-- ============================================================

-- 1. Physicians (5)
SET IDENTITY_INSERT [dbo].[physicians] ON;
INSERT INTO [dbo].[physicians] ([physicianID],[name],[Specialisation],[contact],[email],[address],[regNO]) VALUES
(1,'Dr. Arjun Mehta',  'General Medicine','9811001001','arjun.mehta@clinicx.com', '12 Park Street, Mumbai',   10011),
(2,'Dr. Priya Sharma', 'Cardiology',      '9811002002','priya.sharma@clinicx.com','34 Hill Road, Delhi',      10022),
(3,'Dr. Ravi Kumar',   'Neurology',       '9811003003','ravi.kumar@clinicx.com',  '56 Lake View, Bangalore',  10033),
(4,'Dr. Sunita Verma', 'Dermatology',     '9811004004','sunita.verma@clinicx.com','78 Elm Avenue, Chennai',   10044),
(5,'Dr. Anil Gupta',   'Orthopedics',     '9811005005','anil.gupta@clinicx.com',  '90 Cedar Lane, Hyderabad',10055);
SET IDENTITY_INSERT [dbo].[physicians] OFF;
GO

-- 2. Patients (6)
SET IDENTITY_INSERT [dbo].[patients] ON;
INSERT INTO [dbo].[patients] ([patientID],[name],[DOB],[contact],[email],[address],[gender],[status],[account]) VALUES
(1,'Rahul Nair',      '1990-03-15','9900001001','rahul.nair@email.com',      '22 Lotus Street, Mumbai',   'MALE',  'ACTIVE',  'unregistered'),
(2,'Meena Pillai',    '1985-07-22','9900002002','meena.pillai@email.com',    '45 Rose Avenue, Kochi',     'FEMALE','ACTIVE',  'unregistered'),
(3,'Sanjay Patel',    '1978-11-30','9900003003','sanjay.patel@email.com',    '67 Jasmine Road, Ahmedabad','MALE',  'ACTIVE',  'unregistered'),
(4,'Lakshmi Rao',     '1995-05-10','9900004004','lakshmi.rao@email.com',     '89 Tulip Lane, Bangalore',  'FEMALE','ACTIVE',  'unregistered'),
(5,'Vikram Singh',    '1982-09-18','9900005005','vikram.singh@email.com',    '11 Orchid Path, Delhi',     'MALE',  'INACTIVE','unregistered'),
(6,'Ananya Krishnan', '2000-01-25','9900006006','ananya.k@email.com',        '33 Sunflower Blvd, Chennai','FEMALE','ACTIVE',  'registered');
SET IDENTITY_INSERT [dbo].[patients] OFF;
GO

-- 3. Chemists (2)
SET IDENTITY_INSERT [dbo].[chemists] ON;
INSERT INTO [dbo].[chemists] ([chemistID],[name],[contact],[email]) VALUES
(1,'Deepa Thomas','9700001001','deepa.thomas@clinicx.com'),
(2,'Suresh Menon','9700002002','suresh.menon@clinicx.com');
SET IDENTITY_INSERT [dbo].[chemists] OFF;
GO

-- 4. Suppliers (3)
SET IDENTITY_INSERT [dbo].[suppliers] ON;
INSERT INTO [dbo].[suppliers] ([supplierID],[name],[address],[contact],[email]) VALUES
(1,'MediSupply Co.',  '101 Industrial Zone, Mumbai','9600001001','orders@medisupply.com'),
(2,'PharmaLink Ltd.', '202 Trade Park, Delhi',      '9600002002','contact@pharmalink.com'),
(3,'HealthDist India','303 Warehouse Ave, Chennai', '9600003003','sales@healthdist.com');
SET IDENTITY_INSERT [dbo].[suppliers] OFF;
GO

-- 5. Drugs (10)  —  Stock IN ('YES','NO')
SET IDENTITY_INSERT [dbo].[drugs] ON;
INSERT INTO [dbo].[drugs] ([drugID],[name],[description],[price],[Stock],[expiry]) VALUES
(1, 'Paracetamol 500mg', 'Analgesic and antipyretic tablet for fever and mild pain',         12.50,'YES','2027-06-30'),
(2, 'Amoxicillin 250mg', 'Broad-spectrum antibiotic for bacterial infections',               45.00,'YES','2026-12-31'),
(3, 'Ibuprofen 400mg',   'NSAID for pain, inflammation and fever reduction',                 18.75,'YES','2027-03-31'),
(4, 'Omeprazole 20mg',   'Proton pump inhibitor for acid reflux and ulcers',                 35.00,'YES','2026-09-30'),
(5, 'Cetirizine 10mg',   'Antihistamine for allergy relief and hay fever',                   22.00,'YES','2027-01-31'),
(6, 'Metformin 500mg',   'Oral antidiabetic for type 2 diabetes management',                 30.00,'YES','2026-08-31'),
(7, 'Atorvastatin 10mg', 'Statin for lowering cholesterol and cardiovascular risk',          55.00,'YES','2027-05-31'),
(8, 'Azithromycin 500mg','Macrolide antibiotic for respiratory and skin infections',         85.00,'YES','2026-11-30'),
(9, 'Losartan 50mg',     'Angiotensin receptor blocker for hypertension management',         42.00,'YES','2027-02-28'),
(10,'Vitamin D3 1000IU', 'Supplement for bone health and immune system support',             60.00,'NO', '2028-12-31');
SET IDENTITY_INSERT [dbo].[drugs] OFF;
GO

-- 6. Symptoms (33 across 7 categories)
INSERT INTO [dbo].[symptoms] ([symptomName],[Category]) VALUES
('Fever','General'),('Fatigue','General'),('Chills','General'),('Night Sweats','General'),
('Weight Loss','General'),('Loss of Appetite','General'),
('Cough','Respiratory'),('Shortness of Breath','Respiratory'),('Wheezing','Respiratory'),
('Chest Pain','Respiratory'),('Sore Throat','Respiratory'),('Runny Nose','Respiratory'),
('Nausea','Gastrointestinal'),('Vomiting','Gastrointestinal'),('Diarrhea','Gastrointestinal'),
('Abdominal Pain','Gastrointestinal'),('Bloating','Gastrointestinal'),('Constipation','Gastrointestinal'),
('Headache','Neurological'),('Dizziness','Neurological'),('Confusion','Neurological'),
('Memory Loss','Neurological'),('Numbness','Neurological'),
('Joint Pain','Musculoskeletal'),('Muscle Weakness','Musculoskeletal'),('Back Pain','Musculoskeletal'),
('Swelling in Joints','Musculoskeletal'),
('Rash','Dermatological'),('Itching','Dermatological'),('Skin Discoloration','Dermatological'),
('Palpitations','Cardiovascular'),('Swollen Legs','Cardiovascular'),('High Blood Pressure','Cardiovascular');
GO

-- 7. Users — Admin + all role credentials
--    Physician/Chemist/Supplier: first4chars@ClinicB / first4chars+ddMM
--    Patient: (nameLen-1)@ClinicB / (nameLen-1)ddMM
SET IDENTITY_INSERT [dbo].[User] ON;
INSERT INTO [dbo].[User] ([UserId],[UserName],[Password],[Role],[ReferenceId]) VALUES
(1, 'admin',        'admin@123','Admin',    0),
(2, 'Arju@ClinicB', 'Arju0101', 'physician',1),
(3, 'Priy@ClinicB', 'Priy0101', 'physician',2),
(4, 'Ravi@ClinicB', 'Ravi0101', 'physician',3),
(5, 'Suni@ClinicB', 'Suni0101', 'physician',4),
(6, 'Anil@ClinicB', 'Anil0101', 'physician',5),
(7, '9@ClinicB',    '90101',    'patient',  1),
(8, '10@ClinicB',   '100101',   'patient',  2),
(9, '11@ClinicB',   '110101',   'patient',  3),
(10,'11@ClinicB2',  '110101',   'patient',  4),
(11,'11@ClinicB3',  '110101',   'patient',  5),
(12,'13@ClinicB',   '130101',   'patient',  6),
(13,'Deep@ClinicB', 'Deep0101', 'chemist',  1),
(14,'Sure@ClinicB', 'Sure0101', 'chemist',  2),
(15,'Medi@ClinicB', 'Medi0101', 'supplier', 1),
(16,'Phar@ClinicB', 'Phar0101', 'supplier', 2),
(17,'Heal@ClinicB', 'Heal0101', 'supplier', 3);
SET IDENTITY_INSERT [dbo].[User] OFF;
GO

-- 8. Appointments (8)  —  Status IN ('PENDING','CONFIRMED','COMPLETED')
SET IDENTITY_INSERT [dbo].[Appointment] ON;
INSERT INTO [dbo].[Appointment] ([AppointmentID],[patientID],[physicianID],[AppointmentDate],[Criticality],[Reason],[Note],[Status],[ScheduleDateTime]) VALUES
(1,1,1,'2024-11-10','MED', 'Persistent fever and body ache',       'Patient reports 3 days of fever above 101F', 'CONFIRMED','2024-11-10 09:00:00'),
(2,2,2,'2024-11-12','HIGH','Chest pain and shortness of breath',   'Possible cardiac event; ECG ordered',        'CONFIRMED','2024-11-12 10:30:00'),
(3,3,1,'2024-11-15','LOW', 'Routine check-up',                     'Annual health review',                       'CONFIRMED','2024-11-15 11:00:00'),
(4,4,3,'2024-11-18','MED', 'Severe headache and dizziness',        'Recurring migraines for past 2 weeks',       'CONFIRMED','2024-11-18 14:00:00'),
(5,1,4,'2024-12-01','LOW', 'Skin rash on forearms',                'Possible allergic reaction to detergent',    'CONFIRMED','2024-12-01 09:30:00'),
(6,6,2,'2024-12-05','HIGH','High blood pressure episode',          'BP reading 180/110 at home',                 'CONFIRMED','2024-12-05 10:00:00'),
(7,3,5,'2025-01-10','MED', 'Knee pain after exercise',             'Sports injury suspected',                    'PENDING',  NULL),
(8,5,1,'2025-01-15','LOW', 'Follow-up consultation',               'Post-treatment review for viral infection',  'PENDING',  NULL);
SET IDENTITY_INSERT [dbo].[Appointment] OFF;
GO

-- 9. Advice (6 — one per CONFIRMED appointment)
SET IDENTITY_INSERT [dbo].[advice] ON;
INSERT INTO [dbo].[advice] ([adviceID],[AppointmentID],[advice]) VALUES
(1,1,'Rest for 3 days, increase fluid intake. Monitor temperature every 6 hours. Return if fever exceeds 103F.'),
(2,2,'Immediate cardiology referral. Avoid strenuous activity. Restrict sodium intake. Follow up in 48 hours.'),
(3,3,'All vitals normal. Continue current lifestyle. Recommend annual blood panel and cholesterol screening.'),
(4,4,'Possible tension migraine. Avoid screen exposure and loud environments. Maintain sleep schedule.'),
(5,5,'Contact dermatitis identified. Switch to fragrance-free detergent. Apply cold compress to affected area.'),
(6,6,'Hypertensive episode. Strict low-salt diet. Daily BP monitoring. Reduce stress and caffeine intake.');
SET IDENTITY_INSERT [dbo].[advice] OFF;
GO

-- 10. Prescriptions (10)
SET IDENTITY_INSERT [dbo].[prescription] ON;
INSERT INTO [dbo].[prescription] ([prescriptionID],[adviceID],[drugID],[dosage],[note]) VALUES
(1, 1,1, '1 tablet every 6 hours after meals',                          'Do not exceed 4 tablets per day'),
(2, 1,3, '1 tablet twice daily with food',                              'Take with a full glass of water; avoid on empty stomach'),
(3, 2,7, '1 tablet every night before bed',                             'Monitor for muscle pain; report immediately if present'),
(4, 2,9, '1 tablet once daily in the morning',                          'Do not stop abruptly; taper under physician supervision'),
(5, 3,10,'1 capsule daily with breakfast',                              'Take with a fatty meal for best absorption'),
(6, 4,3, '1 tablet at onset of headache, repeat after 8 hrs if needed','Max 3 tablets per day; discontinue if GI discomfort'),
(7, 4,5, '1 tablet at bedtime',                                         'May cause drowsiness; avoid driving after dose'),
(8, 5,5, '1 tablet once daily for 7 days',                              'Avoid alcohol during course; apply calamine lotion topically'),
(9, 6,9, '1 tablet once daily in the morning',                          'Track daily BP readings; maintain a log'),
(10,6,4, '1 capsule 30 minutes before breakfast',                       'Protects stomach lining; take consistently at same time');
SET IDENTITY_INSERT [dbo].[prescription] OFF;
GO

-- 11. PatientSymptoms (19)
SET IDENTITY_INSERT [dbo].[PatientSymptoms] ON;
INSERT INTO [dbo].[PatientSymptoms] ([PatientSymptomID],[PatientID],[SymptomID]) VALUES
(1,1,1),(2,1,2),(3,1,7),(4,1,19),   -- Rahul: Fever,Fatigue,Cough,Headache
(5,2,10),(6,2,31),(7,2,8),           -- Meena: ChestPain,Palpitations,Shortness of Breath
(8,3,26),(9,3,25),(10,3,2),          -- Sanjay: BackPain,JointPain,Fatigue
(11,4,19),(12,4,20),(13,4,13),       -- Lakshmi: Headache,Dizziness,Nausea
(14,5,1),(15,5,7),(16,5,11),         -- Vikram: Fever,Cough,SoreThroat
(17,6,28),(18,6,29),(19,6,32);       -- Ananya: Rash,Itching,SwollenLegs
SET IDENTITY_INSERT [dbo].[PatientSymptoms] OFF;
GO

-- 12. Patient History (12 — 2 per patient)
SET IDENTITY_INSERT [dbo].[patientHistory] ON;
INSERT INTO [dbo].[patientHistory] ([historyID],[patientID],[artifacts],[notes]) VALUES
(1, 1,'Blood Test Report Nov 2024',   'CBC normal; slight elevation in WBC count'),
(2, 1,'X-Ray Chest Nov 2024',         'No abnormalities detected in lung fields'),
(3, 2,'ECG Report Nov 2024',          'Minor ST-segment changes; referred to cardiologist'),
(4, 2,'Echo Cardiogram Dec 2024',     'EF 55%, mild left ventricular hypertrophy noted'),
(5, 3,'MRI Knee Jan 2025',            'Grade 1 medial meniscal tear identified'),
(6, 3,'Blood Sugar Report Nov 2024',  'Fasting glucose 98 mg/dL — within normal range'),
(7, 4,'MRI Brain Nov 2024',           'No structural lesions; migraine diagnosis confirmed'),
(8, 4,'Thyroid Profile Oct 2024',     'TSH 2.1 mIU/L — normal'),
(9, 5,'COVID Antigen Test Jan 2025',  'Negative result; viral fever resolved'),
(10,5,'Pulse Oximetry Record',        'SpO2 maintained above 96% throughout illness'),
(11,6,'Allergy Patch Test Dec 2024',  'Positive reaction to nickel and fragrance compounds'),
(12,6,'Blood Pressure Log Dec 2024',  'Average readings: 178/108 over 7-day monitoring period');
SET IDENTITY_INSERT [dbo].[patientHistory] OFF;
GO

-- 13. Patient Reports (12 — 2 per patient)
SET IDENTITY_INSERT [dbo].[patientReports] ON;
INSERT INTO [dbo].[patientReports] ([reportID],[patientID],[reportType],[reportDate],[reportDetails]) VALUES
(1, 1,'Blood Test',    '2024-11-08','Haemoglobin: 13.5 g/dL, WBC: 11,200/uL (elevated), Platelets: 225,000/uL. Mild leukocytosis suggesting infection.'),
(2, 1,'Chest X-Ray',  '2024-11-09','PA view clear. No pleural effusion or consolidation. Heart size normal.'),
(3, 2,'ECG',          '2024-11-12','Sinus rhythm. HR: 88 bpm. ST depression 1mm in leads V4-V6. Repeat advised.'),
(4, 2,'Echocardiogram','2024-11-15','Ejection fraction 55%. Diastolic dysfunction grade 1. No pericardial effusion.'),
(5, 3,'MRI Knee',     '2025-01-08','Mild medial meniscal tear Grade 1. Minimal joint effusion. No ligament tear.'),
(6, 3,'Lipid Profile','2024-11-14','Total cholesterol: 198 mg/dL, LDL: 118 mg/dL, HDL: 52 mg/dL, TG: 140 mg/dL.'),
(7, 4,'MRI Brain',    '2024-11-17','No intracranial mass or bleed. Mild periventricular white matter changes noted.'),
(8, 4,'Thyroid Panel','2024-10-20','TSH: 2.1, T3: 1.2 ng/mL, T4: 8.5 ug/dL. All within normal reference ranges.'),
(9, 5,'Rapid Antigen','2025-01-12','SARS-CoV-2 Antigen: Negative. Influenza A/B: Negative. Viral fever — symptomatic care.'),
(10,5,'Oxygen Levels','2025-01-13','SpO2 readings: 97%, 98%, 96%, 97% over 4 consecutive days. No supplemental oxygen needed.'),
(11,6,'Allergy Test', '2024-12-03','Patch test 48hr read: Nickel (++), Fragrance mix (++), Cobalt (+). Avoid identified allergens.'),
(12,6,'BP Monitoring','2024-12-04','BP log (7 days): Avg 178/108 mmHg. Hypertension Stage 2 confirmed. Medication initiated.');
SET IDENTITY_INSERT [dbo].[patientReports] OFF;
GO

-- 14. Purchase Order Headers (3)
SET IDENTITY_INSERT [dbo].[POHeader] ON;
INSERT INTO [dbo].[POHeader] ([PoID],[PODate],[SupplierId],[Description]) VALUES
(1,'2024-11-01 10:00:00',1,'Monthly restock of analgesics and antibiotics'),
(2,'2024-11-20 11:30:00',2,'Cardiac and diabetic medication replenishment'),
(3,'2024-12-10 09:00:00',3,'Vitamin supplements and allergy medication order');
SET IDENTITY_INSERT [dbo].[POHeader] OFF;
GO

-- 15. PO Drug Lines (9)  —  orderStatus IN ('Pending','Accepted','Rejected','Supplied')
INSERT INTO [dbo].[PODrugLine] ([POId],[DrugId],[Qty],[Rate],[orderStatus]) VALUES
(1,1,500,10.00,'Supplied'),(1,2,200,40.00,'Supplied'),(1,3,300,16.00,'Accepted'),
(2,6,400,28.00,'Supplied'),(2,7,150,50.00,'Pending'), (2,9,250,38.00,'Accepted'),
(3,10,300,55.00,'Pending'),(3,5,200,20.00,'Pending'), (3,4,150,32.00,'Rejected');
GO

-- ============================================================
-- PART 7 — VERIFICATION SUMMARY
-- ============================================================
SELECT 'physicians'    AS [Table], COUNT(*) AS [Rows] FROM [dbo].[physicians]     UNION ALL
SELECT 'patients',               COUNT(*)              FROM [dbo].[patients]       UNION ALL
SELECT 'chemists',               COUNT(*)              FROM [dbo].[chemists]       UNION ALL
SELECT 'suppliers',              COUNT(*)              FROM [dbo].[suppliers]      UNION ALL
SELECT 'drugs',                  COUNT(*)              FROM [dbo].[drugs]          UNION ALL
SELECT 'symptoms',               COUNT(*)              FROM [dbo].[symptoms]       UNION ALL
SELECT 'User',                   COUNT(*)              FROM [dbo].[User]           UNION ALL
SELECT 'Appointment',            COUNT(*)              FROM [dbo].[Appointment]    UNION ALL
SELECT 'advice',                 COUNT(*)              FROM [dbo].[advice]         UNION ALL
SELECT 'prescription',           COUNT(*)              FROM [dbo].[prescription]   UNION ALL
SELECT 'PatientSymptoms',        COUNT(*)              FROM [dbo].[PatientSymptoms]UNION ALL
SELECT 'patientHistory',         COUNT(*)              FROM [dbo].[patientHistory] UNION ALL
SELECT 'patientReports',         COUNT(*)              FROM [dbo].[patientReports] UNION ALL
SELECT 'POHeader',               COUNT(*)              FROM [dbo].[POHeader]       UNION ALL
SELECT 'PODrugLine',             COUNT(*)              FROM [dbo].[PODrugLine]
ORDER BY [Table];
GO
