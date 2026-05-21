-- 1.1 thiết kế bảng dữ liệu 
CREATE DATABASE dtb_insurance_company;
USE dtb_insurance_company;

CREATE TABLE customers(
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL DEFAULT(CURRENT_DATE())
);

CREATE TABLE insurance_packages(
	package_id VARCHAR(10) PRIMARY KEY,
	package_name VARCHAR(100) NOT NULL,
	max_limit DECIMAL(18,2) CHECK( max_limit > 0 ),
	base_premium DECIMAL(18,2) CHECK(base_premium >0)
);

CREATE TABLE policies(
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    package_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (package_id) REFERENCES insurance_packages(package_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CHECK(end_date > start_date ),
    `status` VARCHAR(50) NOT NULL 
    CHECK ( `status` IN ('Active', 'Expired', 'Cancelled'))
);

CREATE TABLE claims(
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date DATE NOT NULL DEFAULT(CURRENT_DATE()),
    claim_ammount DECIMAL(18,2) NOT NULL CHECK (claim_ammount > 0),
    `status` VARCHAR(50) NOT NULL DEFAULT('Pending') CHECK( `status` IN('Pending', 'Approved', 'Rejected')),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE claim_processing_log(
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id  VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL,
    record_at DATETIME NOT NULL DEFAULT(CURRENT_TIMESTAMP),
    processor VARCHAR(100) NOT NULL,
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

INSERT INTO customers VALUES
('C001', 'NGUYEN HOANG LONG', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'TRAN THI KIM AN', '09088877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'LE HOANG NAM', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'PHAM MINH DUC', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'HOANG THU THAO', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO insurance_packages VALUES
('PKG01', 'Bảo hiểm sức khỏe Gold', '500000000', '5000000'),
('PKG02', 'Bảo Hiểm Ô tô Liberty', '1000000000', '15000000'),
('PKG03', 'Bảo hiểm nhân thọ An Bình', '2000000000', '25000000'),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', '100000000', '1000000'),
('PKG05', 'Bảo hiểm tai nạn 24/7', '200000000', '2500000');

INSERT INTO policies VALUES
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

INSERT INTO claims VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO claim_processing_log VALUES
('L001', 'CLM901','Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
('L002', 'CLM901','Chấp nhận bồi thường xe tai nan', '2024-06-20 14:30', 'Admin_01'),
('L003', 'CLM902','Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
('L004', 'CLM904','Từ chối do lỗi có ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
('L005', 'CLM905','Đang thanh toán qua tài khoản', '2025-02-15 08:30', 'Accountant_01');

-- 1.3 CẬP NHẬP VÀ XÓA DỮ LIỆU 
-- CÂU 1:
SET SQL_SAFE_UPDATES =0;
UPDATE insurance_packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;
 -- CÂU 2:
DELETE FROM claim_processing_log 
WHERE record_at < '2025-06-20';

-- PHẨN 2:
-- CÂU 1: 
SELECT *
FROM policies 
WHERE status = 'Active' AND end_date < '2026-12-30';
-- CÂU 2: 
SELECT full_name, email
FROM customers
WHERE full_name LIKE '%Hoang%' AND join_date > '2025-01-01';
-- CÂU 3:
SELECT *
FROM claims
ORDER BY claim_ammount DESC
LIMIT 3
OFFSET 1;

-- PHẦN 3: 
-- CÂU 1: 
SELECT c.full_name, ip.package_name, p.start_date, ca.claim_ammount
FROM customers c
LEFT JOIN policies p ON p.customer_id = c.customer_id
LEFT JOIN insurance_packages ip ON ip.package_id = p.package_id
LEFT JOIN claims ca ON ca.policy_id = p.policy_id;
 
-- CÂU 2:
SELECT c.full_name, COUNT(ca.claim_id), SUM(ca.claim_ammount), ca.status
FROM customers c
INNER JOIN policies p ON p.customer_id = c.customer_id
INNER JOIN claims ca ON p.policy_id = ca.policy_id
WHERE ca.status = 'Approved'
GROUP BY c.full_name
ORDER BY c.full_name DESC
LIMIT 1;

-- CÂU 3: 
SELECT package_id,package_name,max_limit,base_premium
FROM insurance_packages
WHERE package_id IN(SELECT package_id FROM policies)
ORDER BY package_name DESC
LIMIT 1;

-- PHẦN 4: 
-- CÂU 1:
CREATE INDEX idx_policy_status_date
ON policies(status,start_date);

-- CÂU 2:
CREATE VIEW vw_customer_summary AS
SELECT c.full_name, COUNT(ca.claim_id), SUM(ca.claim_ammount)
FROM customers c
INNER JOIN policies p ON p.customer_id = c.customer_id
INNER JOIN claims ca ON p.policy_id = ca.policy_id
GROUP BY c.full_name;

-- PHẦN 5:
-- CÂU 1: 
DELIMITER //

CREATE TRIGGER trg_after_claim_approved
AFTER INSERT ON claims
FOR EACH ROW
BEGIN 
	DECLARE v_log_id INT;
    DECLARE v_claim_id INT;
	IF NEW.status = 'Approved' THEN 
    
    SELECT log_id
    INTO v_log_id
    FROM claim_processing_log
    WHERE log_id = NEW.log_id
    
    SELECT claim_id
    INTO v_claim_id
    FROM claims
    WHERE claim_id = NEW.claim_id
    
    INSERT INTO claim_processing_log VALUES
    (v_log_id, v_claim_id, 'Payment processed to customer', )