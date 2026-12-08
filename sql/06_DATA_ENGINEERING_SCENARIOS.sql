-- Task 6 – Data Engineering Scenarios
-- 1. A customer places an order but payment fails. Identify such orders
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount,
    p.payment_id, p.payment_mode, p.payment_status, p.payment_date
FROM Orders o
INNER JOIN Payments p 
	ON o.order_id = p.order_id
WHERE p.payment_status = 'Failed';

-- 2. An order is cancelled after payment. Identify refund-related records
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount,
    p.payment_id, p.payment_mode, p.payment_status, p.payment_date
FROM Orders o
INNER JOIN Payments p ON o.order_id = p.order_id
WHERE o.order_status = 'Cancelled'
  AND p.payment_status IN ('Success','Refunded');

-- 3. Product stock becomes negative. Find and correct the issue
SELECT product_id, product_name, category, price, stock_quantity
FROM Products
WHERE stock_quantity < 0;

-- Update the stock_quantity = 0  if it is negative
UPDATE Products SET stock_quantity = 0
WHERE  stock_quantity < 0;

-- 4. An order total does not match the order items. Identify mismatches
SELECT o.order_id, o.customer_id, o.order_date, o.order_status,
	o.total_amount AS order_total_entered,
    IFNULL(SUM(oi.quantity * oi.unit_price),0.00) AS actual_order_total,
    o.total_amount - IFNULL(SUM(oi.quantity * oi.unit_price),0.00) as difference
FROM Orders o
LEFT JOIN Order_Items oi 
ON o.order_id = oi.order_id
GROUP BY
	o.order_id,	o.customer_id, o.order_date, o.order_status, o.total_amount
HAVING o.total_amount <> IFNULL(SUM(oi.quantity * oi.unit_price),0.00);

-- 5. A customer email is duplicated. Identify duplicate records
WITH Count_Duplicate AS(
SELECT customer_id, customer_name, email, city, registration_date,
    COUNT(*) OVER (PARTITION BY email) AS email_count
    FROM Customers
    WHERE email IS NOT NULL
) 
SELECT 
    customer_id, customer_name, email, city, registration_date
FROM Count_Duplicate
WHERE email_count > 1
ORDER BY email, customer_id;

-- 6. A delivery is pending for more than 5 days. Identify delayed deliveries

SELECT d.delivery_id, d.order_id,
    o.customer_id, o.order_date,
    d.delivery_date, d.delivery_status,
    DATEDIFF(CURDATE(),o.order_date) AS days_pending
FROM Delivery d
INNER JOIN Orders o ON d.order_id = o.order_id
WHERE d.delivery_status NOT IN( 'Delivered','Cancelled')
		AND DATEDIFF(CURDATE(),o.order_date) > 5
ORDER BY days_pending DESC;

-- 7. Find orders that exist without corresponding order items
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount 
FROM Orders o
WHERE NOT EXISTS(
	SELECT 1 FROM Order_Items oi WHERE o.order_id = oi.order_id
)
ORDER BY o.order_id;

-- Using Join
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount
FROM Orders o
LEFT JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
ORDER BY o.order_id;

-- 8. Identify incomplete transactions and maintain data consistency

-- To avoid negative values in stock_quantity in future data entries, add a CHECK constraint
ALTER TABLE Products ADD CONSTRAINT chk_stock_quantity CHECK (stock_quantity >= 0);

-- To avoid duplicate entries in email for customer, add a UNIQE constraint
ALTER TABLE Customers ADD CONSTRAINT uq_customers_email UNIQUE (email);

-- Identifying Data Mismatch/Missing
CREATE OR REPLACE VIEW view_data_issues AS
SELECT o.order_id AS order_id, 'Missing Customer details' AS issue
FROM Orders o LEFT JOIN Customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT o.order_id AS order_id, 'Missing payment record' AS issue
FROM Orders o LEFT JOIN Payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL AND o.order_status <> 'Cancelled'
UNION ALL
SELECT o.order_id AS order_id, 'Failed Payments'AS issue
FROM Orders o INNER JOIN Payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'Failed'
UNION ALL
SELECT o.order_id AS order_id , 'Cancelled but payment not refunded' AS issue
FROM Orders o JOIN Payments p ON p.order_id = o.order_id
WHERE o.order_status = 'Cancelled' AND p.payment_status = 'Success'
UNION ALL
SELECT o.order_id AS order_id, 'No order items'AS issue
FROM Orders o LEFT JOIN Order_Items oi ON oi.order_id = o.order_id
WHERE oi.item_id IS NULL
UNION ALL
SELECT o.order_id AS order_id, 'No delivery record'AS issue
FROM Orders o LEFT JOIN Delivery d ON d.order_id = o.order_id
WHERE d.delivery_id IS NULL;

SELECT * FROM view_data_issues ORDER BY order_id, issue;
