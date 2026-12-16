-- ============================================================
-- LIBRARY MANAGEMENT SYSTEM
-- SQL CODE FROM THE SUBMITTED PHASE 3 AND PHASE 4 DOCUMENTS
-- Student details omitted from this copy.
-- Database: LibraryDB | MySQL 8.0
--
-- Phase 1: Case study / requirements document (no SQL code).
-- Phase 2: ER model and relational mapping (design, no executable SQL).
-- Phase 3: Database, 14 tables, sample records and 7 JOIN queries.
-- Phase 4: 2 cursor procedures, 2 stored procedures, 2 functions, 2 triggers.
--
-- Run Phase 3 first on a fresh database. Run Phase 4 after Phase 3.
-- If LibraryDB already exists with the Phase 3 tables and sample data,
-- skip the Phase 3 section and run only the Phase 4 section.
-- ============================================================

-- ==================== PHASE 3 ================================
CREATE DATABASE IF NOT EXISTS LibraryDB;
USE LibraryDB;
CREATE TABLE Member (
Member_ID INT PRIMARY KEY,
First_Name VARCHAR(50) NOT NULL,
Middle_Name VARCHAR(50),
Last_Name VARCHAR(50) NOT NULL,
Email VARCHAR(120) UNIQUE,
Street VARCHAR(120), City VARCHAR(60), State VARCHAR(60), Postal_Code VARCHAR(15),
Join_Date DATE NOT NULL,
Membership_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
CHECK (Membership_Status IN ('Active','Inactive','Suspended'))
);
CREATE TABLE Member_Phone (
Member_ID INT NOT NULL,
Phone_Number VARCHAR(20) NOT NULL,
PRIMARY KEY (Member_ID, Phone_Number),
FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID)
);
CREATE TABLE Staff (
Staff_ID INT PRIMARY KEY,
First_Name VARCHAR(50) NOT NULL, Last_Name VARCHAR(50) NOT NULL,
Email VARCHAR(120) UNIQUE, Phone VARCHAR(20),
Role VARCHAR(40) NOT NULL,
Employment_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
CHECK (Employment_Status IN ('Active','Inactive'))
);
CREATE TABLE Publisher (
Publisher_ID INT PRIMARY KEY,
Publisher_Name VARCHAR(120) NOT NULL,
Street VARCHAR(120), City VARCHAR(60), State VARCHAR(60), Postal_Code VARCHAR(15),
Contact_Email VARCHAR(120), Website VARCHAR(200)
);
CREATE TABLE Author (
Author_ID INT PRIMARY KEY,
First_Name VARCHAR(50) NOT NULL, Last_Name VARCHAR(50) NOT NULL,
Country VARCHAR(60), Biography TEXT
);
CREATE TABLE Category (
Category_ID INT PRIMARY KEY,
Category_Name VARCHAR(80) NOT NULL UNIQUE,
Description TEXT
);
CREATE TABLE Book_Title (
Title_ID INT PRIMARY KEY,
ISBN VARCHAR(20) UNIQUE,
Title VARCHAR(200) NOT NULL,
Edition VARCHAR(30), Publication_Year SMALLINT,
Language VARCHAR(40),
Publisher_ID INT, Category_ID INT,
FOREIGN KEY (Publisher_ID) REFERENCES Publisher(Publisher_ID),
FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID),
CHECK (Publication_Year IS NULL OR Publication_Year BETWEEN 1000 AND 2100)
);
CREATE TABLE Book_Author (
Title_ID INT NOT NULL, Author_ID INT NOT NULL,
Author_Order SMALLINT NOT NULL DEFAULT 1,
Contribution_Role VARCHAR(40) NOT NULL DEFAULT 'Author',
PRIMARY KEY (Title_ID, Author_ID),
FOREIGN KEY (Title_ID) REFERENCES Book_Title(Title_ID),
FOREIGN KEY (Author_ID) REFERENCES Author(Author_ID),
CHECK (Author_Order > 0)
);
CREATE TABLE Branch (
Branch_ID INT PRIMARY KEY,
Branch_Name VARCHAR(100) NOT NULL,
Street VARCHAR(120), City VARCHAR(60), State VARCHAR(60), Postal_Code VARCHAR(15),
Contact_Phone VARCHAR(20)
);
CREATE TABLE Book_Copy (
Copy_ID INT PRIMARY KEY,
Title_ID INT NOT NULL, Branch_ID INT NOT NULL,
Accession_Number VARCHAR(40) NOT NULL UNIQUE,
Acquisition_Date DATE, Shelf_Location VARCHAR(50),
Copy_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
Copy_Condition VARCHAR(30) NOT NULL DEFAULT 'Good',
FOREIGN KEY (Title_ID) REFERENCES Book_Title(Title_ID),
FOREIGN KEY (Branch_ID) REFERENCES Branch(Branch_ID),
CHECK (Copy_Status IN ('Available','On Loan','Reserved','Lost','Withdrawn'))
);
CREATE TABLE Loan (
Loan_ID INT PRIMARY KEY,
Copy_ID INT NOT NULL, Member_ID INT NOT NULL, Issued_By_Staff_ID INT NOT NULL,
Issue_Date DATE NOT NULL, Due_Date DATE NOT NULL, Return_Date DATE,
Loan_Status VARCHAR(20) NOT NULL DEFAULT 'Open',
FOREIGN KEY (Copy_ID) REFERENCES Book_Copy(Copy_ID),
FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
FOREIGN KEY (Issued_By_Staff_ID) REFERENCES Staff(Staff_ID),
CHECK (Due_Date >= Issue_Date),
CHECK (Return_Date IS NULL OR Return_Date >= Issue_Date),
CHECK (Loan_Status IN ('Open','Returned','Overdue','Lost'))
);
CREATE TABLE Reservation (
Reservation_ID INT PRIMARY KEY,
Title_ID INT NOT NULL, Member_ID INT NOT NULL,
Request_Date DATE NOT NULL, Queue_Position INT,
Reservation_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
FOREIGN KEY (Title_ID) REFERENCES Book_Title(Title_ID),
FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
CHECK (Queue_Position IS NULL OR Queue_Position > 0),
CHECK (Reservation_Status IN ('Active','Fulfilled','Cancelled','Expired'))
);
CREATE TABLE Fine (
Fine_ID INT PRIMARY KEY,
Loan_ID INT NOT NULL,
Fine_Amount DECIMAL(10,2) NOT NULL,
Assessed_Date DATE NOT NULL, Fine_Reason VARCHAR(200),
Fine_Status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
FOREIGN KEY (Loan_ID) REFERENCES Loan(Loan_ID),
CHECK (Fine_Amount >= 0),
CHECK (Fine_Status IN ('Unpaid','Partially Paid','Paid','Waived'))
);
CREATE TABLE Fine_Payment (
Payment_ID INT PRIMARY KEY,
Fine_ID INT NOT NULL, Received_By_Staff_ID INT NOT NULL,
Payment_Date DATE NOT NULL, Amount_Paid DECIMAL(10,2) NOT NULL,
Payment_Method VARCHAR(30) NOT NULL,
Receipt_Number VARCHAR(40) NOT NULL UNIQUE,
FOREIGN KEY (Fine_ID) REFERENCES Fine(Fine_ID),
FOREIGN KEY (Received_By_Staff_ID) REFERENCES Staff(Staff_ID),
CHECK (Amount_Paid > 0)
);
8. SQL INSERT Statements with Sample Records
The following are illustrative sample records created only to demonstrate that the tables can be populated and queried.
They are not represented as real library records.
USE LibraryDB;
INSERT INTO Member VALUES
(1,'Aarav',NULL,'Sharma','aarav@example.com','12 Park Road','Ludhiana','Punjab','141001','2025-01-10','Active'),
(2,'Diya',NULL,'Kaur','diya@example.com','8 Model Town','Ludhiana','Punjab','141002','2025-02-15','Active');
INSERT INTO Member_Phone VALUES (1,'9876500001'),(1,'9876500002'),(2,'9876500003');
INSERT INTO Staff VALUES
(10,'Riya','Verma','riya.staff@example.com','9876511111','Librarian','Active'),
(11,'Kabir','Singh','kabir.staff@example.com','9876522222','Assistant','Active');
INSERT INTO Publisher VALUES
(20,'North Star Press','4 Market Road','Delhi','Delhi','110001','contact@northstar.example','https://northstar.example');
INSERT INTO Author VALUES
(30,'Mira','Kapoor','India','Writes educational titles.'),
(31,'Dev','Mehta','India','Writes technology titles.');
INSERT INTO Category VALUES (40,'Database Systems','Database and data management books.');
INSERT INTO Book_Title VALUES
(50,'9780000000001','Database Fundamentals','2nd',2024,'English',20,40);
INSERT INTO Book_Author VALUES (50,30,1,'Author'),(50,31,2,'Co-author');
INSERT INTO Branch VALUES
(60,'Central Library','1 Library Street','Ludhiana','Punjab','141001','01610000000');
INSERT INTO Book_Copy VALUES
(70,50,60,'ACC-00070','2025-03-01','A-01-01','Available','Good'),
(71,50,60,'ACC-00071','2025-03-01','A-01-02','On Loan','Good');
INSERT INTO Loan VALUES
(80,71,1,10,'2025-04-01','2025-04-15',NULL,'Open');
INSERT INTO Reservation VALUES
(90,50,2,'2025-04-02',1,'Active');
INSERT INTO Fine VALUES
(100,80,50.00,'2025-04-20','Illustrative overdue fine','Unpaid');
INSERT INTO Fine_Payment VALUES
(110,100,11,'2025-04-21',20.00,'Cash','RCT-00110');
9. SQL Queries Demonstrating Table Relationships and JOIN
Operations
-- 1. List titles with publisher and category
SELECT bt.Title_ID, bt.Title, p.Publisher_Name, c.Category_Name
FROM Book_Title bt
LEFT JOIN Publisher p ON p.Publisher_ID = bt.Publisher_ID
LEFT JOIN Category c ON c.Category_ID = bt.Category_ID;
-- 2. List each title with its authors
SELECT bt.Title, a.First_Name, a.Last_Name, ba.Author_Order, ba.Contribution_Role
FROM Book_Title bt
JOIN Book_Author ba ON ba.Title_ID = bt.Title_ID
JOIN Author a ON a.Author_ID = ba.Author_ID
ORDER BY bt.Title_ID, ba.Author_Order;
-- 3. Show physical copies with branch and title
SELECT bc.Copy_ID, bt.Title, br.Branch_Name, bc.Shelf_Location, bc.Copy_Status
FROM Book_Copy bc
JOIN Book_Title bt ON bt.Title_ID = bc.Title_ID
JOIN Branch br ON br.Branch_ID = bc.Branch_ID;
-- 4. Show loans with member, copy, title and issuing staff
SELECT l.Loan_ID, m.First_Name, m.Last_Name, bt.Title,
l.Issue_Date, l.Due_Date, s.First_Name AS Staff_First_Name
FROM Loan l
JOIN Member m ON m.Member_ID = l.Member_ID
JOIN Book_Copy bc ON bc.Copy_ID = l.Copy_ID
JOIN Book_Title bt ON bt.Title_ID = bc.Title_ID
JOIN Staff s ON s.Staff_ID = l.Issued_By_Staff_ID;
-- 5. Show fines and payments, including unpaid fine balances
SELECT f.Fine_ID, f.Fine_Amount,
COALESCE(SUM(fp.Amount_Paid),0) AS Total_Paid,
f.Fine_Amount - COALESCE(SUM(fp.Amount_Paid),0) AS Balance
FROM Fine f
LEFT JOIN Fine_Payment fp ON fp.Fine_ID = f.Fine_ID
GROUP BY f.Fine_ID, f.Fine_Amount;
-- 6. Show reservations with member and title
SELECT r.Reservation_ID, m.First_Name, m.Last_Name, bt.Title,
r.Request_Date, r.Queue_Position, r.Reservation_Status
FROM Reservation r
JOIN Member m ON m.Member_ID = r.Member_ID
JOIN Book_Title bt ON bt.Title_ID = r.Title_ID;
-- 7. Verify member phone values
SELECT m.Member_ID, m.First_Name, mp.Phone_Number
FROM Member m
JOIN Member_Phone mp ON mp.Member_ID = m.Member_ID
ORDER BY m.Member_ID;

