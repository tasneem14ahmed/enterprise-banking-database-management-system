-- =========================================================
-- Enterprise Banking Management System
-- MySQL 8.0
-- Author : Ahmed AlKohly
-- =========================================================

DROP DATABASE IF EXISTS EnterpriseBankDB;

CREATE DATABASE EnterpriseBankDB
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE EnterpriseBankDB;

SET FOREIGN_KEY_CHECKS = 0;

-- =========================================================
-- TABLE : Branches
-- =========================================================

CREATE TABLE Branches (

    branch_id INT AUTO_INCREMENT PRIMARY KEY,

    branch_name VARCHAR(100) NOT NULL,

    city VARCHAR(80) NOT NULL,

    address VARCHAR(255) NOT NULL,

    phone VARCHAR(20) UNIQUE,

    email VARCHAR(120) UNIQUE,

    manager_name VARCHAR(100),

    opening_date DATE,

    status ENUM('Active','Closed','Maintenance')
    DEFAULT 'Active',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- =========================================================
-- TABLE : Employees
-- =========================================================

CREATE TABLE Employees(

    employee_id INT AUTO_INCREMENT PRIMARY KEY,

    first_name VARCHAR(50) NOT NULL,

    last_name VARCHAR(50) NOT NULL,

    gender ENUM('Male','Female'),

    birth_date DATE,

    national_id VARCHAR(30) UNIQUE,

    email VARCHAR(120) UNIQUE,

    phone VARCHAR(20) UNIQUE,

    position VARCHAR(100),

    salary DECIMAL(12,2),

    hire_date DATE,

    branch_id INT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_employee_branch
    FOREIGN KEY(branch_id)

    REFERENCES Branches(branch_id)

    ON UPDATE CASCADE

    ON DELETE SET NULL

);

-- =========================================================
-- TABLE : Customers
-- =========================================================

CREATE TABLE Customers(

    customer_id INT AUTO_INCREMENT PRIMARY KEY,

    first_name VARCHAR(50) NOT NULL,

    last_name VARCHAR(50) NOT NULL,

    gender ENUM('Male','Female'),

    birth_date DATE,

    national_id VARCHAR(30) UNIQUE,

    email VARCHAR(120) UNIQUE,

    phone VARCHAR(20),

    city VARCHAR(80),

    address VARCHAR(255),

    registration_date DATE,

    customer_status ENUM('Active','Blocked','Inactive')
    DEFAULT 'Active',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- =========================================================
-- TABLE : AccountTypes
-- =========================================================

CREATE TABLE AccountTypes(

    account_type_id INT AUTO_INCREMENT PRIMARY KEY,

    account_name VARCHAR(50) UNIQUE,

    minimum_balance DECIMAL(12,2),

    monthly_fee DECIMAL(10,2),

    interest_rate DECIMAL(5,2),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);
-- =========================================================
-- TABLE : Accounts
-- =========================================================

CREATE TABLE Accounts (

    account_id INT AUTO_INCREMENT PRIMARY KEY,

    account_number VARCHAR(25) UNIQUE NOT NULL,

    customer_id INT NOT NULL,

    account_type_id INT NOT NULL,

    branch_id INT NOT NULL,

    balance DECIMAL(15,2) DEFAULT 0.00,

    currency ENUM('IQD','USD','EUR') DEFAULT 'IQD',

    status ENUM('Active','Frozen','Closed')
    DEFAULT 'Active',

    opened_date DATE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_account_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

    CONSTRAINT fk_account_type
    FOREIGN KEY(account_type_id)
    REFERENCES AccountTypes(account_type_id)
    ON UPDATE CASCADE,

    CONSTRAINT fk_account_branch
    FOREIGN KEY(branch_id)
    REFERENCES Branches(branch_id)
    ON UPDATE CASCADE

);

-- =========================================================
-- TABLE : Cards
-- =========================================================

CREATE TABLE Cards(

    card_id INT AUTO_INCREMENT PRIMARY KEY,

    account_id INT NOT NULL,

    card_number VARCHAR(20) UNIQUE,

    card_type ENUM('Debit','Credit'),

    issue_date DATE,

    expiry_date DATE,

    cvv CHAR(3),

    daily_limit DECIMAL(12,2),

    card_status ENUM(
        'Active',
        'Blocked',
        'Expired'
    ) DEFAULT 'Active',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_card_account
    FOREIGN KEY(account_id)
    REFERENCES Accounts(account_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE

);

-- =========================================================
-- TABLE : Transactions
-- =========================================================

CREATE TABLE Transactions(

    transaction_id INT AUTO_INCREMENT PRIMARY KEY,

    account_id INT NOT NULL,

    transaction_type ENUM(
        'Deposit',
        'Withdrawal',
        'Transfer',
        'Payment'
    ),

    amount DECIMAL(15,2),

    transaction_date DATETIME,

    description VARCHAR(255),

    reference_number VARCHAR(40) UNIQUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_transaction_account
    FOREIGN KEY(account_id)
    REFERENCES Accounts(account_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE

);
-- =========================================================
-- TABLE : Loans
-- =========================================================

CREATE TABLE Loans (

    loan_id INT AUTO_INCREMENT PRIMARY KEY,

    customer_id INT NOT NULL,

    branch_id INT NOT NULL,

    loan_number VARCHAR(30) UNIQUE,

    loan_type ENUM(
        'Personal',
        'Home',
        'Car',
        'Business',
        'Education'
    ),

    amount DECIMAL(15,2) NOT NULL,

    interest_rate DECIMAL(5,2),

    duration_months INT,

    start_date DATE,

    end_date DATE,

    remaining_balance DECIMAL(15,2),

    loan_status ENUM(
        'Pending',
        'Approved',
        'Rejected',
        'Completed'
    ) DEFAULT 'Pending',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_loan_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON UPDATE CASCADE,

    CONSTRAINT fk_loan_branch
    FOREIGN KEY(branch_id)
    REFERENCES Branches(branch_id)
    ON UPDATE CASCADE

);

-- =========================================================
-- TABLE : LoanPayments
-- =========================================================

CREATE TABLE LoanPayments (

    payment_id INT AUTO_INCREMENT PRIMARY KEY,

    loan_id INT NOT NULL,

    payment_date DATE,

    amount DECIMAL(15,2),

    payment_method ENUM(
        'Cash',
        'Card',
        'Transfer'
    ),

    employee_id INT,

    notes VARCHAR(255),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_loan
    FOREIGN KEY(loan_id)
    REFERENCES Loans(loan_id)
    ON DELETE CASCADE,

    CONSTRAINT fk_payment_employee
    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
    ON DELETE SET NULL

);

-- =========================================================
-- TABLE : ATMTransactions
-- =========================================================

CREATE TABLE ATMTransactions (

    atm_transaction_id INT AUTO_INCREMENT PRIMARY KEY,

    account_id INT NOT NULL,

    card_id INT NOT NULL,

    atm_location VARCHAR(150),

    city VARCHAR(80),

    transaction_type ENUM(
        'Withdrawal',
        'Deposit',
        'Balance Inquiry'
    ),

    amount DECIMAL(15,2),

    transaction_datetime DATETIME,

    atm_status ENUM(
        'Success',
        'Failed'
    ) DEFAULT 'Success',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_atm_account
    FOREIGN KEY(account_id)
    REFERENCES Accounts(account_id)
    ON DELETE CASCADE,

    CONSTRAINT fk_atm_card
    FOREIGN KEY(card_id)
    REFERENCES Cards(card_id)
    ON DELETE CASCADE

);
-- =========================================================
-- TABLE : Beneficiaries
-- =========================================================

CREATE TABLE Beneficiaries (

    beneficiary_id INT AUTO_INCREMENT PRIMARY KEY,

    customer_id INT NOT NULL,

    beneficiary_name VARCHAR(100) NOT NULL,

    bank_name VARCHAR(100) NOT NULL,

    account_number VARCHAR(30) NOT NULL,

    iban VARCHAR(40),

    relationship_type ENUM(
        'Family',
        'Friend',
        'Business',
        'Other'
    ) DEFAULT 'Other',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_beneficiary_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE

);

-- =========================================================
-- TABLE : Notifications
-- =========================================================

CREATE TABLE Notifications (

    notification_id INT AUTO_INCREMENT PRIMARY KEY,

    customer_id INT NOT NULL,

    title VARCHAR(150),

    message TEXT,

    notification_type ENUM(
        'Transaction',
        'Loan',
        'Card',
        'Security',
        'General'
    ),

    is_read BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_notification_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON DELETE CASCADE

);

-- =========================================================
-- TABLE : LoginHistory
-- =========================================================

CREATE TABLE LoginHistory (

    login_id INT AUTO_INCREMENT PRIMARY KEY,

    customer_id INT NOT NULL,

    login_time DATETIME,

    logout_time DATETIME,

    ip_address VARCHAR(50),

    device_name VARCHAR(100),

    operating_system VARCHAR(80),

    browser VARCHAR(80),

    login_status ENUM(
        'Success',
        'Failed'
    ) DEFAULT 'Success',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_login_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON DELETE CASCADE

);
-- =========================================================
-- TABLE : ExchangeRates
-- =========================================================

CREATE TABLE ExchangeRates (

    rate_id INT AUTO_INCREMENT PRIMARY KEY,

    base_currency CHAR(3) NOT NULL,

    target_currency CHAR(3) NOT NULL,

    exchange_rate DECIMAL(12,6) NOT NULL,

    effective_date DATE NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- =========================================================
-- TABLE : AuditLogs
-- =========================================================

CREATE TABLE AuditLogs (

    log_id INT AUTO_INCREMENT PRIMARY KEY,

    table_name VARCHAR(100) NOT NULL,

    operation_type ENUM(
        'INSERT',
        'UPDATE',
        'DELETE'
    ) NOT NULL,

    record_id INT,

    performed_by VARCHAR(100),

    operation_datetime DATETIME,

    description TEXT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- =========================================================
-- TABLE : SecurityQuestions
-- =========================================================

CREATE TABLE SecurityQuestions (

    question_id INT AUTO_INCREMENT PRIMARY KEY,

    customer_id INT NOT NULL,

    question VARCHAR(255) NOT NULL,

    answer VARCHAR(255) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_security_customer
    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
    ON DELETE CASCADE

);

-- =========================================================
-- TABLE : EmployeeAttendance
-- =========================================================

CREATE TABLE EmployeeAttendance (

    attendance_id INT AUTO_INCREMENT PRIMARY KEY,

    employee_id INT NOT NULL,

    attendance_date DATE NOT NULL,

    check_in TIME,

    check_out TIME,

    attendance_status ENUM(
        'Present',
        'Absent',
        'Late',
        'Leave'
    ) DEFAULT 'Present',

    notes VARCHAR(255),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_attendance_employee
    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
    ON DELETE CASCADE

);

-- =========================================================
-- INDEXES
-- =========================================================

CREATE INDEX idx_customer_name
ON Customers(last_name, first_name);

CREATE INDEX idx_account_number
ON Accounts(account_number);

CREATE INDEX idx_transaction_date
ON Transactions(transaction_date);

CREATE INDEX idx_loan_customer
ON Loans(customer_id);

CREATE INDEX idx_card_number
ON Cards(card_number);

CREATE INDEX idx_employee_branch
ON Employees(branch_id);

CREATE INDEX idx_branch_city
ON Branches(city);

CREATE INDEX idx_customer_email
ON Customers(email);
USE EnterpriseBankDB;

INSERT INTO Branches
(branch_name, city, address, phone, email, manager_name, opening_date, status)
VALUES

('Main Branch','Baghdad','Al Mansour','0771000001','main@ebank.com','Ahmed Hassan','2015-01-01','Active'),
('Karrada Branch','Baghdad','Karrada','0771000002','karrada@ebank.com','Ali Kareem','2015-03-15','Active'),
('Basra Center','Basra','Al Ashar','0771000003','basra@ebank.com','Sara Mohammed','2016-02-18','Active'),
('Mosul Branch','Mosul','University Road','0771000004','mosul@ebank.com','Mustafa Omar','2016-05-10','Active'),
('Erbil Branch','Erbil','100 Meter Road','0771000005','erbil@ebank.com','Noor Sami','2017-01-20','Active'),
('Najaf Branch','Najaf','City Center','0771000006','najaf@ebank.com','Fatima Karim','2017-06-18','Active'),
('Karbala Branch','Karbala','Al Hussein Street','0771000007','karbala@ebank.com','Omar Fadel','2018-03-11','Active'),
('Sulaymaniyah Branch','Sulaymaniyah','Salim Street','0771000008','suli@ebank.com','Rana Saad','2018-07-22','Active'),
('Duhok Branch','Duhok','Downtown','0771000009','duhok@ebank.com','Huda Salman','2019-01-17','Active'),
('Kirkuk Branch','Kirkuk','Shorja','0771000010','kirkuk@ebank.com','Yousef Khalid','2019-04-01','Active'),

('Ramadi Branch','Ramadi','17 Street','0771000011','ramadi@ebank.com','Mahdi Ahmed','2020-01-05','Active'),
('Fallujah Branch','Fallujah','Center','0771000012','fallujah@ebank.com','Aya Hussein','2020-03-09','Active'),
('Tikrit Branch','Tikrit','Main Road','0771000013','tikrit@ebank.com','Qasim Nabil','2020-05-14','Active'),
('Samarra Branch','Samarra','Old City','0771000014','samarra@ebank.com','Mariam Taha','2020-08-16','Active'),
('Nasiriyah Branch','Nasiriyah','Haboubi','0771000015','nasiriyah@ebank.com','Reem Ahmed','2021-01-01','Active'),
('Diwaniyah Branch','Diwaniyah','Downtown','0771000016','diwaniyah@ebank.com','Laith Anwar','2021-03-08','Active'),
('Kut Branch','Kut','Center','0771000017','kut@ebank.com','Sajad Ali','2021-06-12','Active'),
('Amarah Branch','Amarah','Market Road','0771000018','amarah@ebank.com','Bashar Raad','2021-09-10','Active'),
('Baqubah Branch','Baqubah','City Center','0771000019','baqubah@ebank.com','Zainab Ali','2022-02-15','Active'),
('Hillah Branch','Hillah','Babylon Street','0771000020','hillah@ebank.com','Hassan Tariq','2022-04-19','Active'),

('Sinjar Branch','Sinjar','West Road','0771000021','sinjar@ebank.com','Rasha Nabil','2022-06-01','Active'),
('Zakho Branch','Zakho','Border Road','0771000022','zakho@ebank.com','Adnan Kareem','2022-07-13','Active'),
('Akre Branch','Akre','Main Street','0771000023','akre@ebank.com','Ali Hassan','2022-09-21','Active'),
('Chamchamal Branch','Chamchamal','Center','0771000024','cham@ebank.com','Noor Ahmed','2023-01-17','Active'),
('Halabja Branch','Halabja','City Center','0771000025','halabja@ebank.com','Mohammed Ali','2023-03-22','Active'),
('Balad Branch','Balad','Market Street','0771000026','balad@ebank.com','Mustafa Kareem','2023-05-09','Active'),
('Khanaqin Branch','Khanaqin','Downtown','0771000027','khanaqin@ebank.com','Ahmed Sami','2023-08-05','Active'),
('Rutba Branch','Rutba','Highway Road','0771000028','rutba@ebank.com','Sara Ahmed','2024-01-10','Active'),
('Qaim Branch','Al-Qaim','Main Road','0771000029','qaim@ebank.com','Omar Mahmood','2024-03-11','Active'),
('Makhmur Branch','Makhmur','Center','0771000030','makhmur@ebank.com','Hussein Kareem','2024-05-01','Active');
INSERT INTO Employees
(first_name,last_name,gender,birth_date,national_id,email,phone,position,salary,hire_date,branch_id)
VALUES

('Ahmed','Hassan','Male','1985-05-12','EMP00001','ahmed.hassan@ebank.com','0783000001','Branch Manager',3200,'2018-01-01',1),

('Ali','Kareem','Male','1987-03-18','EMP00002','ali.kareem@ebank.com','0783000002','Accountant',1800,'2019-02-11',2),

('Sara','Mohammed','Female','1990-06-22','EMP00003','sara.m@ebank.com','0783000003','Customer Service',1500,'2020-03-14',3),

('Mustafa','Omar','Male','1988-07-10','EMP00004','mustafa.o@ebank.com','0783000004','Cashier',1400,'2019-05-20',4),

('Noor','Sami','Female','1993-08-09','EMP00005','noor.s@ebank.com','0783000005','Loan Officer',2100,'2021-02-18',5),

('Fatima','Karim','Female','1992-09-01','EMP00006','fatima.k@ebank.com','0783000006','HR Officer',1900,'2020-08-01',6),

('Omar','Fadel','Male','1986-04-16','EMP00007','omar.f@ebank.com','0783000007','IT Support',2200,'2018-10-12',7),

('Rana','Saad','Female','1991-12-20','EMP00008','rana.s@ebank.com','0783000008','Customer Service',1500,'2022-01-17',8),

('Huda','Salman','Female','1994-01-15','EMP00009','huda.s@ebank.com','0783000009','Cashier',1450,'2021-06-06',9),

('Yousef','Khalid','Male','1989-03-27','EMP00010','yousef.k@ebank.com','0783000010','Auditor',2600,'2019-11-01',10),

('Mahdi','Ahmed','Male','1990-05-19','EMP00011','mahdi.a@ebank.com','0783000011','Accountant',1800,'2020-07-15',11),

('Aya','Hussein','Female','1995-06-14','EMP00012','aya.h@ebank.com','0783000012','Cashier',1450,'2022-04-01',12),

('Qasim','Nabil','Male','1988-02-11','EMP00013','qasim.n@ebank.com','0783000013','Security Officer',1300,'2018-09-08',13),

('Mariam','Taha','Female','1993-11-07','EMP00014','mariam.t@ebank.com','0783000014','Customer Service',1500,'2023-01-20',14),

('Reem','Ahmed','Female','1992-08-05','EMP00015','reem.a@ebank.com','0783000015','HR Officer',1900,'2020-12-18',15),

('Laith','Anwar','Male','1987-10-09','EMP00016','laith.a@ebank.com','0783000016','IT Support',2200,'2019-03-30',16),

('Sajad','Ali','Male','1991-04-01','EMP00017','sajad.a@ebank.com','0783000017','Cashier',1450,'2022-05-14',17),

('Bashar','Raad','Male','1986-12-25','EMP00018','bashar.r@ebank.com','0783000018','Branch Manager',3200,'2018-02-10',18),

('Zainab','Ali','Female','1994-06-13','EMP00019','zainab.a@ebank.com','0783000019','Loan Officer',2100,'2021-08-11',19),

('Hassan','Tariq','Male','1985-09-17','EMP00020','hassan.t@ebank.com','0783000020','Auditor',2600,'2017-07-07',20),

('Rasha','Nabil','Female','1996-02-09','EMP00021','rasha.n@ebank.com','0783000021','Cashier',1450,'2023-03-01',21),

('Adnan','Kareem','Male','1990-01-11','EMP00022','adnan.k@ebank.com','0783000022','Accountant',1800,'2022-02-02',22),

('Mohammed','Ali','Male','1988-08-15','EMP00023','mohammed.a@ebank.com','0783000023','IT Support',2200,'2019-09-09',23),

('Noor','Ahmed','Female','1995-05-23','EMP00024','noor.a@ebank.com','0783000024','Customer Service',1500,'2023-01-08',24),

('Mustafa','Kareem','Male','1992-03-03','EMP00025','mustafa.k@ebank.com','0783000025','Loan Officer',2100,'2020-10-20',25),

('Ahmed','Sami','Male','1989-09-29','EMP00026','ahmed.s@ebank.com','0783000026','Cashier',1450,'2021-11-11',26),

('Sara','Ahmed','Female','1994-07-18','EMP00027','sara.a@ebank.com','0783000027','HR Officer',1900,'2022-07-21',27),

('Omar','Mahmood','Male','1986-06-06','EMP00028','omar.m@ebank.com','0783000028','Auditor',2600,'2018-04-14',28),

('Hussein','Kareem','Male','1993-10-15','EMP00029','hussein.k@ebank.com','0783000029','Security Officer',1300,'2023-05-17',29),

('Lina','Saif','Female','1997-12-01','EMP00030','lina.s@ebank.com','0783000030','Customer Service',1500,'2024-01-10',30);
INSERT INTO Employees
(first_name,last_name,gender,birth_date,national_id,email,phone,position,salary,hire_date,branch_id)
VALUES

('Amir','Salih','Male','1992-04-11','EMP00031','amir.salih@ebank.com','0783000031','Cashier',1450,'2022-02-15',1),

('Zahraa','Hadi','Female','1995-08-14','EMP00032','zahraa.hadi@ebank.com','0783000032','Customer Service',1550,'2023-01-12',2),

('Haider','Nasser','Male','1990-09-20','EMP00033','haider.nasser@ebank.com','0783000033','Accountant',1850,'2020-07-19',3),

('Dalia','Mahmood','Female','1994-03-18','EMP00034','dalia.mahmood@ebank.com','0783000034','Loan Officer',2200,'2022-03-09',4),

('Ali','Jasim','Male','1988-11-08','EMP00035','ali.jasim@ebank.com','0783000035','IT Support',2400,'2019-10-01',5),

('Shatha','Faisal','Female','1996-06-30','EMP00036','shatha.faisal@ebank.com','0783000036','Cashier',1450,'2024-01-15',6),

('Mohammed','Saad','Male','1991-05-12','EMP00037','mohammed.saad@ebank.com','0783000037','Auditor',2700,'2021-05-20',7),

('Nour','Khalaf','Female','1993-01-19','EMP00038','nour.khalaf@ebank.com','0783000038','HR Officer',1950,'2022-06-10',8),

('Karrar','Yassin','Male','1989-07-15','EMP00039','karrar.yassin@ebank.com','0783000039','Security Officer',1350,'2019-08-18',9),

('Esraa','Hamid','Female','1997-12-11','EMP00040','esraa.hamid@ebank.com','0783000040','Customer Service',1550,'2024-02-01',10),

('Ahmed','Salem','Male','1990-02-14','EMP00041','ahmed.salem@ebank.com','0783000041','Branch Manager',3400,'2018-03-20',11),

('Raghad','Ali','Female','1995-09-01','EMP00042','raghad.ali@ebank.com','0783000042','Cashier',1450,'2023-07-11',12),

('Mustafa','Yousef','Male','1992-10-28','EMP00043','mustafa.yousef@ebank.com','0783000043','Loan Officer',2200,'2021-09-16',13),

('Marwa','Hassan','Female','1994-05-08','EMP00044','marwa.hassan@ebank.com','0783000044','Customer Service',1550,'2022-11-30',14),

('Salman','Naeem','Male','1987-06-06','EMP00045','salman.naeem@ebank.com','0783000045','Accountant',1850,'2018-06-15',15),

('Haneen','Jabbar','Female','1996-04-17','EMP00046','haneen.jabbar@ebank.com','0783000046','Cashier',1450,'2024-01-21',16),

('Qutaiba','Mahdi','Male','1989-08-12','EMP00047','qutaiba.mahdi@ebank.com','0783000047','IT Support',2400,'2020-04-19',17),

('Rana','Fadel','Female','1993-02-22','EMP00048','rana.fadel@ebank.com','0783000048','HR Officer',1950,'2022-08-08',18),

('Yasir','Adnan','Male','1991-01-01','EMP00049','yasir.adnan@ebank.com','0783000049','Auditor',2700,'2021-01-10',19),

('Ban','Karim','Female','1997-07-09','EMP00050','ban.karim@ebank.com','0783000050','Customer Service',1550,'2024-03-12',20),

('Oday','Saeed','Male','1990-10-10','EMP00051','oday.saeed@ebank.com','0783000051','Loan Officer',2200,'2021-10-05',21),

('Rafal','Maher','Female','1995-03-04','EMP00052','rafal.maher@ebank.com','0783000052','Cashier',1450,'2023-02-28',22),

('Ammar','Hadi','Male','1988-09-25','EMP00053','ammar.hadi@ebank.com','0783000053','Security Officer',1350,'2019-09-14',23),

('Alaa','Sabah','Female','1996-12-18','EMP00054','alaa.sabah@ebank.com','0783000054','Customer Service',1550,'2023-10-17',24),

('Haitham','Ismail','Male','1992-11-11','EMP00055','haitham.ismail@ebank.com','0783000055','Accountant',1850,'2022-05-09',25),

('Shurooq','Talib','Female','1994-01-06','EMP00056','shurooq.talib@ebank.com','0783000056','HR Officer',1950,'2023-04-16',26),

('Zaid','Kadhim','Male','1991-04-23','EMP00057','zaid.kadhim@ebank.com','0783000057','Cashier',1450,'2022-09-13',27),

('Maha','Anwar','Female','1997-08-19','EMP00058','maha.anwar@ebank.com','0783000058','Loan Officer',2200,'2024-02-07',28),

('Saif','Qasim','Male','1989-02-27','EMP00059','saif.qasim@ebank.com','0783000059','IT Support',2400,'2020-11-24',29),

('Yara','Mazin','Female','1995-06-21','EMP00060','yara.mazin@ebank.com','0783000060','Customer Service',1550,'2023-08-01',30);
INSERT INTO Customers
(first_name,last_name,gender,birth_date,national_id,email,phone,city,address,registration_date,customer_status)
VALUES

('Ahmed','Hassan','Male','1995-05-12','CUS00001','ahmed1@gmail.com','0790000001','Baghdad','Al Mansour','2023-01-10','Active'),
('Ali','Kareem','Male','1992-08-14','CUS00002','ali2@gmail.com','0790000002','Basra','Al Ashar','2023-01-12','Active'),
('Sara','Mohammed','Female','1998-02-18','CUS00003','sara3@gmail.com','0790000003','Mosul','University Road','2023-01-15','Active'),
('Noor','Ahmed','Female','1997-07-20','CUS00004','noor4@gmail.com','0790000004','Erbil','100 Meter Road','2023-01-18','Active'),
('Mustafa','Omar','Male','1991-09-11','CUS00005','mustafa5@gmail.com','0790000005','Najaf','Center','2023-01-20','Active'),
('Fatima','Ali','Female','1999-01-09','CUS00006','fatima6@gmail.com','0790000006','Baghdad','Karrada','2023-01-22','Active'),
('Hussein','Mahmood','Male','1990-04-13','CUS00007','hussein7@gmail.com','0790000007','Karbala','Downtown','2023-01-25','Active'),
('Aya','Salim','Female','1996-11-06','CUS00008','aya8@gmail.com','0790000008','Sulaymaniyah','Main Street','2023-01-28','Active'),
('Mahdi','Adnan','Male','1989-03-15','CUS00009','mahdi9@gmail.com','0790000009','Duhok','Center','2023-02-01','Active'),
('Rana','Saad','Female','1994-06-22','CUS00010','rana10@gmail.com','0790000010','Babylon','Al Hillah','2023-02-03','Active'),

('Yousef','Khalid','Male','1993-12-18','CUS00011','yousef11@gmail.com','0790000011','Baghdad','Al Jadriya','2023-02-05','Active'),
('Mariam','Taha','Female','1998-04-05','CUS00012','mariam12@gmail.com','0790000012','Basra','Center','2023-02-07','Active'),
('Qasim','Nabil','Male','1992-10-09','CUS00013','qasim13@gmail.com','0790000013','Najaf','Old City','2023-02-10','Active'),
('Zainab','Ali','Female','1997-01-11','CUS00014','zainab14@gmail.com','0790000014','Mosul','University Road','2023-02-12','Active'),
('Omar','Fadel','Male','1991-08-16','CUS00015','omar15@gmail.com','0790000015','Erbil','Dream City','2023-02-15','Active'),
('Huda','Salman','Female','1996-05-20','CUS00016','huda16@gmail.com','0790000016','Baghdad','Al Ghadeer','2023-02-17','Active'),
('Laith','Anwar','Male','1988-09-27','CUS00017','laith17@gmail.com','0790000017','Ramadi','17 Street','2023-02-20','Active'),
('Sajad','Ali','Male','1994-11-13','CUS00018','sajad18@gmail.com','0790000018','Tikrit','Center','2023-02-22','Active'),
('Bashar','Raad','Male','1990-02-19','CUS00019','bashar19@gmail.com','0790000019','Kut','Downtown','2023-02-25','Active'),
('Reem','Ahmed','Female','1995-07-07','CUS00020','reem20@gmail.com','0790000020','Amarah','Main Street','2023-02-28','Active'),

('Rasha','Nabil','Female','1998-03-21','CUS00021','rasha21@gmail.com','0790000021','Diwaniyah','Center','2023-03-03','Active'),
('Adnan','Kareem','Male','1991-12-08','CUS00022','adnan22@gmail.com','0790000022','Nasiriyah','Haboubi','2023-03-05','Active'),
('Mohammed','Ali','Male','1993-01-25','CUS00023','mohammed23@gmail.com','0790000023','Baqubah','Center','2023-03-07','Active'),
('Noor','Sami','Female','1999-10-12','CUS00024','noor24@gmail.com','0790000024','Kirkuk','Shorja','2023-03-10','Active'),
('Salman','Yassin','Male','1992-06-14','CUS00025','salman25@gmail.com','0790000025','Fallujah','Downtown','2023-03-12','Active');
INSERT INTO Customers
(first_name,last_name,gender,birth_date,national_id,email,phone,city,address,registration_date,customer_status)
VALUES

('Haider','Jabbar','Male','1991-04-11','CUS00026','haider26@gmail.com','0790000026','Baghdad','Al Dora','2023-03-15','Active'),
('Esraa','Fadel','Female','1997-08-02','CUS00027','esraa27@gmail.com','0790000027','Basra','Hay Al Jazaer','2023-03-18','Active'),
('Ammar','Mahdi','Male','1993-09-09','CUS00028','ammar28@gmail.com','0790000028','Mosul','Al Hadbaa','2023-03-20','Active'),
('Ban','Karim','Female','1996-01-30','CUS00029','ban29@gmail.com','0790000029','Najaf','City Center','2023-03-22','Active'),
('Saif','Ahmed','Male','1992-05-15','CUS00030','saif30@gmail.com','0790000030','Erbil','Ankawa','2023-03-25','Active'),

('Yara','Salim','Female','1999-12-01','CUS00031','yara31@gmail.com','0790000031','Baghdad','Al Zayouna','2023-03-27','Active'),
('Ali','Mahmood','Male','1990-10-12','CUS00032','ali32@gmail.com','0790000032','Karbala','Al Hur','2023-03-30','Active'),
('Shatha','Nasser','Female','1995-07-14','CUS00033','shatha33@gmail.com','0790000033','Tikrit','Center','2023-04-02','Active'),
('Oday','Hassan','Male','1989-03-19','CUS00034','oday34@gmail.com','0790000034','Kut','Downtown','2023-04-04','Active'),
('Marwa','Ali','Female','1998-06-21','CUS00035','marwa35@gmail.com','0790000035','Duhok','Center','2023-04-07','Active'),

('Karrar','Sami','Male','1991-09-17','CUS00036','karrar36@gmail.com','0790000036','Nasiriyah','Haboubi','2023-04-09','Active'),
('Raghad','Jasim','Female','1997-11-09','CUS00037','raghad37@gmail.com','0790000037','Baqubah','Main Street','2023-04-12','Active'),
('Haitham','Nabil','Male','1994-02-25','CUS00038','haitham38@gmail.com','0790000038','Ramadi','17 Street','2023-04-15','Active'),
('Maha','Khalid','Female','1998-04-08','CUS00039','maha39@gmail.com','0790000039','Fallujah','Center','2023-04-17','Active'),
('Qutaiba','Yousef','Male','1990-01-13','CUS00040','qutaiba40@gmail.com','0790000040','Amarah','Market Road','2023-04-20','Active'),

('Haneen','Adnan','Female','1996-08-18','CUS00041','haneen41@gmail.com','0790000041','Diwaniyah','Downtown','2023-04-23','Active'),
('Salman','Raed','Male','1992-03-16','CUS00042','salman42@gmail.com','0790000042','Kirkuk','Center','2023-04-25','Active'),
('Lina','Maher','Female','1999-02-14','CUS00043','lina43@gmail.com','0790000043','Hillah','Babylon Street','2023-04-27','Active'),
('Zaid','Kadhim','Male','1991-05-09','CUS00044','zaid44@gmail.com','0790000044','Sulaymaniyah','Salim Street','2023-05-01','Active'),
('Rafal','Sabah','Female','1995-10-26','CUS00045','rafal45@gmail.com','0790000045','Baghdad','Palestine Street','2023-05-04','Active'),

('Mohanad','Hadi','Male','1988-12-05','CUS00046','mohanad46@gmail.com','0790000046','Najaf','Old City','2023-05-06','Active'),
('Dalia','Tariq','Female','1997-07-30','CUS00047','dalia47@gmail.com','0790000047','Erbil','Dream City','2023-05-09','Active'),
('Anas','Saad','Male','1993-04-12','CUS00048','anas48@gmail.com','0790000048','Mosul','Al Noor','2023-05-12','Active'),
('Nour','Hussein','Female','1998-09-15','CUS00049','nour49@gmail.com','0790000049','Basra','Al Ashar','2023-05-14','Active'),
('Yasir','Mahmood','Male','1991-06-28','CUS00050','yasir50@gmail.com','0790000050','Baghdad','Al Amiriya','2023-05-16','Active');
INSERT INTO Customers
(first_name,last_name,gender,birth_date,national_id,email,phone,city,address,registration_date,customer_status)
VALUES

('Khalid','Ahmed','Male','1994-01-15','CUS00051','khalid51@gmail.com','0790000051','Baghdad','Al Mansour','2023-05-18','Active'),
('Zahraa','Hussein','Female','1998-03-20','CUS00052','zahraa52@gmail.com','0790000052','Basra','Al Ashar','2023-05-20','Active'),
('Haider','Ali','Male','1992-07-14','CUS00053','haider53@gmail.com','0790000053','Mosul','Al Noor','2023-05-22','Active'),
('Abeer','Mahmood','Female','1997-11-09','CUS00054','abeer54@gmail.com','0790000054','Najaf','City Center','2023-05-24','Active'),
('Omar','Salim','Male','1991-05-11','CUS00055','omar55@gmail.com','0790000055','Erbil','Ankawa','2023-05-26','Active'),

('Rana','Kareem','Female','1995-08-16','CUS00056','rana56@gmail.com','0790000056','Baghdad','Al Dora','2023-05-28','Active'),
('Mustafa','Fadel','Male','1990-02-13','CUS00057','mustafa57@gmail.com','0790000057','Karbala','Center','2023-05-30','Active'),
('Noor','Jasim','Female','1999-04-18','CUS00058','noor58@gmail.com','0790000058','Tikrit','Downtown','2023-06-01','Active'),
('Ahmed','Yassin','Male','1993-09-27','CUS00059','ahmed59@gmail.com','0790000059','Kut','Market','2023-06-03','Active'),
('Mariam','Saad','Female','1996-12-30','CUS00060','mariam60@gmail.com','0790000060','Duhok','Center','2023-06-05','Active'),

('Ali','Nabil','Male','1992-06-08','CUS00061','ali61@gmail.com','0790000061','Nasiriyah','Haboubi','2023-06-07','Active'),
('Aya','Omar','Female','1998-10-14','CUS00062','aya62@gmail.com','0790000062','Baqubah','Center','2023-06-09','Active'),
('Qasim','Hassan','Male','1991-01-19','CUS00063','qasim63@gmail.com','0790000063','Ramadi','17 Street','2023-06-11','Active'),
('Reem','Ali','Female','1997-07-22','CUS00064','reem64@gmail.com','0790000064','Fallujah','Downtown','2023-06-13','Active'),
('Yousef','Mahdi','Male','1990-03-05','CUS00065','yousef65@gmail.com','0790000065','Amarah','Center','2023-06-15','Active'),

('Fatima','Ahmed','Female','1999-09-10','CUS00066','fatima66@gmail.com','0790000066','Diwaniyah','Main Street','2023-06-17','Active'),
('Laith','Khalid','Male','1994-05-17','CUS00067','laith67@gmail.com','0790000067','Kirkuk','Shorja','2023-06-19','Active'),
('Sara','Nasser','Female','1996-11-02','CUS00068','sara68@gmail.com','0790000068','Hillah','Babylon Street','2023-06-21','Active'),
('Mahdi','Raad','Male','1992-04-26','CUS00069','mahdi69@gmail.com','0790000069','Sulaymaniyah','Salim Street','2023-06-23','Active'),
('Huda','Sami','Female','1998-02-28','CUS00070','huda70@gmail.com','0790000070','Baghdad','Palestine Street','2023-06-25','Active'),

('Bashar','Adnan','Male','1991-08-13','CUS00071','bashar71@gmail.com','0790000071','Najaf','Center','2023-06-27','Active'),
('Ritaj','Ali','Female','2000-01-04','CUS00072','ritaj72@gmail.com','0790000072','Erbil','Dream City','2023-06-29','Active'),
('Hussein','Mahmood','Male','1993-10-16','CUS00073','hussein73@gmail.com','0790000073','Mosul','University Road','2023-07-01','Active'),
('Ban','Kareem','Female','1997-06-07','CUS00074','ban74@gmail.com','0790000074','Basra','Center','2023-07-03','Active'),
('Saif','Hadi','Male','1992-12-21','CUS00075','saif75@gmail.com','0790000075','Baghdad','Al Ghadeer','2023-07-05','Active');
INSERT INTO Customers
(first_name,last_name,gender,birth_date,national_id,email,phone,city,address,registration_date,customer_status)
VALUES

('Ahmed','Jabbar','Male','1993-02-14','CUS00076','ahmed76@gmail.com','0790000076','Baghdad','Al Yarmouk','2023-07-08','Active'),
('Zainab','Hassan','Female','1998-05-18','CUS00077','zainab77@gmail.com','0790000077','Basra','Hay Al Hussain','2023-07-10','Active'),
('Ali','Maher','Male','1991-11-30','CUS00078','ali78@gmail.com','0790000078','Mosul','Al Zuhour','2023-07-12','Active'),
('Noor','Salih','Female','1997-09-11','CUS00079','noor79@gmail.com','0790000079','Najaf','Center','2023-07-14','Active'),
('Mustafa','Qasim','Male','1992-06-08','CUS00080','mustafa80@gmail.com','0790000080','Erbil','Ankawa','2023-07-16','Active'),

('Fatima','Khalaf','Female','1999-08-01','CUS00081','fatima81@gmail.com','0790000081','Karbala','Center','2023-07-18','Active'),
('Haider','Sami','Male','1990-01-21','CUS00082','haider82@gmail.com','0790000082','Tikrit','Downtown','2023-07-20','Active'),
('Aya','Nabil','Female','1998-04-17','CUS00083','aya83@gmail.com','0790000083','Kut','Market','2023-07-22','Active'),
('Mahdi','Ali','Male','1993-07-15','CUS00084','mahdi84@gmail.com','0790000084','Duhok','Center','2023-07-24','Active'),
('Rana','Ahmed','Female','1996-12-12','CUS00085','rana85@gmail.com','0790000085','Nasiriyah','Haboubi','2023-07-26','Active'),

('Yousef','Salman','Male','1992-09-05','CUS00086','yousef86@gmail.com','0790000086','Baqubah','Center','2023-07-28','Active'),
('Mariam','Mahmood','Female','1997-01-25','CUS00087','mariam87@gmail.com','0790000087','Ramadi','17 Street','2023-07-30','Active'),
('Qasim','Jasim','Male','1991-05-13','CUS00088','qasim88@gmail.com','0790000088','Fallujah','Downtown','2023-08-01','Active'),
('Reem','Kareem','Female','1998-03-06','CUS00089','reem89@gmail.com','0790000089','Amarah','Center','2023-08-03','Active'),
('Omar','Saad','Male','1990-10-29','CUS00090','omar90@gmail.com','0790000090','Diwaniyah','Main Street','2023-08-05','Active'),

('Sara','Fadel','Female','1999-02-27','CUS00091','sara91@gmail.com','0790000091','Kirkuk','Shorja','2023-08-07','Active'),
('Hussein','Yassin','Male','1992-08-08','CUS00092','hussein92@gmail.com','0790000092','Hillah','Babylon Street','2023-08-09','Active'),
('Rasha','Mahdi','Female','1998-06-15','CUS00093','rasha93@gmail.com','0790000093','Sulaymaniyah','Salim Street','2023-08-11','Active'),
('Laith','Omar','Male','1993-12-19','CUS00094','laith94@gmail.com','0790000094','Baghdad','Al Jadriya','2023-08-13','Active'),
('Ban','Hassan','Female','1997-10-14','CUS00095','ban95@gmail.com','0790000095','Najaf','Old City','2023-08-15','Active'),

('Saif','Ali','Male','1991-04-24','CUS00096','saif96@gmail.com','0790000096','Erbil','Dream City','2023-08-17','Active'),
('Ritaj','Ahmed','Female','2000-02-20','CUS00097','ritaj97@gmail.com','0790000097','Mosul','University Road','2023-08-19','Active'),
('Bashar','Khalid','Male','1994-09-28','CUS00098','bashar98@gmail.com','0790000098','Basra','Center','2023-08-21','Active'),
('Huda','Raed','Female','1996-07-04','CUS00099','huda99@gmail.com','0790000099','Baghdad','Al Ghazaliya','2023-08-23','Active'),
('Karrar','Mahmood','Male','1992-11-09','CUS00100','karrar100@gmail.com','0790000100','Najaf','Center','2023-08-25','Active');
INSERT INTO Accounts
(account_number,
customer_id,
account_type_id,
branch_id,
balance,
currency,
status,
opened_date)
VALUES
('ACC100001',1,1,1,3500.00,'IQD','Active','2023-01-10'),
('ACC100002',2,2,2,1200.50,'IQD','Active','2023-01-12'),
('ACC100003',3,1,3,8450.75,'IQD','Active','2023-01-15'),
('ACC100004',4,1,4,2100.00,'IQD','Active','2023-01-18'),
('ACC100005',5,2,5,560.40,'IQD','Active','2023-01-20'),

('ACC100006',6,1,6,9200.00,'IQD','Active','2023-01-22'),
('ACC100007',7,2,7,4100.00,'IQD','Active','2023-01-25'),
('ACC100008',8,1,8,6700.00,'IQD','Active','2023-01-28'),
('ACC100009',9,2,9,980.00,'IQD','Active','2023-02-01'),
('ACC100010',10,1,10,5400.00,'IQD','Active','2023-02-03'),

('ACC100011',11,2,11,800.00,'IQD','Active','2023-02-05'),
('ACC100012',12,1,12,7300.00,'IQD','Active','2023-02-07'),
('ACC100013',13,1,13,15000.00,'IQD','Active','2023-02-10'),
('ACC100014',14,2,14,600.00,'IQD','Active','2023-02-12'),
('ACC100015',15,1,15,2700.00,'IQD','Active','2023-02-15'),

('ACC100016',16,2,16,3400.00,'IQD','Active','2023-02-17'),
('ACC100017',17,1,17,12500.00,'IQD','Active','2023-02-20'),
('ACC100018',18,2,18,500.00,'IQD','Active','2023-02-22'),
('ACC100019',19,1,19,9900.00,'IQD','Active','2023-02-25'),
('ACC100020',20,1,20,4300.00,'IQD','Active','2023-02-28'),

('ACC100021',21,2,21,1700.00,'IQD','Active','2023-03-03'),
('ACC100022',22,1,22,8100.00,'IQD','Active','2023-03-05'),
('ACC100023',23,2,23,2300.00,'IQD','Active','2023-03-07'),
('ACC100024',24,1,24,5600.00,'IQD','Active','2023-03-10'),
('ACC100025',25,1,25,4700.00,'IQD','Active','2023-03-12'),

('ACC100026',26,2,26,1100.00,'IQD','Active','2023-03-15'),
('ACC100027',27,1,27,9100.00,'IQD','Active','2023-03-18'),
('ACC100028',28,1,28,3900.00,'IQD','Active','2023-03-20'),
('ACC100029',29,2,29,2400.00,'IQD','Active','2023-03-22'),
('ACC100030',30,1,30,6800.00,'IQD','Active','2023-03-25');
INSERT INTO Accounts
(account_number,
customer_id,
account_type_id,
branch_id,
balance,
currency,
status,
opened_date)
VALUES
('ACC100031',31,2,1,1850.00,'IQD','Active','2023-03-27'),
('ACC100032',32,1,2,9200.50,'IQD','Active','2023-03-30'),
('ACC100033',33,1,3,4100.00,'IQD','Active','2023-04-02'),
('ACC100034',34,2,4,950.25,'IQD','Active','2023-04-04'),
('ACC100035',35,1,5,7300.00,'IQD','Active','2023-04-07'),

('ACC100036',36,1,6,6200.00,'IQD','Active','2023-04-09'),
('ACC100037',37,2,7,1450.00,'IQD','Active','2023-04-12'),
('ACC100038',38,1,8,8400.00,'IQD','Active','2023-04-15'),
('ACC100039',39,2,9,2100.75,'IQD','Active','2023-04-17'),
('ACC100040',40,1,10,5800.00,'IQD','Active','2023-04-20'),

('ACC100041',41,1,11,7700.00,'IQD','Active','2023-04-23'),
('ACC100042',42,2,12,1350.00,'IQD','Active','2023-04-25'),
('ACC100043',43,1,13,10100.00,'IQD','Active','2023-04-27'),
('ACC100044',44,2,14,890.00,'IQD','Active','2023-05-01'),
('ACC100045',45,1,15,6900.00,'IQD','Active','2023-05-04'),

('ACC100046',46,1,16,8200.00,'IQD','Active','2023-05-06'),
('ACC100047',47,2,17,1750.00,'IQD','Active','2023-05-09'),
('ACC100048',48,1,18,9600.00,'IQD','Active','2023-05-12'),
('ACC100049',49,2,19,2250.00,'IQD','Active','2023-05-14'),
('ACC100050',50,1,20,5400.00,'IQD','Active','2023-05-16'),

('ACC100051',51,1,21,8800.00,'IQD','Active','2023-05-18'),
('ACC100052',52,2,22,1250.00,'IQD','Active','2023-05-20'),
('ACC100053',53,1,23,11200.00,'IQD','Active','2023-05-22'),
('ACC100054',54,2,24,1600.00,'IQD','Active','2023-05-24'),
('ACC100055',55,1,25,7300.00,'IQD','Active','2023-05-26'),
('ACC100056',56,1,26,5100.00,'IQD','Active','2023-05-28'),
('ACC100057',57,2,27,980.00,'IQD','Active','2023-05-30'),
('ACC100058',58,1,28,9400.00,'IQD','Active','2023-06-01'),
('ACC100059',59,2,29,2100.00,'IQD','Active','2023-06-03'),
('ACC100060',60,1,30,6500.00,'IQD','Active','2023-06-05');
INSERT INTO Accounts
(account_number,
customer_id,
account_type_id,
branch_id,
balance,
currency,
status,
opened_date)
VALUES

('ACC100061',61,2,1,1750.00,'IQD','Active','2023-06-07'),
('ACC100062',62,1,2,9800.00,'IQD','Active','2023-06-09'),
('ACC100063',63,1,3,4600.00,'IQD','Active','2023-06-11'),
('ACC100064',64,2,4,1350.00,'IQD','Active','2023-06-13'),
('ACC100065',65,1,5,8200.00,'IQD','Active','2023-06-15'),

('ACC100066',66,1,6,6900.00,'IQD','Active','2023-06-17'),
('ACC100067',67,2,7,2100.00,'IQD','Active','2023-06-19'),
('ACC100068',68,1,8,11100.00,'IQD','Active','2023-06-21'),
('ACC100069',69,2,9,1200.00,'IQD','Active','2023-06-23'),
('ACC100070',70,1,10,5700.00,'IQD','Active','2023-06-25'),

('ACC100071',71,1,11,7300.00,'IQD','Active','2023-06-27'),
('ACC100072',72,2,12,1650.00,'IQD','Active','2023-06-29'),
('ACC100073',73,1,13,12500.00,'IQD','Active','2023-07-01'),
('ACC100074',74,2,14,980.00,'IQD','Active','2023-07-03'),
('ACC100075',75,1,15,6400.00,'IQD','Active','2023-07-05'),

('ACC100076',76,1,16,8900.00,'IQD','Active','2023-07-08'),
('ACC100077',77,2,17,1450.00,'IQD','Active','2023-07-10'),
('ACC100078',78,1,18,10200.00,'IQD','Active','2023-07-12'),
('ACC100079',79,2,19,1900.00,'IQD','Active','2023-07-14'),
('ACC100080',80,1,20,6100.00,'IQD','Active','2023-07-16'),

('ACC100081',81,1,21,9400.00,'IQD','Active','2023-07-18'),
('ACC100082',82,2,22,850.00,'IQD','Active','2023-07-20'),
('ACC100083',83,1,23,11600.00,'IQD','Active','2023-07-22'),
('ACC100084',84,2,24,2500.00,'IQD','Active','2023-07-24'),
('ACC100085',85,1,25,7000.00,'IQD','Active','2023-07-26'),

('ACC100086',86,1,26,5300.00,'IQD','Active','2023-07-28'),
('ACC100087',87,2,27,1600.00,'IQD','Active','2023-07-30'),
('ACC100088',88,1,28,10800.00,'IQD','Active','2023-08-01'),
('ACC100089',89,2,29,1850.00,'IQD','Active','2023-08-03'),
('ACC100090',90,1,30,7600.00,'IQD','Active','2023-08-05');
INSERT INTO Accounts
(account_number,
customer_id,
account_type_id,
branch_id,
balance,
currency,
status,
opened_date)
VALUES

('ACC100091',91,2,1,1950.00,'IQD','Active','2023-08-07'),
('ACC100092',92,1,2,8700.00,'IQD','Active','2023-08-09'),
('ACC100093',93,1,3,13200.00,'IQD','Active','2023-08-11'),
('ACC100094',94,2,4,1100.00,'IQD','Active','2023-08-13'),
('ACC100095',95,1,5,6800.00,'IQD','Active','2023-08-15'),

('ACC100096',96,1,6,5900.00,'IQD','Active','2023-08-17'),
('ACC100097',97,2,7,1750.00,'IQD','Active','2023-08-19'),
('ACC100098',98,1,8,9800.00,'IQD','Active','2023-08-21'),
('ACC100099',99,2,9,2250.00,'IQD','Active','2023-08-23'),
('ACC100100',100,1,10,7400.00,'IQD','Active','2023-08-25'),

('ACC100101',1,2,1,1250.00,'IQD','Active','2024-01-05'),
('ACC100102',2,1,2,6300.00,'IQD','Active','2024-01-07'),
('ACC100103',3,2,3,2100.00,'IQD','Active','2024-01-09'),
('ACC100104',4,1,4,9900.00,'IQD','Active','2024-01-11'),
('ACC100105',5,2,5,1450.00,'IQD','Active','2024-01-13'),

('ACC100106',6,1,6,8100.00,'IQD','Active','2024-01-15'),
('ACC100107',7,2,7,1850.00,'IQD','Active','2024-01-17'),
('ACC100108',8,1,8,9200.00,'IQD','Active','2024-01-19'),
('ACC100109',9,2,9,1650.00,'IQD','Active','2024-01-21'),
('ACC100110',10,1,10,11800.00,'IQD','Active','2024-01-23'),

('ACC100111',11,2,11,1300.00,'IQD','Active','2024-01-25'),
('ACC100112',12,1,12,7200.00,'IQD','Active','2024-01-27'),
('ACC100113',13,2,13,2400.00,'IQD','Active','2024-01-29'),
('ACC100114',14,1,14,9600.00,'IQD','Active','2024-02-01'),
('ACC100115',15,2,15,1700.00,'IQD','Active','2024-02-03'),

('ACC100116',16,1,16,8500.00,'IQD','Active','2024-02-05'),
('ACC100117',17,2,17,2050.00,'IQD','Active','2024-02-07'),
('ACC100118',18,1,18,10400.00,'IQD','Active','2024-02-09'),
('ACC100119',19,2,19,1900.00,'IQD','Active','2024-02-11'),
('ACC100120',20,1,20,7900.00,'IQD','Active','2024-02-13');
INSERT INTO Accounts
(account_number,
customer_id,
account_type_id,
branch_id,
balance,
currency,
status,
opened_date)
VALUES

('ACC100121',21,1,21,9200.00,'IQD','Active','2024-02-15'),
('ACC100122',22,2,22,1600.00,'IQD','Active','2024-02-17'),
('ACC100123',23,1,23,8700.00,'IQD','Active','2024-02-19'),
('ACC100124',24,2,24,1450.00,'IQD','Active','2024-02-21'),
('ACC100125',25,1,25,10100.00,'IQD','Active','2024-02-23'),

('ACC100126',26,2,26,1950.00,'IQD','Active','2024-02-25'),
('ACC100127',27,1,27,9400.00,'IQD','Active','2024-02-27'),
('ACC100128',28,2,28,1800.00,'IQD','Active','2024-03-01'),
('ACC100129',29,1,29,7600.00,'IQD','Active','2024-03-03'),
('ACC100130',30,2,30,1700.00,'IQD','Active','2024-03-05'),

('ACC100131',31,1,1,11500.00,'IQD','Active','2024-03-07'),
('ACC100132',32,2,2,2200.00,'IQD','Active','2024-03-09'),
('ACC100133',33,1,3,8400.00,'IQD','Active','2024-03-11'),
('ACC100134',34,2,4,1350.00,'IQD','Active','2024-03-13'),
('ACC100135',35,1,5,9800.00,'IQD','Active','2024-03-15'),

('ACC100136',36,2,6,2100.00,'IQD','Active','2024-03-17'),
('ACC100137',37,1,7,7900.00,'IQD','Active','2024-03-19'),
('ACC100138',38,2,8,1650.00,'IQD','Active','2024-03-21'),
('ACC100139',39,1,9,9300.00,'IQD','Active','2024-03-23'),
('ACC100140',40,2,10,1750.00,'IQD','Active','2024-03-25'),

('ACC100141',41,1,11,12500.00,'IQD','Active','2024-03-27'),
('ACC100142',42,2,12,1500.00,'IQD','Active','2024-03-29'),
('ACC100143',43,1,13,8800.00,'IQD','Active','2024-03-31'),
('ACC100144',44,2,14,2400.00,'IQD','Active','2024-04-02'),
('ACC100145',45,1,15,9700.00,'IQD','Active','2024-04-04'),

('ACC100146',46,2,16,1850.00,'IQD','Active','2024-04-06'),
('ACC100147',47,1,17,8200.00,'IQD','Active','2024-04-08'),
('ACC100148',48,2,18,1550.00,'IQD','Active','2024-04-10'),
('ACC100149',49,1,19,10800.00,'IQD','Active','2024-04-12'),
('ACC100150',50,2,20,2000.00,'IQD','Active','2024-04-14');
INSERT INTO Cards
(account_id,
card_number,
card_type,
issue_date,
expiry_date,
cvv,
daily_limit,
card_status)
VALUES

(1,'5398123400000001','Debit','2024-01-10','2029-01-10','321',1000000.00,'Active'),
(2,'5398123400000002','Debit','2024-01-11','2029-01-11','452',1000000.00,'Active'),
(3,'5398123400000003','Debit','2024-01-12','2029-01-12','183',1000000.00,'Active'),
(4,'5398123400000004','Debit','2024-01-13','2029-01-13','764',1000000.00,'Active'),
(5,'5398123400000005','Debit','2024-01-14','2029-01-14','215',1000000.00,'Active'),

(6,'5398123400000006','Debit','2024-01-15','2029-01-15','604',1000000.00,'Active'),
(7,'5398123400000007','Debit','2024-01-16','2029-01-16','991',1000000.00,'Active'),
(8,'5398123400000008','Debit','2024-01-17','2029-01-17','442',1000000.00,'Active'),
(9,'5398123400000009','Debit','2024-01-18','2029-01-18','816',1000000.00,'Active'),
(10,'5398123400000010','Debit','2024-01-19','2029-01-19','274',1000000.00,'Active'),

(11,'5398123400000011','Debit','2024-01-20','2029-01-20','530',1000000.00,'Active'),
(12,'5398123400000012','Debit','2024-01-21','2029-01-21','618',1000000.00,'Active'),
(13,'5398123400000013','Debit','2024-01-22','2029-01-22','907',1000000.00,'Active'),
(14,'5398123400000014','Debit','2024-01-23','2029-01-23','185',1000000.00,'Active'),
(15,'5398123400000015','Debit','2024-01-24','2029-01-24','496',1000000.00,'Active'),

(16,'5398123400000016','Debit','2024-01-25','2029-01-25','238',1000000.00,'Active'),
(17,'5398123400000017','Debit','2024-01-26','2029-01-26','651',1000000.00,'Active'),
(18,'5398123400000018','Debit','2024-01-27','2029-01-27','342',1000000.00,'Active'),
(19,'5398123400000019','Debit','2024-01-28','2029-01-28','729',1000000.00,'Active'),
(20,'5398123400000020','Debit','2024-01-29','2029-01-29','417',1000000.00,'Active'),

(21,'5398123400000021','Debit','2024-01-30','2029-01-30','268',1000000.00,'Active'),
(22,'5398123400000022','Debit','2024-01-31','2029-01-31','703',1000000.00,'Active'),
(23,'5398123400000023','Debit','2024-02-01','2029-02-01','546',1000000.00,'Active'),
(24,'5398123400000024','Debit','2024-02-02','2029-02-02','882',1000000.00,'Active'),
(25,'5398123400000025','Debit','2024-02-03','2029-02-03','315',1000000.00,'Active'),

(26,'5398123400000026','Debit','2024-02-04','2029-02-04','661',1000000.00,'Active'),
(27,'5398123400000027','Debit','2024-02-05','2029-02-05','194',1000000.00,'Active'),
(28,'5398123400000028','Debit','2024-02-06','2029-02-06','528',1000000.00,'Active'),
(29,'5398123400000029','Debit','2024-02-07','2029-02-07','847',1000000.00,'Active'),
(30,'5398123400000030','Debit','2024-02-08','2029-02-08','236',1000000.00,'Active');
INSERT INTO Cards
(account_id,
card_number,
card_type,
issue_date,
expiry_date,
cvv,
daily_limit,
card_status)
VALUES

(31,'5398123400000031','Debit','2024-02-09','2029-02-09','614',1000000.00,'Active'),
(32,'5398123400000032','Debit','2024-02-10','2029-02-10','283',1000000.00,'Active'),
(33,'5398123400000033','Debit','2024-02-11','2029-02-11','547',1000000.00,'Active'),
(34,'5398123400000034','Debit','2024-02-12','2029-02-12','901',1000000.00,'Active'),
(35,'5398123400000035','Debit','2024-02-13','2029-02-13','336',1000000.00,'Active'),

(36,'5398123400000036','Debit','2024-02-14','2029-02-14','472',1000000.00,'Active'),
(37,'5398123400000037','Debit','2024-02-15','2029-02-15','618',1000000.00,'Active'),
(38,'5398123400000038','Debit','2024-02-16','2029-02-16','294',1000000.00,'Active'),
(39,'5398123400000039','Debit','2024-02-17','2029-02-17','803',1000000.00,'Active'),
(40,'5398123400000040','Debit','2024-02-18','2029-02-18','157',1000000.00,'Active'),

(41,'5398123400000041','Debit','2024-02-19','2029-02-19','691',1000000.00,'Active'),
(42,'5398123400000042','Debit','2024-02-20','2029-02-20','425',1000000.00,'Active'),
(43,'5398123400000043','Debit','2024-02-21','2029-02-21','738',1000000.00,'Active'),
(44,'5398123400000044','Debit','2024-02-22','2029-02-22','519',1000000.00,'Active'),
(45,'5398123400000045','Debit','2024-02-23','2029-02-23','264',1000000.00,'Active'),

(46,'5398123400000046','Debit','2024-02-24','2029-02-24','857',1000000.00,'Active'),
(47,'5398123400000047','Debit','2024-02-25','2029-02-25','341',1000000.00,'Active'),
(48,'5398123400000048','Debit','2024-02-26','2029-02-26','926',1000000.00,'Active'),
(49,'5398123400000049','Debit','2024-02-27','2029-02-27','483',1000000.00,'Active'),
(50,'5398123400000050','Debit','2024-02-28','2029-02-28','175',1000000.00,'Active'),

(51,'5398123400000051','Debit','2024-03-01','2029-03-01','690',1000000.00,'Active'),
(52,'5398123400000052','Debit','2024-03-02','2029-03-02','432',1000000.00,'Active'),
(53,'5398123400000053','Debit','2024-03-03','2029-03-03','814',1000000.00,'Active'),
(54,'5398123400000054','Debit','2024-03-04','2029-03-04','257',1000000.00,'Active'),
(55,'5398123400000055','Debit','2024-03-05','2029-03-05','968',1000000.00,'Active'),

(56,'5398123400000056','Debit','2024-03-06','2029-03-06','305',1000000.00,'Active'),
(57,'5398123400000057','Debit','2024-03-07','2029-03-07','746',1000000.00,'Active'),
(58,'5398123400000058','Debit','2024-03-08','2029-03-08','521',1000000.00,'Active'),
(59,'5398123400000059','Debit','2024-03-09','2029-03-09','189',1000000.00,'Active'),
(60,'5398123400000060','Debit','2024-03-10','2029-03-10','634',1000000.00,'Active');
INSERT INTO Cards
(account_id,
card_number,
card_type,
issue_date,
expiry_date,
cvv,
daily_limit,
card_status)
VALUES

(61,'5398123400000061','Debit','2024-03-11','2029-03-11','417',1000000.00,'Active'),
(62,'5398123400000062','Debit','2024-03-12','2029-03-12','286',1000000.00,'Active'),
(63,'5398123400000063','Debit','2024-03-13','2029-03-13','951',1000000.00,'Active'),
(64,'5398123400000064','Debit','2024-03-14','2029-03-14','534',1000000.00,'Active'),
(65,'5398123400000065','Debit','2024-03-15','2029-03-15','628',1000000.00,'Active'),

(66,'5398123400000066','Debit','2024-03-16','2029-03-16','173',1000000.00,'Active'),
(67,'5398123400000067','Debit','2024-03-17','2029-03-17','842',1000000.00,'Active'),
(68,'5398123400000068','Debit','2024-03-18','2029-03-18','395',1000000.00,'Active'),
(69,'5398123400000069','Debit','2024-03-19','2029-03-19','714',1000000.00,'Active'),
(70,'5398123400000070','Debit','2024-03-20','2029-03-20','268',1000000.00,'Active'),

(71,'5398123400000071','Debit','2024-03-21','2029-03-21','537',1000000.00,'Active'),
(72,'5398123400000072','Debit','2024-03-22','2029-03-22','186',1000000.00,'Active'),
(73,'5398123400000073','Debit','2024-03-23','2029-03-23','625',1000000.00,'Active'),
(74,'5398123400000074','Debit','2024-03-24','2029-03-24','409',1000000.00,'Active'),
(75,'5398123400000075','Debit','2024-03-25','2029-03-25','873',1000000.00,'Active'),

(76,'5398123400000076','Debit','2024-03-26','2029-03-26','342',1000000.00,'Active'),
(77,'5398123400000077','Debit','2024-03-27','2029-03-27','591',1000000.00,'Active'),
(78,'5398123400000078','Debit','2024-03-28','2029-03-28','764',1000000.00,'Active'),
(79,'5398123400000079','Debit','2024-03-29','2029-03-29','258',1000000.00,'Active'),
(80,'5398123400000080','Debit','2024-03-30','2029-03-30','936',1000000.00,'Active'),

(81,'5398123400000081','Debit','2024-03-31','2029-03-31','413',1000000.00,'Active'),
(82,'5398123400000082','Debit','2024-04-01','2029-04-01','807',1000000.00,'Active'),
(83,'5398123400000083','Debit','2024-04-02','2029-04-02','164',1000000.00,'Active'),
(84,'5398123400000084','Debit','2024-04-03','2029-04-03','552',1000000.00,'Active'),
(85,'5398123400000085','Debit','2024-04-04','2029-04-04','698',1000000.00,'Active'),

(86,'5398123400000086','Debit','2024-04-05','2029-04-05','241',1000000.00,'Active'),
(87,'5398123400000087','Debit','2024-04-06','2029-04-06','785',1000000.00,'Active'),
(88,'5398123400000088','Debit','2024-04-07','2029-04-07','326',1000000.00,'Active'),
(89,'5398123400000089','Debit','2024-04-08','2029-04-08','914',1000000.00,'Active'),
(90,'5398123400000090','Debit','2024-04-09','2029-04-09','478',1000000.00,'Active');
INSERT INTO Cards
(account_id,
card_number,
card_type,
issue_date,
expiry_date,
cvv,
daily_limit,
card_status)
VALUES

(91,'5398123400000091','Debit','2024-04-10','2029-04-10','582',1000000.00,'Active'),
(92,'5398123400000092','Debit','2024-04-11','2029-04-11','347',1000000.00,'Active'),
(93,'5398123400000093','Debit','2024-04-12','2029-04-12','916',1000000.00,'Active'),
(94,'5398123400000094','Debit','2024-04-13','2029-04-13','251',1000000.00,'Active'),
(95,'5398123400000095','Debit','2024-04-14','2029-04-14','638',1000000.00,'Active'),

(96,'5398123400000096','Debit','2024-04-15','2029-04-15','794',1000000.00,'Active'),
(97,'5398123400000097','Debit','2024-04-16','2029-04-16','403',1000000.00,'Active'),
(98,'5398123400000098','Debit','2024-04-17','2029-04-17','865',1000000.00,'Active'),
(99,'5398123400000099','Debit','2024-04-18','2029-04-18','172',1000000.00,'Active'),
(100,'5398123400000100','Debit','2024-04-19','2029-04-19','529',1000000.00,'Active'),

(101,'5398123400000101','Debit','2024-04-20','2029-04-20','648',1000000.00,'Active'),
(102,'5398123400000102','Debit','2024-04-21','2029-04-21','284',1000000.00,'Active'),
(103,'5398123400000103','Debit','2024-04-22','2029-04-22','957',1000000.00,'Active'),
(104,'5398123400000104','Debit','2024-04-23','2029-04-23','315',1000000.00,'Active'),
(105,'5398123400000105','Debit','2024-04-24','2029-04-24','872',1000000.00,'Active'),

(106,'5398123400000106','Debit','2024-04-25','2029-04-25','491',1000000.00,'Active'),
(107,'5398123400000107','Debit','2024-04-26','2029-04-26','736',1000000.00,'Active'),
(108,'5398123400000108','Debit','2024-04-27','2029-04-27','205',1000000.00,'Active'),
(109,'5398123400000109','Debit','2024-04-28','2029-04-28','684',1000000.00,'Active'),
(110,'5398123400000110','Debit','2024-04-29','2029-04-29','153',1000000.00,'Active'),

(111,'5398123400000111','Debit','2024-04-30','2029-04-30','824',1000000.00,'Active'),
(112,'5398123400000112','Debit','2024-05-01','2029-05-01','367',1000000.00,'Active'),
(113,'5398123400000113','Debit','2024-05-02','2029-05-02','915',1000000.00,'Active'),
(114,'5398123400000114','Debit','2024-05-03','2029-05-03','246',1000000.00,'Active'),
(115,'5398123400000115','Debit','2024-05-04','2029-05-04','589',1000000.00,'Active'),

(116,'5398123400000116','Debit','2024-05-05','2029-05-05','731',1000000.00,'Active'),
(117,'5398123400000117','Debit','2024-05-06','2029-05-06','462',1000000.00,'Active'),
(118,'5398123400000118','Debit','2024-05-07','2029-05-07','803',1000000.00,'Active'),
(119,'5398123400000119','Debit','2024-05-08','2029-05-08','195',1000000.00,'Active'),
(120,'5398123400000120','Debit','2024-05-09','2029-05-09','547',1000000.00,'Active');
INSERT INTO Cards
(account_id,
card_number,
card_type,
issue_date,
expiry_date,
cvv,
daily_limit,
card_status)
VALUES

(121,'5398123400000121','Debit','2024-05-10','2029-05-10','682',1000000.00,'Active'),
(122,'5398123400000122','Debit','2024-05-11','2029-05-11','341',1000000.00,'Active'),
(123,'5398123400000123','Debit','2024-05-12','2029-05-12','954',1000000.00,'Active'),
(124,'5398123400000124','Debit','2024-05-13','2029-05-13','216',1000000.00,'Active'),
(125,'5398123400000125','Debit','2024-05-14','2029-05-14','507',1000000.00,'Active'),

(126,'5398123400000126','Debit','2024-05-15','2029-05-15','873',1000000.00,'Active'),
(127,'5398123400000127','Debit','2024-05-16','2029-05-16','194',1000000.00,'Active'),
(128,'5398123400000128','Debit','2024-05-17','2029-05-17','625',1000000.00,'Active'),
(129,'5398123400000129','Debit','2024-05-18','2029-05-18','748',1000000.00,'Active'),
(130,'5398123400000130','Debit','2024-05-19','2029-05-19','359',1000000.00,'Active'),

(131,'5398123400000131','Debit','2024-05-20','2029-05-20','481',1000000.00,'Active'),
(132,'5398123400000132','Debit','2024-05-21','2029-05-21','936',1000000.00,'Active'),
(133,'5398123400000133','Debit','2024-05-22','2029-05-22','205',1000000.00,'Active'),
(134,'5398123400000134','Debit','2024-05-23','2029-05-23','814',1000000.00,'Active'),
(135,'5398123400000135','Debit','2024-05-24','2029-05-24','563',1000000.00,'Active'),

(136,'5398123400000136','Debit','2024-05-25','2029-05-25','742',1000000.00,'Active'),
(137,'5398123400000137','Debit','2024-05-26','2029-05-26','198',1000000.00,'Active'),
(138,'5398123400000138','Debit','2024-05-27','2029-05-27','637',1000000.00,'Active'),
(139,'5398123400000139','Debit','2024-05-28','2029-05-28','825',1000000.00,'Active'),
(140,'5398123400000140','Debit','2024-05-29','2029-05-29','416',1000000.00,'Active'),

(141,'5398123400000141','Debit','2024-05-30','2029-05-30','752',1000000.00,'Active'),
(142,'5398123400000142','Debit','2024-05-31','2029-05-31','309',1000000.00,'Active'),
(143,'5398123400000143','Debit','2024-06-01','2029-06-01','681',1000000.00,'Active'),
(144,'5398123400000144','Debit','2024-06-02','2029-06-02','245',1000000.00,'Active'),
(145,'5398123400000145','Debit','2024-06-03','2029-06-03','894',1000000.00,'Active'),

(146,'5398123400000146','Debit','2024-06-04','2029-06-04','513',1000000.00,'Active'),
(147,'5398123400000147','Debit','2024-06-05','2029-06-05','768',1000000.00,'Active'),
(148,'5398123400000148','Debit','2024-06-06','2029-06-06','327',1000000.00,'Active'),
(149,'5398123400000149','Debit','2024-06-07','2029-06-07','950',1000000.00,'Active'),
(150,'5398123400000150','Debit','2024-06-08','2029-06-08','482',1000000.00,'Active');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(1,'Deposit',5000.00,'2024-01-10 09:15:00','Initial account deposit','TXN000001'),
(2,'Withdrawal',300.00,'2024-01-11 10:20:00','ATM withdrawal','TXN000002'),
(3,'Deposit',2500.00,'2024-01-12 11:05:00','Cash deposit','TXN000003'),
(4,'Payment',150.00,'2024-01-13 14:10:00','Electricity bill','TXN000004'),
(5,'Transfer',800.00,'2024-01-14 15:45:00','Transfer to another account','TXN000005'),

(6,'Deposit',4200.00,'2024-01-15 09:30:00','Salary deposit','TXN000006'),
(7,'Withdrawal',500.00,'2024-01-16 13:15:00','ATM withdrawal','TXN000007'),
(8,'Payment',275.00,'2024-01-17 16:20:00','Internet bill','TXN000008'),
(9,'Deposit',1800.00,'2024-01-18 08:45:00','Cash deposit','TXN000009'),
(10,'Transfer',950.00,'2024-01-19 12:30:00','Transfer to family member','TXN000010'),

(11,'Deposit',6000.00,'2024-01-20 09:00:00','Salary deposit','TXN000011'),
(12,'Withdrawal',450.00,'2024-01-21 10:10:00','ATM withdrawal','TXN000012'),
(13,'Payment',220.00,'2024-01-22 15:25:00','Water bill','TXN000013'),
(14,'Deposit',3500.00,'2024-01-23 11:40:00','Cash deposit','TXN000014'),
(15,'Transfer',1250.00,'2024-01-24 14:50:00','Internal transfer','TXN000015'),

(16,'Deposit',7000.00,'2024-01-25 09:35:00','Salary deposit','TXN000016'),
(17,'Withdrawal',900.00,'2024-01-26 12:45:00','ATM withdrawal','TXN000017'),
(18,'Payment',180.00,'2024-01-27 16:10:00','Mobile recharge','TXN000018'),
(19,'Deposit',2600.00,'2024-01-28 08:55:00','Cash deposit','TXN000019'),
(20,'Transfer',1400.00,'2024-01-29 13:20:00','Transfer to savings','TXN000020'),

(21,'Deposit',4100.00,'2024-01-30 09:10:00','Salary deposit','TXN000021'),
(22,'Withdrawal',700.00,'2024-01-31 10:50:00','ATM withdrawal','TXN000022'),
(23,'Payment',195.00,'2024-02-01 14:40:00','Gas bill','TXN000023'),
(24,'Deposit',2900.00,'2024-02-02 11:30:00','Cash deposit','TXN000024'),
(25,'Transfer',1100.00,'2024-02-03 15:00:00','Bank transfer','TXN000025'),

(26,'Deposit',5400.00,'2024-02-04 09:20:00','Salary deposit','TXN000026'),
(27,'Withdrawal',650.00,'2024-02-05 13:10:00','ATM withdrawal','TXN000027'),
(28,'Payment',240.00,'2024-02-06 17:15:00','Phone bill','TXN000028'),
(29,'Deposit',3200.00,'2024-02-07 10:05:00','Cash deposit','TXN000029'),
(30,'Transfer',1500.00,'2024-02-08 14:35:00','Transfer to another account','TXN000030');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(31,'Deposit',4800.00,'2024-02-09 09:10:00','Salary deposit','TXN000031'),
(32,'Withdrawal',550.00,'2024-02-10 11:20:00','ATM withdrawal','TXN000032'),
(33,'Payment',320.00,'2024-02-11 14:35:00','Electricity bill','TXN000033'),
(34,'Transfer',950.00,'2024-02-12 15:50:00','Transfer to another account','TXN000034'),
(35,'Deposit',2700.00,'2024-02-13 09:40:00','Cash deposit','TXN000035'),

(36,'Withdrawal',620.00,'2024-02-14 12:25:00','ATM withdrawal','TXN000036'),
(37,'Deposit',5100.00,'2024-02-15 08:55:00','Salary deposit','TXN000037'),
(38,'Payment',180.00,'2024-02-16 16:15:00','Internet bill','TXN000038'),
(39,'Transfer',1350.00,'2024-02-17 13:30:00','Internal transfer','TXN000039'),
(40,'Deposit',3600.00,'2024-02-18 10:45:00','Cash deposit','TXN000040'),

(41,'Withdrawal',700.00,'2024-02-19 11:05:00','ATM withdrawal','TXN000041'),
(42,'Deposit',6200.00,'2024-02-20 09:15:00','Salary deposit','TXN000042'),
(43,'Payment',245.00,'2024-02-21 15:20:00','Water bill','TXN000043'),
(44,'Transfer',880.00,'2024-02-22 14:10:00','Transfer to savings','TXN000044'),
(45,'Deposit',2950.00,'2024-02-23 10:30:00','Cash deposit','TXN000045'),

(46,'Withdrawal',480.00,'2024-02-24 12:40:00','ATM withdrawal','TXN000046'),
(47,'Deposit',7300.00,'2024-02-25 09:00:00','Salary deposit','TXN000047'),
(48,'Payment',390.00,'2024-02-26 17:00:00','Phone bill','TXN000048'),
(49,'Transfer',1750.00,'2024-02-27 13:45:00','Bank transfer','TXN000049'),
(50,'Deposit',4100.00,'2024-02-28 09:25:00','Cash deposit','TXN000050'),

(51,'Withdrawal',900.00,'2024-02-29 11:15:00','ATM withdrawal','TXN000051'),
(52,'Deposit',5600.00,'2024-03-01 08:50:00','Salary deposit','TXN000052'),
(53,'Payment',275.00,'2024-03-02 15:40:00','Gas bill','TXN000053'),
(54,'Transfer',1200.00,'2024-03-03 14:20:00','Transfer to another account','TXN000054'),
(55,'Deposit',3850.00,'2024-03-04 10:10:00','Cash deposit','TXN000055'),

(56,'Withdrawal',520.00,'2024-03-05 12:30:00','ATM withdrawal','TXN000056'),
(57,'Deposit',6900.00,'2024-03-06 09:05:00','Salary deposit','TXN000057'),
(58,'Payment',165.00,'2024-03-07 16:25:00','Mobile recharge','TXN000058'),
(59,'Transfer',980.00,'2024-03-08 13:10:00','Internal transfer','TXN000059'),
(60,'Deposit',4500.00,'2024-03-09 09:45:00','Cash deposit','TXN000060');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(61,'Withdrawal',780.00,'2024-03-10 10:15:00','ATM withdrawal','TXN000061'),
(62,'Deposit',5400.00,'2024-03-11 09:05:00','Salary deposit','TXN000062'),
(63,'Payment',310.00,'2024-03-12 15:20:00','Electricity bill','TXN000063'),
(64,'Transfer',1450.00,'2024-03-13 13:40:00','Transfer to another account','TXN000064'),
(65,'Deposit',3600.00,'2024-03-14 08:50:00','Cash deposit','TXN000065'),

(66,'Withdrawal',420.00,'2024-03-15 11:35:00','ATM withdrawal','TXN000066'),
(67,'Deposit',6800.00,'2024-03-16 09:10:00','Salary deposit','TXN000067'),
(68,'Payment',260.00,'2024-03-17 16:00:00','Internet bill','TXN000068'),
(69,'Transfer',900.00,'2024-03-18 14:25:00','Internal transfer','TXN000069'),
(70,'Deposit',4150.00,'2024-03-19 10:05:00','Cash deposit','TXN000070'),

(71,'Withdrawal',600.00,'2024-03-20 12:10:00','ATM withdrawal','TXN000071'),
(72,'Deposit',7200.00,'2024-03-21 09:00:00','Salary deposit','TXN000072'),
(73,'Payment',175.00,'2024-03-22 15:40:00','Phone bill','TXN000073'),
(74,'Transfer',1600.00,'2024-03-23 13:55:00','Transfer to family member','TXN000074'),
(75,'Deposit',2900.00,'2024-03-24 10:20:00','Cash deposit','TXN000075'),

(76,'Withdrawal',850.00,'2024-03-25 11:50:00','ATM withdrawal','TXN000076'),
(77,'Deposit',6400.00,'2024-03-26 09:15:00','Salary deposit','TXN000077'),
(78,'Payment',240.00,'2024-03-27 16:35:00','Water bill','TXN000078'),
(79,'Transfer',1325.00,'2024-03-28 14:05:00','Transfer to another account','TXN000079'),
(80,'Deposit',3750.00,'2024-03-29 09:40:00','Cash deposit','TXN000080'),

(81,'Withdrawal',510.00,'2024-03-30 12:00:00','ATM withdrawal','TXN000081'),
(82,'Deposit',5900.00,'2024-03-31 08:45:00','Salary deposit','TXN000082'),
(83,'Payment',290.00,'2024-04-01 15:30:00','Gas bill','TXN000083'),
(84,'Transfer',1100.00,'2024-04-02 13:20:00','Internal transfer','TXN000084'),
(85,'Deposit',3400.00,'2024-04-03 10:10:00','Cash deposit','TXN000085'),

(86,'Withdrawal',680.00,'2024-04-04 11:40:00','ATM withdrawal','TXN000086'),
(87,'Deposit',7600.00,'2024-04-05 09:05:00','Salary deposit','TXN000087'),
(88,'Payment',215.00,'2024-04-06 16:15:00','Mobile recharge','TXN000088'),
(89,'Transfer',950.00,'2024-04-07 14:30:00','Bank transfer','TXN000089'),
(90,'Deposit',4700.00,'2024-04-08 09:55:00','Cash deposit','TXN000090');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(91,'Withdrawal',720.00,'2024-04-09 10:20:00','ATM withdrawal','TXN000091'),
(92,'Deposit',5800.00,'2024-04-10 09:10:00','Salary deposit','TXN000092'),
(93,'Payment',340.00,'2024-04-11 15:25:00','Electricity bill','TXN000093'),
(94,'Transfer',1650.00,'2024-04-12 13:50:00','Transfer to another account','TXN000094'),
(95,'Deposit',3950.00,'2024-04-13 08:55:00','Cash deposit','TXN000095'),

(96,'Withdrawal',490.00,'2024-04-14 11:45:00','ATM withdrawal','TXN000096'),
(97,'Deposit',8100.00,'2024-04-15 09:05:00','Salary deposit','TXN000097'),
(98,'Payment',210.00,'2024-04-16 16:10:00','Internet bill','TXN000098'),
(99,'Transfer',1250.00,'2024-04-17 14:35:00','Internal transfer','TXN000099'),
(100,'Deposit',4600.00,'2024-04-18 10:15:00','Cash deposit','TXN000100'),

(101,'Withdrawal',640.00,'2024-04-19 12:05:00','ATM withdrawal','TXN000101'),
(102,'Deposit',6900.00,'2024-04-20 09:20:00','Salary deposit','TXN000102'),
(103,'Payment',260.00,'2024-04-21 15:45:00','Water bill','TXN000103'),
(104,'Transfer',1450.00,'2024-04-22 13:15:00','Transfer to family member','TXN000104'),
(105,'Deposit',3700.00,'2024-04-23 09:50:00','Cash deposit','TXN000105'),

(106,'Withdrawal',870.00,'2024-04-24 11:30:00','ATM withdrawal','TXN000106'),
(107,'Deposit',9200.00,'2024-04-25 08:40:00','Salary deposit','TXN000107'),
(108,'Payment',180.00,'2024-04-26 16:20:00','Mobile recharge','TXN000108'),
(109,'Transfer',980.00,'2024-04-27 14:10:00','Bank transfer','TXN000109'),
(110,'Deposit',5100.00,'2024-04-28 09:35:00','Cash deposit','TXN000110'),

(111,'Withdrawal',550.00,'2024-04-29 12:15:00','ATM withdrawal','TXN000111'),
(112,'Deposit',6300.00,'2024-04-30 09:05:00','Salary deposit','TXN000112'),
(113,'Payment',295.00,'2024-05-01 15:10:00','Gas bill','TXN000113'),
(114,'Transfer',1200.00,'2024-05-02 13:45:00','Transfer to another account','TXN000114'),
(115,'Deposit',4400.00,'2024-05-03 10:05:00','Cash deposit','TXN000115'),

(116,'Withdrawal',760.00,'2024-05-04 11:40:00','ATM withdrawal','TXN000116'),
(117,'Deposit',7500.00,'2024-05-05 08:50:00','Salary deposit','TXN000117'),
(118,'Payment',230.00,'2024-05-06 16:30:00','Phone bill','TXN000118'),
(119,'Transfer',1700.00,'2024-05-07 14:20:00','Internal transfer','TXN000119'),
(120,'Deposit',3900.00,'2024-05-08 09:45:00','Cash deposit','TXN000120');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(121,'Withdrawal',690.00,'2024-05-09 10:15:00','ATM withdrawal','TXN000121'),
(122,'Deposit',8400.00,'2024-05-10 09:00:00','Salary deposit','TXN000122'),
(123,'Payment',310.00,'2024-05-11 15:30:00','Electricity bill','TXN000123'),
(124,'Transfer',1850.00,'2024-05-12 13:40:00','Transfer to another account','TXN000124'),
(125,'Deposit',4200.00,'2024-05-13 08:55:00','Cash deposit','TXN000125'),

(126,'Withdrawal',510.00,'2024-05-14 11:50:00','ATM withdrawal','TXN000126'),
(127,'Deposit',6900.00,'2024-05-15 09:10:00','Salary deposit','TXN000127'),
(128,'Payment',260.00,'2024-05-16 16:20:00','Internet bill','TXN000128'),
(129,'Transfer',990.00,'2024-05-17 14:05:00','Internal transfer','TXN000129'),
(130,'Deposit',5300.00,'2024-05-18 09:45:00','Cash deposit','TXN000130'),

(131,'Withdrawal',780.00,'2024-05-19 12:20:00','ATM withdrawal','TXN000131'),
(132,'Deposit',7600.00,'2024-05-20 08:40:00','Salary deposit','TXN000132'),
(133,'Payment',195.00,'2024-05-21 15:15:00','Water bill','TXN000133'),
(134,'Transfer',1450.00,'2024-05-22 13:50:00','Transfer to family member','TXN000134'),
(135,'Deposit',3900.00,'2024-05-23 10:00:00','Cash deposit','TXN000135'),

(136,'Withdrawal',620.00,'2024-05-24 11:35:00','ATM withdrawal','TXN000136'),
(137,'Deposit',9500.00,'2024-05-25 09:05:00','Salary deposit','TXN000137'),
(138,'Payment',285.00,'2024-05-26 16:05:00','Gas bill','TXN000138'),
(139,'Transfer',1300.00,'2024-05-27 14:30:00','Bank transfer','TXN000139'),
(140,'Deposit',4800.00,'2024-05-28 09:20:00','Cash deposit','TXN000140'),

(141,'Withdrawal',860.00,'2024-05-29 12:10:00','ATM withdrawal','TXN000141'),
(142,'Deposit',6100.00,'2024-05-30 08:55:00','Salary deposit','TXN000142'),
(143,'Payment',245.00,'2024-05-31 15:45:00','Phone bill','TXN000143'),
(144,'Transfer',1180.00,'2024-06-01 13:20:00','Transfer to another account','TXN000144'),
(145,'Deposit',5600.00,'2024-06-02 10:10:00','Cash deposit','TXN000145'),

(146,'Withdrawal',570.00,'2024-06-03 11:25:00','ATM withdrawal','TXN000146'),
(147,'Deposit',8800.00,'2024-06-04 09:15:00','Salary deposit','TXN000147'),
(148,'Payment',220.00,'2024-06-05 16:40:00','Mobile recharge','TXN000148'),
(149,'Transfer',1550.00,'2024-06-06 14:15:00','Internal transfer','TXN000149'),
(150,'Deposit',4700.00,'2024-06-07 09:35:00','Cash deposit','TXN000150');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(1,'Withdrawal',450.00,'2024-06-08 10:20:00','ATM withdrawal','TXN000151'),
(2,'Deposit',6200.00,'2024-06-09 09:10:00','Salary deposit','TXN000152'),
(3,'Payment',180.00,'2024-06-10 15:40:00','Electricity bill','TXN000153'),
(4,'Transfer',1350.00,'2024-06-11 13:25:00','Transfer to another account','TXN000154'),
(5,'Deposit',4100.00,'2024-06-12 08:50:00','Cash deposit','TXN000155'),

(6,'Withdrawal',720.00,'2024-06-13 11:35:00','ATM withdrawal','TXN000156'),
(7,'Deposit',7800.00,'2024-06-14 09:00:00','Salary deposit','TXN000157'),
(8,'Payment',260.00,'2024-06-15 16:15:00','Internet bill','TXN000158'),
(9,'Transfer',980.00,'2024-06-16 14:05:00','Internal transfer','TXN000159'),
(10,'Deposit',5300.00,'2024-06-17 09:40:00','Cash deposit','TXN000160'),

(11,'Withdrawal',610.00,'2024-06-18 12:15:00','ATM withdrawal','TXN000161'),
(12,'Deposit',6500.00,'2024-06-19 08:45:00','Salary deposit','TXN000162'),
(13,'Payment',295.00,'2024-06-20 15:30:00','Water bill','TXN000163'),
(14,'Transfer',1120.00,'2024-06-21 13:50:00','Transfer to family member','TXN000164'),
(15,'Deposit',3600.00,'2024-06-22 10:00:00','Cash deposit','TXN000165'),

(16,'Withdrawal',850.00,'2024-06-23 11:45:00','ATM withdrawal','TXN000166'),
(17,'Deposit',9100.00,'2024-06-24 09:05:00','Salary deposit','TXN000167'),
(18,'Payment',210.00,'2024-06-25 16:00:00','Phone bill','TXN000168'),
(19,'Transfer',1460.00,'2024-06-26 14:20:00','Bank transfer','TXN000169'),
(20,'Deposit',4700.00,'2024-06-27 09:30:00','Cash deposit','TXN000170'),

(21,'Withdrawal',530.00,'2024-06-28 12:05:00','ATM withdrawal','TXN000171'),
(22,'Deposit',7300.00,'2024-06-29 08:55:00','Salary deposit','TXN000172'),
(23,'Payment',340.00,'2024-06-30 15:20:00','Gas bill','TXN000173'),
(24,'Transfer',980.00,'2024-07-01 13:40:00','Transfer to another account','TXN000174'),
(25,'Deposit',5200.00,'2024-07-02 10:10:00','Cash deposit','TXN000175'),

(26,'Withdrawal',760.00,'2024-07-03 11:50:00','ATM withdrawal','TXN000176'),
(27,'Deposit',8800.00,'2024-07-04 09:10:00','Salary deposit','TXN000177'),
(28,'Payment',175.00,'2024-07-05 16:10:00','Mobile recharge','TXN000178'),
(29,'Transfer',1200.00,'2024-07-06 14:00:00','Internal transfer','TXN000179'),
(30,'Deposit',4400.00,'2024-07-07 09:45:00','Cash deposit','TXN000180');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(31,'Withdrawal',640.00,'2024-07-08 10:15:00','ATM withdrawal','TXN000181'),
(32,'Deposit',7900.00,'2024-07-09 09:05:00','Salary deposit','TXN000182'),
(33,'Payment',230.00,'2024-07-10 15:35:00','Electricity bill','TXN000183'),
(34,'Transfer',1650.00,'2024-07-11 13:20:00','Transfer to another account','TXN000184'),
(35,'Deposit',4800.00,'2024-07-12 08:50:00','Cash deposit','TXN000185'),

(36,'Withdrawal',510.00,'2024-07-13 11:40:00','ATM withdrawal','TXN000186'),
(37,'Deposit',6900.00,'2024-07-14 09:00:00','Salary deposit','TXN000187'),
(38,'Payment',320.00,'2024-07-15 16:20:00','Internet bill','TXN000188'),
(39,'Transfer',1180.00,'2024-07-16 14:10:00','Internal transfer','TXN000189'),
(40,'Deposit',5500.00,'2024-07-17 09:45:00','Cash deposit','TXN000190'),

(41,'Withdrawal',860.00,'2024-07-18 12:25:00','ATM withdrawal','TXN000191'),
(42,'Deposit',8200.00,'2024-07-19 08:55:00','Salary deposit','TXN000192'),
(43,'Payment',195.00,'2024-07-20 15:15:00','Water bill','TXN000193'),
(44,'Transfer',1420.00,'2024-07-21 13:50:00','Transfer to family member','TXN000194'),
(45,'Deposit',3900.00,'2024-07-22 10:05:00','Cash deposit','TXN000195'),

(46,'Withdrawal',720.00,'2024-07-23 11:30:00','ATM withdrawal','TXN000196'),
(47,'Deposit',9300.00,'2024-07-24 09:10:00','Salary deposit','TXN000197'),
(48,'Payment',260.00,'2024-07-25 16:00:00','Phone bill','TXN000198'),
(49,'Transfer',1750.00,'2024-07-26 14:30:00','Bank transfer','TXN000199'),
(50,'Deposit',4700.00,'2024-07-27 09:20:00','Cash deposit','TXN000200'),

(51,'Withdrawal',580.00,'2024-07-28 12:10:00','ATM withdrawal','TXN000201'),
(52,'Deposit',6100.00,'2024-07-29 09:00:00','Salary deposit','TXN000202'),
(53,'Payment',340.00,'2024-07-30 15:40:00','Gas bill','TXN000203'),
(54,'Transfer',1250.00,'2024-07-31 13:25:00','Transfer to another account','TXN000204'),
(55,'Deposit',5400.00,'2024-08-01 10:10:00','Cash deposit','TXN000205'),

(56,'Withdrawal',690.00,'2024-08-02 11:45:00','ATM withdrawal','TXN000206'),
(57,'Deposit',8700.00,'2024-08-03 09:15:00','Salary deposit','TXN000207'),
(58,'Payment',210.00,'2024-08-04 16:10:00','Mobile recharge','TXN000208'),
(59,'Transfer',1360.00,'2024-08-05 14:05:00','Internal transfer','TXN000209'),
(60,'Deposit',4600.00,'2024-08-06 09:40:00','Cash deposit','TXN000210');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(61,'Withdrawal',740.00,'2024-08-07 10:15:00','ATM withdrawal','TXN000211'),
(62,'Deposit',6800.00,'2024-08-08 09:05:00','Salary deposit','TXN000212'),
(63,'Payment',250.00,'2024-08-09 15:30:00','Electricity bill','TXN000213'),
(64,'Transfer',1540.00,'2024-08-10 13:20:00','Transfer to another account','TXN000214'),
(65,'Deposit',5100.00,'2024-08-11 08:50:00','Cash deposit','TXN000215'),

(66,'Withdrawal',620.00,'2024-08-12 11:40:00','ATM withdrawal','TXN000216'),
(67,'Deposit',9200.00,'2024-08-13 09:00:00','Salary deposit','TXN000217'),
(68,'Payment',310.00,'2024-08-14 16:20:00','Internet bill','TXN000218'),
(69,'Transfer',1290.00,'2024-08-15 14:10:00','Internal transfer','TXN000219'),
(70,'Deposit',4700.00,'2024-08-16 09:45:00','Cash deposit','TXN000220'),

(71,'Withdrawal',540.00,'2024-08-17 12:15:00','ATM withdrawal','TXN000221'),
(72,'Deposit',7600.00,'2024-08-18 09:05:00','Salary deposit','TXN000222'),
(73,'Payment',220.00,'2024-08-19 15:10:00','Water bill','TXN000223'),
(74,'Transfer',1680.00,'2024-08-20 13:45:00','Transfer to family member','TXN000224'),
(75,'Deposit',3950.00,'2024-08-21 10:00:00','Cash deposit','TXN000225'),

(76,'Withdrawal',880.00,'2024-08-22 11:30:00','ATM withdrawal','TXN000226'),
(77,'Deposit',8500.00,'2024-08-23 09:10:00','Salary deposit','TXN000227'),
(78,'Payment',260.00,'2024-08-24 16:00:00','Phone bill','TXN000228'),
(79,'Transfer',1475.00,'2024-08-25 14:20:00','Bank transfer','TXN000229'),
(80,'Deposit',5200.00,'2024-08-26 09:25:00','Cash deposit','TXN000230'),

(81,'Withdrawal',690.00,'2024-08-27 12:05:00','ATM withdrawal','TXN000231'),
(82,'Deposit',6400.00,'2024-08-28 09:00:00','Salary deposit','TXN000232'),
(83,'Payment',185.00,'2024-08-29 15:40:00','Gas bill','TXN000233'),
(84,'Transfer',1190.00,'2024-08-30 13:30:00','Transfer to another account','TXN000234'),
(85,'Deposit',4550.00,'2024-08-31 10:10:00','Cash deposit','TXN000235'),

(86,'Withdrawal',570.00,'2024-09-01 11:45:00','ATM withdrawal','TXN000236'),
(87,'Deposit',9700.00,'2024-09-02 09:15:00','Salary deposit','TXN000237'),
(88,'Payment',235.00,'2024-09-03 16:10:00','Mobile recharge','TXN000238'),
(89,'Transfer',1380.00,'2024-09-04 14:05:00','Internal transfer','TXN000239'),
(90,'Deposit',4900.00,'2024-09-05 09:40:00','Cash deposit','TXN000240');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(91,'Withdrawal',610.00,'2024-09-06 10:20:00','ATM withdrawal','TXN000241'),
(92,'Deposit',7100.00,'2024-09-07 09:10:00','Salary deposit','TXN000242'),
(93,'Payment',280.00,'2024-09-08 15:25:00','Electricity bill','TXN000243'),
(94,'Transfer',1580.00,'2024-09-09 13:35:00','Transfer to another account','TXN000244'),
(95,'Deposit',4300.00,'2024-09-10 08:50:00','Cash deposit','TXN000245'),

(96,'Withdrawal',750.00,'2024-09-11 11:40:00','ATM withdrawal','TXN000246'),
(97,'Deposit',8600.00,'2024-09-12 09:00:00','Salary deposit','TXN000247'),
(98,'Payment',240.00,'2024-09-13 16:10:00','Internet bill','TXN000248'),
(99,'Transfer',1310.00,'2024-09-14 14:20:00','Internal transfer','TXN000249'),
(100,'Deposit',5600.00,'2024-09-15 09:35:00','Cash deposit','TXN000250'),

(101,'Withdrawal',590.00,'2024-09-16 12:05:00','ATM withdrawal','TXN000251'),
(102,'Deposit',6800.00,'2024-09-17 08:55:00','Salary deposit','TXN000252'),
(103,'Payment',210.00,'2024-09-18 15:30:00','Water bill','TXN000253'),
(104,'Transfer',1490.00,'2024-09-19 13:45:00','Transfer to family member','TXN000254'),
(105,'Deposit',4700.00,'2024-09-20 10:10:00','Cash deposit','TXN000255'),

(106,'Withdrawal',820.00,'2024-09-21 11:25:00','ATM withdrawal','TXN000256'),
(107,'Deposit',9100.00,'2024-09-22 09:15:00','Salary deposit','TXN000257'),
(108,'Payment',330.00,'2024-09-23 16:00:00','Phone bill','TXN000258'),
(109,'Transfer',1720.00,'2024-09-24 14:15:00','Bank transfer','TXN000259'),
(110,'Deposit',5100.00,'2024-09-25 09:45:00','Cash deposit','TXN000260'),

(111,'Withdrawal',660.00,'2024-09-26 12:10:00','ATM withdrawal','TXN000261'),
(112,'Deposit',7400.00,'2024-09-27 09:05:00','Salary deposit','TXN000262'),
(113,'Payment',260.00,'2024-09-28 15:20:00','Gas bill','TXN000263'),
(114,'Transfer',1160.00,'2024-09-29 13:50:00','Transfer to another account','TXN000264'),
(115,'Deposit',3900.00,'2024-09-30 10:00:00','Cash deposit','TXN000265'),

(116,'Withdrawal',710.00,'2024-10-01 11:35:00','ATM withdrawal','TXN000266'),
(117,'Deposit',8200.00,'2024-10-02 09:10:00','Salary deposit','TXN000267'),
(118,'Payment',195.00,'2024-10-03 16:20:00','Mobile recharge','TXN000268'),
(119,'Transfer',1390.00,'2024-10-04 14:00:00','Internal transfer','TXN000269'),
(120,'Deposit',4800.00,'2024-10-05 09:30:00','Cash deposit','TXN000270');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(121,'Withdrawal',640.00,'2024-10-06 10:15:00','ATM withdrawal','TXN000271'),
(122,'Deposit',7800.00,'2024-10-07 09:05:00','Salary deposit','TXN000272'),
(123,'Payment',225.00,'2024-10-08 15:25:00','Electricity bill','TXN000273'),
(124,'Transfer',1640.00,'2024-10-09 13:40:00','Transfer to another account','TXN000274'),
(125,'Deposit',5100.00,'2024-10-10 08:50:00','Cash deposit','TXN000275'),

(126,'Withdrawal',580.00,'2024-10-11 11:35:00','ATM withdrawal','TXN000276'),
(127,'Deposit',9200.00,'2024-10-12 09:10:00','Salary deposit','TXN000277'),
(128,'Payment',340.00,'2024-10-13 16:15:00','Internet bill','TXN000278'),
(129,'Transfer',1180.00,'2024-10-14 14:05:00','Internal transfer','TXN000279'),
(130,'Deposit',4600.00,'2024-10-15 09:45:00','Cash deposit','TXN000280'),

(131,'Withdrawal',730.00,'2024-10-16 12:05:00','ATM withdrawal','TXN000281'),
(132,'Deposit',6900.00,'2024-10-17 08:55:00','Salary deposit','TXN000282'),
(133,'Payment',210.00,'2024-10-18 15:20:00','Water bill','TXN000283'),
(134,'Transfer',1530.00,'2024-10-19 13:50:00','Transfer to family member','TXN000284'),
(135,'Deposit',5400.00,'2024-10-20 10:00:00','Cash deposit','TXN000285'),

(136,'Withdrawal',860.00,'2024-10-21 11:30:00','ATM withdrawal','TXN000286'),
(137,'Deposit',9700.00,'2024-10-22 09:05:00','Salary deposit','TXN000287'),
(138,'Payment',275.00,'2024-10-23 16:00:00','Phone bill','TXN000288'),
(139,'Transfer',1460.00,'2024-10-24 14:25:00','Bank transfer','TXN000289'),
(140,'Deposit',4950.00,'2024-10-25 09:35:00','Cash deposit','TXN000290'),

(141,'Withdrawal',610.00,'2024-10-26 12:15:00','ATM withdrawal','TXN000291'),
(142,'Deposit',8300.00,'2024-10-27 09:00:00','Salary deposit','TXN000292'),
(143,'Payment',250.00,'2024-10-28 15:40:00','Gas bill','TXN000293'),
(144,'Transfer',1290.00,'2024-10-29 13:20:00','Transfer to another account','TXN000294'),
(145,'Deposit',5700.00,'2024-10-30 10:10:00','Cash deposit','TXN000295'),

(146,'Withdrawal',790.00,'2024-10-31 11:50:00','ATM withdrawal','TXN000296'),
(147,'Deposit',8800.00,'2024-11-01 09:15:00','Salary deposit','TXN000297'),
(148,'Payment',185.00,'2024-11-02 16:10:00','Mobile recharge','TXN000298'),
(149,'Transfer',1710.00,'2024-11-03 14:00:00','Internal transfer','TXN000299'),
(150,'Deposit',5200.00,'2024-11-04 09:40:00','Cash deposit','TXN000300');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(1,'Withdrawal',680.00,'2024-11-05 10:10:00','ATM withdrawal','TXN000301'),
(2,'Deposit',7200.00,'2024-11-06 09:00:00','Salary deposit','TXN000302'),
(3,'Payment',230.00,'2024-11-07 15:20:00','Electricity bill','TXN000303'),
(4,'Transfer',1420.00,'2024-11-08 13:40:00','Transfer to another account','TXN000304'),
(5,'Deposit',4900.00,'2024-11-09 09:10:00','Cash deposit','TXN000305'),

(6,'Withdrawal',590.00,'2024-11-10 11:35:00','ATM withdrawal','TXN000306'),
(7,'Deposit',8600.00,'2024-11-11 08:55:00','Salary deposit','TXN000307'),
(8,'Payment',310.00,'2024-11-12 16:10:00','Internet bill','TXN000308'),
(9,'Transfer',1180.00,'2024-11-13 14:15:00','Internal transfer','TXN000309'),
(10,'Deposit',5500.00,'2024-11-14 09:30:00','Cash deposit','TXN000310'),

(11,'Withdrawal',770.00,'2024-11-15 12:10:00','ATM withdrawal','TXN000311'),
(12,'Deposit',6700.00,'2024-11-16 09:15:00','Salary deposit','TXN000312'),
(13,'Payment',210.00,'2024-11-17 15:25:00','Water bill','TXN000313'),
(14,'Transfer',1590.00,'2024-11-18 13:50:00','Transfer to family member','TXN000314'),
(15,'Deposit',4300.00,'2024-11-19 10:05:00','Cash deposit','TXN000315'),

(16,'Withdrawal',640.00,'2024-11-20 11:45:00','ATM withdrawal','TXN000316'),
(17,'Deposit',9100.00,'2024-11-21 09:05:00','Salary deposit','TXN000317'),
(18,'Payment',280.00,'2024-11-22 16:00:00','Phone bill','TXN000318'),
(19,'Transfer',1370.00,'2024-11-23 14:20:00','Bank transfer','TXN000319'),
(20,'Deposit',5100.00,'2024-11-24 09:40:00','Cash deposit','TXN000320'),

(21,'Withdrawal',530.00,'2024-11-25 12:00:00','ATM withdrawal','TXN000321'),
(22,'Deposit',7900.00,'2024-11-26 08:50:00','Salary deposit','TXN000322'),
(23,'Payment',245.00,'2024-11-27 15:35:00','Gas bill','TXN000323'),
(24,'Transfer',1240.00,'2024-11-28 13:30:00','Transfer to another account','TXN000324'),
(25,'Deposit',4650.00,'2024-11-29 10:15:00','Cash deposit','TXN000325'),

(26,'Withdrawal',850.00,'2024-11-30 11:20:00','ATM withdrawal','TXN000326'),
(27,'Deposit',9800.00,'2024-12-01 09:10:00','Salary deposit','TXN000327'),
(28,'Payment',190.00,'2024-12-02 16:20:00','Mobile recharge','TXN000328'),
(29,'Transfer',1520.00,'2024-12-03 14:05:00','Internal transfer','TXN000329'),
(30,'Deposit',5800.00,'2024-12-04 09:35:00','Cash deposit','TXN000330');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(31,'Withdrawal',620.00,'2024-12-05 10:15:00','ATM withdrawal','TXN000331'),
(32,'Deposit',8100.00,'2024-12-06 09:00:00','Salary deposit','TXN000332'),
(33,'Payment',260.00,'2024-12-07 15:30:00','Electricity bill','TXN000333'),
(34,'Transfer',1430.00,'2024-12-08 13:45:00','Transfer to another account','TXN000334'),
(35,'Deposit',5200.00,'2024-12-09 09:10:00','Cash deposit','TXN000335'),

(36,'Withdrawal',710.00,'2024-12-10 11:25:00','ATM withdrawal','TXN000336'),
(37,'Deposit',7600.00,'2024-12-11 08:55:00','Salary deposit','TXN000337'),
(38,'Payment',180.00,'2024-12-12 16:15:00','Internet bill','TXN000338'),
(39,'Transfer',1210.00,'2024-12-13 14:05:00','Internal transfer','TXN000339'),
(40,'Deposit',4700.00,'2024-12-14 09:35:00','Cash deposit','TXN000340'),

(41,'Withdrawal',830.00,'2024-12-15 12:10:00','ATM withdrawal','TXN000341'),
(42,'Deposit',9200.00,'2024-12-16 09:15:00','Salary deposit','TXN000342'),
(43,'Payment',245.00,'2024-12-17 15:20:00','Water bill','TXN000343'),
(44,'Transfer',1670.00,'2024-12-18 13:55:00','Transfer to family member','TXN000344'),
(45,'Deposit',4100.00,'2024-12-19 10:00:00','Cash deposit','TXN000345'),

(46,'Withdrawal',560.00,'2024-12-20 11:45:00','ATM withdrawal','TXN000346'),
(47,'Deposit',9900.00,'2024-12-21 09:05:00','Salary deposit','TXN000347'),
(48,'Payment',315.00,'2024-12-22 16:10:00','Phone bill','TXN000348'),
(49,'Transfer',1510.00,'2024-12-23 14:30:00','Bank transfer','TXN000349'),
(50,'Deposit',5300.00,'2024-12-24 09:40:00','Cash deposit','TXN000350'),

(51,'Withdrawal',690.00,'2024-12-25 12:00:00','ATM withdrawal','TXN000351'),
(52,'Deposit',7100.00,'2024-12-26 08:50:00','Salary deposit','TXN000352'),
(53,'Payment',290.00,'2024-12-27 15:40:00','Gas bill','TXN000353'),
(54,'Transfer',1320.00,'2024-12-28 13:20:00','Transfer to another account','TXN000354'),
(55,'Deposit',4950.00,'2024-12-29 10:10:00','Cash deposit','TXN000355'),

(56,'Withdrawal',770.00,'2024-12-30 11:30:00','ATM withdrawal','TXN000356'),
(57,'Deposit',8700.00,'2024-12-31 09:10:00','Salary deposit','TXN000357'),
(58,'Payment',205.00,'2025-01-01 16:20:00','Mobile recharge','TXN000358'),
(59,'Transfer',1480.00,'2025-01-02 14:10:00','Internal transfer','TXN000359'),
(60,'Deposit',5600.00,'2025-01-03 09:30:00','Cash deposit','TXN000360');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(61,'Withdrawal',650.00,'2025-01-04 10:20:00','ATM withdrawal','TXN000361'),
(62,'Deposit',8400.00,'2025-01-05 09:05:00','Salary deposit','TXN000362'),
(63,'Payment',235.00,'2025-01-06 15:25:00','Electricity bill','TXN000363'),
(64,'Transfer',1560.00,'2025-01-07 13:40:00','Transfer to another account','TXN000364'),
(65,'Deposit',5100.00,'2025-01-08 08:55:00','Cash deposit','TXN000365'),

(66,'Withdrawal',790.00,'2025-01-09 11:35:00','ATM withdrawal','TXN000366'),
(67,'Deposit',9300.00,'2025-01-10 09:10:00','Salary deposit','TXN000367'),
(68,'Payment',320.00,'2025-01-11 16:15:00','Internet bill','TXN000368'),
(69,'Transfer',1180.00,'2025-01-12 14:05:00','Internal transfer','TXN000369'),
(70,'Deposit',4600.00,'2025-01-13 09:45:00','Cash deposit','TXN000370'),

(71,'Withdrawal',540.00,'2025-01-14 12:10:00','ATM withdrawal','TXN000371'),
(72,'Deposit',7200.00,'2025-01-15 08:50:00','Salary deposit','TXN000372'),
(73,'Payment',275.00,'2025-01-16 15:35:00','Water bill','TXN000373'),
(74,'Transfer',1630.00,'2025-01-17 13:25:00','Transfer to family member','TXN000374'),
(75,'Deposit',3900.00,'2025-01-18 10:15:00','Cash deposit','TXN000375'),

(76,'Withdrawal',880.00,'2025-01-19 11:50:00','ATM withdrawal','TXN000376'),
(77,'Deposit',9800.00,'2025-01-20 09:00:00','Salary deposit','TXN000377'),
(78,'Payment',195.00,'2025-01-21 16:20:00','Phone bill','TXN000378'),
(79,'Transfer',1490.00,'2025-01-22 14:15:00','Bank transfer','TXN000379'),
(80,'Deposit',5200.00,'2025-01-23 09:35:00','Cash deposit','TXN000380'),

(81,'Withdrawal',610.00,'2025-01-24 12:05:00','ATM withdrawal','TXN000381'),
(82,'Deposit',7600.00,'2025-01-25 09:10:00','Salary deposit','TXN000382'),
(83,'Payment',260.00,'2025-01-26 15:40:00','Gas bill','TXN000383'),
(84,'Transfer',1270.00,'2025-01-27 13:50:00','Transfer to another account','TXN000384'),
(85,'Deposit',4700.00,'2025-01-28 10:00:00','Cash deposit','TXN000385'),

(86,'Withdrawal',730.00,'2025-01-29 11:25:00','ATM withdrawal','TXN000386'),
(87,'Deposit',8900.00,'2025-01-30 09:15:00','Salary deposit','TXN000387'),
(88,'Payment',220.00,'2025-01-31 16:05:00','Mobile recharge','TXN000388'),
(89,'Transfer',1540.00,'2025-02-01 14:20:00','Internal transfer','TXN000389'),
(90,'Deposit',5500.00,'2025-02-02 09:40:00','Cash deposit','TXN000390');
INSERT INTO Transactions
(account_id,
transaction_type,
amount,
transaction_date,
description,
reference_number)
VALUES

(91,'Withdrawal',680.00,'2025-02-03 10:10:00','ATM withdrawal','TXN000391'),
(92,'Deposit',8100.00,'2025-02-04 09:00:00','Salary deposit','TXN000392'),
(93,'Payment',245.00,'2025-02-05 15:25:00','Electricity bill','TXN000393'),
(94,'Transfer',1620.00,'2025-02-06 13:40:00','Transfer to another account','TXN000394'),
(95,'Deposit',4950.00,'2025-02-07 08:55:00','Cash deposit','TXN000395'),

(96,'Withdrawal',570.00,'2025-02-08 11:35:00','ATM withdrawal','TXN000396'),
(97,'Deposit',9500.00,'2025-02-09 09:10:00','Salary deposit','TXN000397'),
(98,'Payment',310.00,'2025-02-10 16:20:00','Internet bill','TXN000398'),
(99,'Transfer',1410.00,'2025-02-11 14:15:00','Internal transfer','TXN000399'),
(100,'Deposit',5600.00,'2025-02-12 09:30:00','Cash deposit','TXN000400');