-- Task 5 – Advanced SQL

-- 1. Use CTE to calculate customer purchase summaries
WITH CustomerOrderSummary AS (
    SELECT c.customer_id, c.customer_name, c.email, c.city, 
		COUNT(o.order_id) AS total_orders,
        IFNULL(SUM(o.total_amount), 0) AS total_spent,
        IFNULL(ROUND(AVG(o.total_amount), 2), 0) AS avg_order_value,
        IFNULL(MAX(o.order_date),'NA') AS last_order_date
    FROM Customers c
    LEFT JOIN Orders o ON c.customer_id = o.customer_id AND o.order_status <> 'Cancelled'
    GROUP BY c.customer_id, c.customer_name, c.email, c.city
)
SELECT 
    customer_id, customer_name, email, city,
    total_orders, total_spent, avg_order_value, last_order_date
FROM CustomerOrderSummary
ORDER BY total_spent DESC, customer_id;

-- 2. Use Recursive CTE to generate date sequences

WITH RECURSIVE calendar AS (
    SELECT DATE('2026-10-01') AS calendar_date
    UNION ALL
    SELECT DATE_ADD(calendar_date, INTERVAL 1 DAY) FROM calendar 
    WHERE calendar_date <'2026-11-30'
)
SELECT c.calendar_date AS sales_date, COUNT(o.order_id) AS orders, IFNULL(SUM(o.total_amount),0) AS sales
FROM calendar c
LEFT JOIN Orders o ON DATE(o.order_date) = c.calendar_date AND o.order_status <> 'Cancelled'
GROUP BY c.calendar_date ORDER BY c.calendar_date;

-- Use a range comparison for dates , to enable index usage
WITH RECURSIVE calendar AS (
    SELECT DATE('2026-10-01') AS calendar_date
    UNION ALL
    SELECT DATE_ADD(calendar_date, INTERVAL 1 DAY)
    FROM calendar
    WHERE calendar_date < '2026-11-30'
)
SELECT c.calendar_date AS sales_date,
       COUNT(o.order_id)  AS orders,
       IFNULL(SUM(o.total_amount), 0) AS sales
FROM calendar c
LEFT JOIN Orders o
       ON (o.order_date >= c.calendar_date AND o.order_date <  c.calendar_date + INTERVAL 1 DAY)
      AND o.order_status <> 'Cancelled'
GROUP BY c.calendar_date
ORDER BY c.calendar_date;

-- 3. Use Window Functions to rank products based on revenue.
WITH valid_sales AS (
    SELECT oi.product_id, oi.quantity, oi.unit_price
    FROM Order_Items oi
    INNER JOIN Orders o ON oi.order_id = o.order_id 
       AND o.order_status <> 'Cancelled'
)
SELECT p.product_id, p.product_name, p.category,
    IFNULL(SUM(v.quantity),0) AS total_units_sold,
    IFNULL(SUM(v.quantity * v.unit_price),0) AS total_revenue,
    DENSE_RANK() OVER (ORDER BY SUM(v.quantity * v.unit_price) DESC) AS revenue_rank
FROM Products p
LEFT JOIN valid_sales v ON p.product_id = v.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC, p.product_id;

-- 4. Use CASE WHEN to categorize orders
-- Assume order value tiers (amount >= 10000 - High Value, amount >= 3000 - Medium Value, amount > 0 - Low Value) Else Zero / Invalid Amount
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount,
    CASE 
        WHEN o.total_amount >= 10000 THEN 'High Value'
        WHEN o.total_amount >= 3000 THEN 'Medium Value'
        WHEN o.total_amount > 0 THEN 'Low Value'
        ELSE 'Zero / Invalid Amount'
    END AS order_value_category,
    CASE 
        WHEN o.order_status = 'Delivered' THEN 'Completed'
        WHEN o.order_status IN ('Shipped', 'Pending') THEN 'In Progress'
        WHEN o.order_status = 'Cancelled' THEN 'Cancelled'
        ELSE 'Other'
    END AS order_fulfillment
FROM Orders o
ORDER BY o.total_amount DESC, o.order_id;

-- 5. Use Stored Procedures to insert and update orders
DELIMITER //
CREATE PROCEDURE sp_insert_order( IN  p_customer_id  INT, IN  p_order_date DATE,
								IN  p_order_status VARCHAR(30), IN p_total_amount  DECIMAL(10, 2))
BEGIN
	INSERT INTO Orders (customer_id, order_date, order_status, total_amount)
		VALUES (p_customer_id, p_order_date, p_order_status, p_total_amount); 
END //
CALL sp_insert_order(7, '2026-12-01 10:30:00', 'Pending', 1499.00);
CALL sp_insert_order(8, '2026-12-03 15:45:00', 'Pending', 2799.00);

