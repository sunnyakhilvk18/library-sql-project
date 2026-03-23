create database lib_db;
USE lib_db;
CREATE TABLE writers (
writer_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100) NOT NULL,
email VARCHAR(100),
country VARCHAR(50)
);

-- --borrowers(lib members)

CREATE TABLE borrowers(
borrower_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100) NOT NULL ,
email VARCHAR(100),
phone VARCHAR(20),
joined_date DATE
);

-- books

CREATE TABLE books (
book_id INT PRIMARY KEY AUTO_INCREMENT,
title VARCHAR(200) NOT NULL,
genre VARCHAR(50),
writer_id INT,
price DECIMAL(8,2),
published DATE
);



-- DISTRIBUTORS 
CREATE TABLE distributors(
dist_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100),
city VARCHAR(60),
contact VARCHAR(100)
);


-- BRANCHES
CREATE TABLE branches(
branch_id  INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100),
city VARCHAR(60),
dist_id INT
);




-- STEP 3 ADD FKS by creating 2 tables and update 


-- Book copies (physical copies per branch)

CREATE TABLE book_copies (
copy_id INT PRIMARY KEY AUTO_INCREMENT,
book_id INT NOT NULL,
branch_id INT NOT NULL,
status ENUM('available','borrowed','damaged') DEFAULT 'available',
FOREIGN KEY (book_id) REFERENCES books(book_id),
FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

-- Book credits (borrow history)
DROP TABLE IF EXISTS book_credits;
CREATE TABLE book_credits (
  credit_id   INT PRIMARY KEY AUTO_INCREMENT,
  borrower_id INT NOT NULL,
  copy_id     INT NOT NULL,
  borrow_date DATE NOT NULL,
  return_date DATE,
  FOREIGN KEY (borrower_id) REFERENCES borrowers(borrower_id),
  FOREIGN KEY (copy_id)     REFERENCES book_copies(copy_id)
);


-- Add FK to books (after both tables exist)
ALTER TABLE books
  ADD FOREIGN KEY (writer_id) REFERENCES writers(writer_id);

ALTER TABLE branches
  ADD FOREIGN KEY (dist_id) REFERENCES distributors(dist_id);



-- INSERT ELEMENTS IN TO THE TABLES




-- Insert writers


-- 1. WRITERS (5)
INSERT INTO writers (name, email, country) VALUES
('Chetan Bhagat',  'cb@mail.com', 'India'),
('Amish Tripathi', 'at@mail.com', 'India'),
('R.K. Narayan',   'rk@mail.com', 'India'),
('Arundhati Roy',  'ar@mail.com', 'India'),
('Vikram Seth',    'vs@mail.com', 'India');

-- 2. DISTRIBUTORS (5)
INSERT INTO distributors (name, city, contact) VALUES
('Penguin India',     'Delhi',     'penguin@dist.com'),
('HarperCollins IN',  'Mumbai',    'hc@dist.com'),
('Rupa Publications', 'Delhi',     'rupa@dist.com'),
('Westland Books',    'Chennai',   'west@dist.com'),
('Hachette India',    'Hyderabad', 'hach@dist.com');

-- 3. BRANCHES (3)
INSERT INTO branches (name, city, dist_id) VALUES
('Central Library', 'Hyderabad',    5),
('North Branch',    'Secunderabad', 1),
('South Branch',    'Mehdipatnam',  3);

-- 4. BORROWERS (5)
INSERT INTO borrowers (name, email, phone, joined_date) VALUES
('Akhil Sharma', 'akhil@mail.com', '9000000001', '2022-01-15'),
('Priya Reddy',  'priya@mail.com', '9000000002', '2022-03-10'),
('Rahul Verma',  'rahul@mail.com', '9000000003', '2022-05-22'),
('Sneha Patel',  'sneha@mail.com', '9000000004', '2022-07-08'),
('Karan Mehta',  'karan@mail.com', '9000000005', '2022-09-17');

-- 5. BOOKS (5)
INSERT INTO books (title, genre, writer_id, price, published) VALUES
('2 States',                 'Fiction',    1, 250.00, '2009-10-01'),
('The Immortals of Meluha',  'Mythology',  2, 350.00, '2010-02-01'),
('Malgudi Days',             'Short Stories', 3, 180.00, '1943-01-01'),
('The God of Small Things',  'Literary Fiction', 4, 299.00, '1997-05-01'),
('A Suitable Boy',           'Literary Fiction', 5, 499.00, '1993-03-01');

-- 6. BOOK COPIES (10 — 2 per book)
INSERT INTO book_copies (book_id, branch_id, status) VALUES
(1, 1, 'available'),
(1, 2, 'borrowed'),
(2, 1, 'available'),
(2, 3, 'available'),
(3, 2, 'borrowed'),
(3, 3, 'available'),
(4, 1, 'available'),
(4, 2, 'damaged'),
(5, 1, 'borrowed'),
(5, 3, 'available');

-- 7. BOOK CREDITS (10)
INSERT INTO book_credits (borrower_id, copy_id, borrow_date, return_date) VALUES
(1, 2,  '2024-01-05', '2024-01-19'),
(2, 5,  '2024-01-10', NULL),
(3, 8,  '2024-02-01', '2024-02-15'),
(4, 9,  '2024-02-10', NULL),
(5, 3,  '2024-03-01', '2024-03-15'),
(1, 6,  '2024-03-10', NULL),
(2, 1,  '2024-04-01', '2024-04-15'),
(3, 4,  '2024-04-10', '2024-04-24'),
(4, 7,  '2024-05-01', NULL),
(5, 10, '2024-05-10', '2024-05-24');


SELECT * FROM borrowers;
SELECT copy_id FROM book_copies;








-- Q1: Books with writer name (INNER JOIN)
SELECT b.title, b.genre, w.name AS author, b.price
FROM books b
JOIN writers w ON b.writer_id = w.writer_id;

-- Q2: Copy count per branch
SELECT br.name, COUNT(bc.copy_id) AS total_copies
FROM branches br
LEFT JOIN book_copies bc ON br.branch_id = bc.branch_id
GROUP BY br.name
ORDER BY total_copies DESC;

-- Q3: Currently borrowed books (not returned)
SELECT bo.name AS borrower, bk.title, cr.borrow_date
FROM book_credits cr
JOIN borrowers bo ON cr.borrower_id = bo.borrower_id
JOIN book_copies cp  ON cr.copy_id = cp.copy_id
JOIN books bk       ON cp.book_id = bk.book_id
WHERE cr.return_date IS NULL;

-- Q4: Top borrowers
SELECT bo.name, COUNT(*) AS total_borrows
FROM book_credits cr
JOIN borrowers bo ON cr.borrower_id = bo.borrower_id
GROUP BY bo.name
ORDER BY total_borrows DESC LIMIT 5;

-- Q5: Books never borrowed
SELECT bk.title
FROM books bk
LEFT JOIN book_copies cp ON bk.book_id = cp.book_id
LEFT JOIN book_credits cr ON cp.copy_id = cr.copy_id
WHERE cr.credit_id IS NULL;

-- Q6: Date formatting
SELECT bo.name,
  DATE_FORMAT(cr.borrow_date, '%d %M %Y') AS borrowed_on,
  DATE_FORMAT(cr.return_date, '%d %M %Y') AS returned_on
FROM book_credits cr
JOIN borrowers bo ON cr.borrower_id = bo.borrower_id;

-- Q9: Overdue books (borrowed 14+ days ago, not returned)
SELECT bo.name, bk.title,
  DATEDIFF(CURDATE(), cr.borrow_date) AS days_overdue
FROM book_credits cr
JOIN borrowers bo ON cr.borrower_id = bo.borrower_id
JOIN book_copies cp ON cr.copy_id = cp.copy_id
JOIN books bk ON cp.book_id = bk.book_id
WHERE cr.return_date IS NULL
  AND DATEDIFF(CURDATE(), cr.borrow_date) > 14
ORDER BY days_overdue DESC;





