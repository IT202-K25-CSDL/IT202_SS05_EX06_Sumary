CREATE DATABASE IF NOT EXISTS shop_db;
USE shop_db;

DROP TABLE IF EXISTS Orders;

CREATE TABLE Orders (
    order_id     INT            PRIMARY KEY AUTO_INCREMENT,
    user_id      INT,                      
    note         VARCHAR(255),
    total_amount DECIMAL(12,2)  NOT NULL,
    status       VARCHAR(50)    NOT NULL,
    created_at   DATETIME       DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Orders (user_id, note, total_amount, status) VALUES
(1,    'Giao gấp cho khách',     2500000,  'PENDING'),    
(2,    'Đơn bình thường',        4500000,  'PENDING'),    
(NULL, 'Đơn hệ thống tự sinh',  3200000,  'PENDING'),   
(3,    'Giao gấp',               5000000,  'PENDING'),    
(4,    'Bình thường',            1500000,  'PENDING'),   
(5,    'Khách VIP',              10000000, 'PENDING'),   
(6,    'Gấp đơn này',            3000000,  'CANCELLED'),  
(NULL, NULL,                     4200000,  'PENDING'),   
(7,    'Không có gì đặc biệt',   2800000,  'PENDING'),    
(8,    'Gấp lắm rồi',            4800000,  'COMPLETED'), 
(NULL, 'Auto order',             2100000,  'PENDING'),   
(9,    'note có chữ gấp đây',    3700000,  'PENDING'),   
(10,   'Đơn thường',             4100000,  'CANCELLED'), 
(NULL, 'System gen',             4600000,  'PENDING'),   
(11,   'Gấp gấp gấp!',          2200000,  'PENDING');  


-- SQL ưu tiên AND trước OR
-- Đơn có user_id IS NULL sẽ lọt qua dù bị CANCELLED hoặc ngoài range 2-5 triệu.
-- GIẢI PHÁP: Dùng ngoặc () để khóa chặt nhóm điều kiện OR:
--  AND (note LIKE '%gấp%' OR user_id IS NULL)


SELECT
    order_id,
    user_id,
    note,
    total_amount,
    status,
    CASE
        WHEN total_amount > 4000000 THEN 'Nguy hiểm'
        ELSE 'Bình thường'
    END AS Alert_Level,
    created_at

FROM Orders

WHERE
    -- YC1: Chỉ lấy đơn có total_amount trong khoảng 2tr–5tr
    total_amount BETWEEN 2000000 AND 5000000

    -- YC2: Loại bỏ đơn bị huỷ
    AND status != 'CANCELLED'

    -- YC3: Bộ lọc kép – PHẢI có ngoặc để tránh bẫy OR
    AND (
        note LIKE '%gấp%'   -- note chứa từ "gấp"
        OR user_id IS NULL  -- hoặc là đơn ảo do hệ thống tự sinh
    )

-- YC5: Sắp xếp đơn đắt nhất lên đầu
ORDER BY total_amount DESC

-- YC5: Phân trang Trang 3, mỗi trang 20 dòng

LIMIT 20 OFFSET 40;


-- Chạy không OFFSET để xem toàn bộ đơn hợp lệ với dữ liệu mẫu nhỏ
SELECT
    order_id,
    user_id,
    note,
    total_amount,
    status,
    CASE
        WHEN total_amount > 4000000 THEN 'Nguy hiểm'
        ELSE 'Bình thường'
    END AS Alert_Level
FROM Orders
WHERE
    total_amount BETWEEN 2000000 AND 5000000
    AND status != 'CANCELLED'
    AND (note LIKE '%gấp%' OR user_id IS NULL)
ORDER BY total_amount DESC;


-- Query SAI: thiếu ngoặc thi đơn CANCELLED có user_id NULL vẫn lọt qua
SELECT order_id, status, user_id, total_amount, note, 'SAI' AS version
FROM Orders
WHERE total_amount BETWEEN 2000000 AND 5000000
  AND status != 'CANCELLED'
  AND note LIKE '%gấp%'
   OR user_id IS NULL;  -- OR không có ngoặc thi phá vỡ toàn bộ điều kiện trên

-- Query ĐÚNG: có ngoặc thi giữ nguyên YC1 và YC2
SELECT order_id, status, user_id, total_amount, note, 'ĐÚNG' AS version
FROM Orders
WHERE total_amount BETWEEN 2000000 AND 5000000
  AND status != 'CANCELLED'
  AND (note LIKE '%gấp%' OR user_id IS NULL);