-- ==================== PHASE 4 ================================

-- Phase 4 stored program 1
-- A1. CURSOR: Generate_Overdue_Loans_Report
-- ---------------------------------------------------------
DROP PROCEDURE IF EXISTS Generate_Overdue_Loans_Report;
DELIMITER $$
CREATE PROCEDURE Generate_Overdue_Loans_Report()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_loan_id INT;
DECLARE v_member_id INT;
DECLARE v_member_name VARCHAR(110);
DECLARE v_title VARCHAR(200);
DECLARE v_due_date DATE;
DECLARE v_overdue_days INT;
DECLARE overdue_cursor CURSOR FOR
SELECT l.Loan_ID,
m.Member_ID,
CONCAT(m.First_Name, ' ', m.Last_Name),
bt.Title,
l.Due_Date,
DATEDIFF(CURDATE(), l.Due_Date)
FROM Loan l
JOIN Member m ON m.Member_ID = l.Member_ID
JOIN Book_Copy bc ON bc.Copy_ID = l.Copy_ID
JOIN Book_Title bt ON bt.Title_ID = bc.Title_ID
WHERE l.Return_Date IS NULL
AND l.Loan_Status IN ('Open', 'Overdue')
AND l.Due_Date < CURDATE()
ORDER BY l.Due_Date;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
DROP TEMPORARY TABLE IF EXISTS tmp_overdue_report;
RESIGNAL;
END;
DROP TEMPORARY TABLE IF EXISTS tmp_overdue_report;
CREATE TEMPORARY TABLE tmp_overdue_report (
Loan_ID INT,
Member_ID INT,
Member_Name VARCHAR(110),
Book_Title VARCHAR(200),
Due_Date DATE,
Overdue_Days INT
);
OPEN overdue_cursor;
overdue_loop: LOOP
FETCH overdue_cursor
INTO v_loan_id, v_member_id, v_member_name,
v_title, v_due_date, v_overdue_days;
IF v_done = 1 THEN
LEAVE overdue_loop;
END IF;
INSERT INTO tmp_overdue_report
VALUES (v_loan_id, v_member_id, v_member_name,
v_title, v_due_date, v_overdue_days);
END LOOP;
CLOSE overdue_cursor;
SELECT * FROM tmp_overdue_report ORDER BY Due_Date;
DROP TEMPORARY TABLE IF EXISTS tmp_overdue_report;
END$$
DELIMITER ;
-- Execute:
CALL Generate_Overdue_Loans_Report();
-- ---------------------------------------------------------

