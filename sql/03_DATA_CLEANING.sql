-- Task 3 – Data Cleaning & Validation

-- 1. Identify duplicate customer email addresses

SELECT email, COUNT(*) AS duplicate_count
FROM customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- 2. Identify orders without valid customer records
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 3. Find orders with missing payment details
    
SELECT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount,
		p.payment_id, p.payment_date, p.payment_mode, p.payment_status
FROM Orders o
LEFT JOIN Payments p 
    ON o.order_id = p.order_id
WHERE p.payment_id IS NULL
   OR p.payment_date IS NULL
ORDER BY o.order_id;

   -- 4. Identify products with negative stock quantities
SELECT product_id, product_name, category, price, stock_quantity
FROM Products
WHERE stock_quantity < 0
ORDER BY stock_quantity ASC;

-- 5. Find orders with incorrect total amounts

SELECT o.order_id, o.customer_id, o.order_date,
    o.total_amount AS recorded_total,
    IFNULL(SUM(oi.quantity * oi.unit_price), 0) AS calculated_total,
    o.total_amount - IFNULL(SUM(oi.quantity * oi.unit_price), 0) AS difference
    FROM Orders o
LEFT JOIN Order_Items oi 
    ON o.order_id = oi.order_id
GROUP BY o.order_id, o.customer_id, o.order_date, o.total_amount
HAVING o.total_amount <> IFNULL(SUM(oi.quantity * oi.unit_price), 0)
ORDER BY o.order_id;

-- 6. Identify customers with missing email addresses

SELECT customer_id, customer_name, email, city, registration_date
FROM Customers
WHERE email IS NULL    
ORDER BY customer_id;