SELECT * FROM Orders WHERE customer_id=7 OR customer_id=8 ;

DELIMITER //
CREATE PROCEDURE sp_update_order( IN  p_order_id INT, IN  p_order_status VARCHAR(30))
BEGIN
	UPDATE Orders SET order_status = p_order_status WHERE order_id = p_order_id;
END //

CALL sp_update_order(106,'Delivered');

-- 6. Create Triggers to maintain product stock after an order
DELIMITER //
CREATE TRIGGER trg_after_insert_order_items AFTER INSERT ON Order_Items FOR EACH ROW
BEGIN
	DECLARE v_old_stock INT;

    SELECT stock_quantity INTO v_old_stock
    FROM Products WHERE product_id = NEW.product_id;
    
	UPDATE Products SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
    
	INSERT INTO products_audit(product_id,stock_quantity,new_stock_quantity,action_type,action_date)
    VALUES(NEW.product_id, v_old_stock, v_old_stock - NEW.quantity,'ORDER_PLACED',NOW());

END //

-- create table products_audit
CREATE TABLE products_audit(audit_id INT PRIMARY KEY AUTO_INCREMENT,
						product_id INT,
						stock_quantity INT,
                        new_stock_quantity INT,
						action_type varchar(100), 
                        action_date Datetime);
DESCRIBE products_audit;

INSERT INTO Order_Items(order_id,product_id, quantity, unit_price) VALUES (103,17,2,1599.00);
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
VALUES (106, 9, 3, 1499.00);

SELECT * FROM products_audit;


-- 7. Use Transactions to manage order and payment operations

-- stock_quantity = 120 -  
SELECT stock_quantity FROM Products WHERE product_id = 3;       

START TRANSACTION;

INSERT INTO Orders (customer_id, order_date, order_status, total_amount)
VALUES (8, NOW(), 'Pending', 2998.00);

INSERT INTO Order_Items (order_id, product_id, quantity, unit_price)
VALUES (108, 3, 2, 1499.00);

SELECT * FROM Orders WHERE order_id=108;
SELECT * FROM Order_Items WHERE order_id=108;
-- The record for order_id=108  is present in both Orders and Order_Items table

-- payment gateway reports a failure
ROLLBACK;

SELECT * FROM Orders WHERE order_id = 108;                     -- no rows
SELECT stock_quantity FROM Products WHERE product_id = 3;       -- stock_quantity is same as before

-- 8. Use Indexes to improve query performance
CREATE INDEX idx_orders_order_date ON Orders (order_date);
CREATE INDEX idx_orders_status_date ON Orders (order_status, order_date);
CREATE INDEX idx_customers_email ON Customers (email);
CREATE INDEX idx_payments_status ON Payments (payment_status);
CREATE INDEX idx_delivery_status_date ON Delivery (delivery_status, delivery_date);

-- 9. Use EXPLAIN to analyze query execution plans

-- indexes used - idx_orders_order_date
EXPLAIN 
SELECT order_id, total_amount
FROM Orders
WHERE order_date >= '2026-06-01' AND order_date < '2026-07-01';

-- Task - Calculate monthly sales
-- indexes used - idx_orders_status_date,idx_orders_order_date
EXPLAIN
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS monthly_sales
FROM Orders
WHERE order_status != 'Cancelled'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- Task - Calculate the average order value 
-- indexes used - idx_orders_status_date,idx_orders_order_date
EXPLAIN
SELECT 
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM Orders
WHERE order_status != 'Cancelled';

-- Task-  Identify duplicate customer email addresses
-- indexes used -- idx_customers_email
EXPLAIN
SELECT email, COUNT(*) AS duplicate_count
FROM customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- indexes used -- idx_delivery_status_date
-- A delivery is pending for more than 5 days. Identify delayed deliveries.
EXPLAIN
SELECT d.delivery_id, d.order_id,
    o.customer_id, o.order_date,
    d.delivery_date, d.delivery_status,
    DATEDIFF(CURDATE(),o.order_date) AS days_pending
FROM Delivery d
INNER JOIN Orders o ON d.order_id = o.order_id
WHERE d.delivery_status NOT IN( 'Delivered','Cancelled')
		AND  DATEDIFF(CURDATE(),o.order_date) > 5
ORDER BY days_pending DESC;

EXPLAIN
SELECT d.delivery_id, d.order_id,
    o.customer_id, o.order_date,
    d.delivery_date, d.delivery_status,
    DATEDIFF(CURDATE(),o.order_date) AS days_pending
FROM Delivery d
INNER JOIN Orders o ON d.order_id = o.order_id
WHERE d.delivery_status NOT IN( 'Delivered','Cancelled')
		AND  o.order_date < CURDATE() - INTERVAL 5 DAY
ORDER BY days_pending DESC;