-- Phase 4 stored program 2
-- A2. CURSOR: Generate_Unpaid_Fines_Report
-- ---------------------------------------------------------
DROP PROCEDURE IF EXISTS Generate_Unpaid_Fines_Report;
DELIMITER $$
CREATE PROCEDURE Generate_Unpaid_Fines_Report()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_fine_id INT;
DECLARE v_loan_id INT;
DECLARE v_member_name VARCHAR(110);
DECLARE v_fine_amount DECIMAL(10,2);
DECLARE v_total_paid DECIMAL(10,2);
DECLARE v_balance DECIMAL(10,2);
DECLARE fine_cursor CURSOR FOR
SELECT f.Fine_ID,
l.Loan_ID,
CONCAT(m.First_Name, ' ', m.Last_Name),
f.Fine_Amount,
COALESCE(SUM(fp.Amount_Paid), 0),
f.Fine_Amount - COALESCE(SUM(fp.Amount_Paid), 0)
FROM Fine f
JOIN Loan l ON l.Loan_ID = f.Loan_ID
JOIN Member m ON m.Member_ID = l.Member_ID
LEFT JOIN Fine_Payment fp ON fp.Fine_ID = f.Fine_ID
WHERE f.Fine_Status IN ('Unpaid', 'Partially Paid')
GROUP BY f.Fine_ID, l.Loan_ID, m.First_Name, m.Last_Name,
f.Fine_Amount
HAVING f.Fine_Amount - COALESCE(SUM(fp.Amount_Paid), 0) > 0
ORDER BY f.Fine_ID;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
DROP TEMPORARY TABLE IF EXISTS tmp_unpaid_fines;
RESIGNAL;
END;
DROP TEMPORARY TABLE IF EXISTS tmp_unpaid_fines;
CREATE TEMPORARY TABLE tmp_unpaid_fines (
Fine_ID INT,
Loan_ID INT,
Member_Name VARCHAR(110),
Fine_Amount DECIMAL(10,2),
Total_Paid DECIMAL(10,2),
Outstanding_Balance DECIMAL(10,2)
);
OPEN fine_cursor;
fine_loop: LOOP
FETCH fine_cursor
INTO v_fine_id, v_loan_id, v_member_name,
v_fine_amount, v_total_paid, v_balance;
IF v_done = 1 THEN
LEAVE fine_loop;
END IF;
INSERT INTO tmp_unpaid_fines
VALUES (v_fine_id, v_loan_id, v_member_name,
v_fine_amount, v_total_paid, v_balance);
END LOOP;
CLOSE fine_cursor;
SELECT * FROM tmp_unpaid_fines ORDER BY Fine_ID;
DROP TEMPORARY TABLE IF EXISTS tmp_unpaid_fines;
END$$
DELIMITER ;
-- Execute:
CALL Generate_Unpaid_Fines_Report();
-- ---------------------------------------------------------

-- Phase 4 stored program 3
-- B1. STORED PROCEDURE: Issue_Book
-- ---------------------------------------------------------
DROP PROCEDURE IF EXISTS Issue_Book;
DELIMITER $$
CREATE PROCEDURE Issue_Book(
IN p_loan_id INT,
IN p_copy_id INT,
IN p_member_id INT,
IN p_staff_id INT,
IN p_issue_date DATE,
IN p_due_date DATE
)
BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE v_copy_status VARCHAR(20);
DECLARE v_member_status VARCHAR(20);
DECLARE v_staff_status VARCHAR(20);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
RESIGNAL;
END;
START TRANSACTION;
IF p_due_date < p_issue_date THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Due date cannot be earlier than issue date';
END IF;
SELECT COUNT(*), MAX(Copy_Status)
INTO v_count, v_copy_status
FROM Book_Copy
WHERE Copy_ID = p_copy_id;
IF v_count = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Book copy does not exist';
END IF;
IF v_copy_status <> 'Available' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Book copy is not available';
END IF;
SELECT COUNT(*), MAX(Membership_Status)
INTO v_count, v_member_status
FROM Member
WHERE Member_ID = p_member_id;
IF v_count = 0 OR v_member_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Member does not exist or is not active';
END IF;
SELECT COUNT(*), MAX(Employment_Status)
INTO v_count, v_staff_status
FROM Staff
WHERE Staff_ID = p_staff_id;
IF v_count = 0 OR v_staff_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Staff member does not exist or is not active';
END IF;
SELECT COUNT(*) INTO v_count
FROM Loan
WHERE Copy_ID = p_copy_id
AND Return_Date IS NULL
AND Loan_Status IN ('Open', 'Overdue');
IF v_count > 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'This copy already has an open loan';
END IF;
INSERT INTO Loan
(Loan_ID, Copy_ID, Member_ID, Issued_By_Staff_ID,
Issue_Date, Due_Date, Return_Date, Loan_Status)
VALUES
(p_loan_id, p_copy_id, p_member_id, p_staff_id,
p_issue_date, p_due_date, NULL, 'Open');
UPDATE Book_Copy
SET Copy_Status = 'On Loan'
WHERE Copy_ID = p_copy_id;
COMMIT;
SELECT 'Book issued successfully' AS Message, p_loan_id AS Loan_ID;
END$$
DELIMITER ;
-- Example execution (uses available Copy_ID 70 from Phase 3):
-- CALL Issue_Book(81, 70, 2, 10, '2026-12-08', '2026-12-22');
-- ---------------------------------------------------------

-- Phase 4 stored program 4
-- B2. STORED PROCEDURE: Return_Book
-- ---------------------------------------------------------
DROP PROCEDURE IF EXISTS Return_Book;
DELIMITER $$
CREATE PROCEDURE Return_Book(
IN p_loan_id INT,
IN p_return_date DATE
)
BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE v_copy_id INT;
DECLARE v_loan_status VARCHAR(20);
DECLARE v_issue_date DATE;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
RESIGNAL;
END;
START TRANSACTION;
SELECT COUNT(*), MAX(Copy_ID), MAX(Loan_Status), MAX(Issue_Date)
INTO v_count, v_copy_id, v_loan_status, v_issue_date
FROM Loan
WHERE Loan_ID = p_loan_id;
IF v_count = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Loan record does not exist';
END IF;
IF v_loan_status = 'Returned' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'This book has already been returned';
END IF;
IF p_return_date < v_issue_date THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Return date cannot be earlier than issue date';
END IF;
UPDATE Loan
SET Return_Date = p_return_date,
Loan_Status = 'Returned'
WHERE Loan_ID = p_loan_id;
UPDATE Book_Copy
SET Copy_Status = 'Available'
WHERE Copy_ID = v_copy_id;
COMMIT;
SELECT 'Book returned successfully' AS Message, p_loan_id AS Loan_ID;
END$$
DELIMITER ;
-- Example execution after the Issue_Book example:
-- CALL Return_Book(81, '2026-12-10');
-- ---------------------------------------------------------

-- Phase 4 stored program 5
-- C1. FUNCTION: Calculate_Overdue_Days
-- ---------------------------------------------------------
DROP FUNCTION IF EXISTS Calculate_Overdue_Days;
DELIMITER $$
CREATE FUNCTION Calculate_Overdue_Days(p_loan_id INT)
RETURNS INT
READS SQL DATA
BEGIN
DECLARE v_days INT DEFAULT NULL;
DECLARE v_due_date DATE;
DECLARE v_return_date DATE;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_days = NULL;
SELECT Due_Date, Return_Date
INTO v_due_date, v_return_date
FROM Loan
WHERE Loan_ID = p_loan_id;
IF v_days IS NULL AND v_due_date IS NULL THEN
RETURN NULL;
END IF;
SET v_days = GREATEST(
DATEDIFF(COALESCE(v_return_date, CURDATE()), v_due_date),
0
);
RETURN v_days;
END$$
DELIMITER ;
-- Execute:
-- SELECT Calculate_Overdue_Days(80) AS Overdue_Days;
-- ---------------------------------------------------------

-- Phase 4 stored program 6
-- C2. FUNCTION: Calculate_Fine_Balance
-- ---------------------------------------------------------
DROP FUNCTION IF EXISTS Calculate_Fine_Balance;
DELIMITER $$
CREATE FUNCTION Calculate_Fine_Balance(p_fine_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
DECLARE v_fine_amount DECIMAL(10,2) DEFAULT NULL;
DECLARE v_total_paid DECIMAL(10,2) DEFAULT 0.00;
DECLARE CONTINUE HANDLER FOR NOT FOUND
SET v_fine_amount = NULL;
SELECT f.Fine_Amount,
COALESCE(SUM(fp.Amount_Paid), 0)
INTO v_fine_amount, v_total_paid
FROM Fine f
LEFT JOIN Fine_Payment fp ON fp.Fine_ID = f.Fine_ID
WHERE f.Fine_ID = p_fine_id
GROUP BY f.Fine_ID, f.Fine_Amount;
IF v_fine_amount IS NULL THEN
RETURN NULL;
END IF;
RETURN GREATEST(v_fine_amount - v_total_paid, 0.00);
END$$
DELIMITER ;
-- Execute:
-- SELECT Calculate_Fine_Balance(100) AS Remaining_Balance;
-- ---------------------------------------------------------

-- Phase 4 stored program 7
-- D1. TRIGGER: Before_Loan_Insert
-- ---------------------------------------------------------
DROP TRIGGER IF EXISTS Before_Loan_Insert;
DELIMITER $$
CREATE TRIGGER Before_Loan_Insert
BEFORE INSERT ON Loan
FOR EACH ROW
BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE v_copy_status VARCHAR(20);
DECLARE v_member_status VARCHAR(20);
DECLARE v_staff_status VARCHAR(20);
IF NEW.Due_Date < NEW.Issue_Date THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Due date cannot be earlier than issue date';
END IF;
SELECT COUNT(*), MAX(Copy_Status)
INTO v_count, v_copy_status
FROM Book_Copy
WHERE Copy_ID = NEW.Copy_ID;
IF v_count = 0 OR v_copy_status <> 'Available' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Loan rejected: book copy is not available';
END IF;
SELECT COUNT(*), MAX(Membership_Status)
INTO v_count, v_member_status
FROM Member
WHERE Member_ID = NEW.Member_ID;
IF v_count = 0 OR v_member_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Loan rejected: member is not active';
END IF;
SELECT COUNT(*), MAX(Employment_Status)
INTO v_count, v_staff_status
FROM Staff
WHERE Staff_ID = NEW.Issued_By_Staff_ID;
IF v_count = 0 OR v_staff_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Loan rejected: staff member is not active';
END IF;
SELECT COUNT(*) INTO v_count
FROM Loan
WHERE Copy_ID = NEW.Copy_ID
AND Return_Date IS NULL
AND Loan_Status IN ('Open', 'Overdue');
IF v_count > 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Loan rejected: copy already has an open loan';
END IF;
END$$
DELIMITER ;
-- ---------------------------------------------------------

-- Phase 4 stored program 8
-- D2. TRIGGER: Before_Payment_Insert
-- ---------------------------------------------------------
DROP TRIGGER IF EXISTS Before_Payment_Insert;
DELIMITER $$
CREATE TRIGGER Before_Payment_Insert
BEFORE INSERT ON Fine_Payment
FOR EACH ROW
BEGIN
DECLARE v_count INT DEFAULT 0;
DECLARE v_fine_amount DECIMAL(10,2);
DECLARE v_total_paid DECIMAL(10,2);
DECLARE v_staff_status VARCHAR(20);
IF NEW.Amount_Paid <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
END IF;
SELECT COUNT(*), MAX(Fine_Amount)
INTO v_count, v_fine_amount
FROM Fine
WHERE Fine_ID = NEW.Fine_ID;
IF v_count = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Fine record does not exist';
END IF;
SELECT COUNT(*), MAX(Employment_Status)
INTO v_count, v_staff_status
FROM Staff
WHERE Staff_ID = NEW.Received_By_Staff_ID;
IF v_count = 0 OR v_staff_status <> 'Active' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment rejected: staff member is not active';
END IF;
SELECT COALESCE(SUM(Amount_Paid), 0)
INTO v_total_paid
FROM Fine_Payment
WHERE Fine_ID = NEW.Fine_ID;
IF v_total_paid + NEW.Amount_Paid > v_fine_amount THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Payment exceeds the outstanding fine balance';
END IF;
UPDATE Fine
SET Fine_Status =
CASE
WHEN v_total_paid + NEW.Amount_Paid = v_fine_amount
THEN 'Paid'
WHEN v_total_paid + NEW.Amount_Paid > 0
THEN 'Partially Paid'
ELSE 'Unpaid'
END
WHERE Fine_ID = NEW.Fine_ID;
END$$
DELIMITER ;
-- ---------------------------------------------------------

-- ==================== PHASE 4 EXECUTION ======================
-- Run each command when you want to test that program.
CALL Generate_Overdue_Loans_Report();
CALL Generate_Unpaid_Fines_Report();
-- Issue_Book example: run only once when Copy_ID 70 is Available.
-- CALL Issue_Book(81, 70, 2, 10, '2026-12-08', '2026-12-22');
-- Return_Book example: run only after the matching issue succeeds.
-- CALL Return_Book(81, '2026-12-10');
SELECT Calculate_Overdue_Days(80) AS Overdue_Days;
SELECT Calculate_Fine_Balance(100) AS Remaining_Balance;

-- Trigger tests are described in the Phase 4 report. Run valid and
-- invalid INSERT tests separately; invalid cases should raise SQLSTATE 45000.
-- The sample Fine_ID 100 has a 50.00 fine and 20.00 already paid.
-- The example 30.00 payment completes it; do not insert it more than once.
