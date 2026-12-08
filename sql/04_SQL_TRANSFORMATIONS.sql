-- Task 4 – SQL Transformations
-- 1. Calculate the total order amount for each customer

SELECT c.customer_id, c.customer_name, c.email, 
	COUNT(o.order_id) AS total_orders,
    IFNULL(SUM(o.total_amount), 0.00) AS total_order_amount
    FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY  c.customer_id, c.customer_name, c.email
ORDER BY total_order_amount DESC, c.customer_id;

-- 2. Categorize customers based on their total purchase amount
-- Assume order value tiers (amount >= 10000 - High Value, amount >= 3000 - Medium Value, amount > 0 - Low Value) Else No Purchases

WITH CustomerTotals AS (
    SELECT c.customer_id, c.customer_name, c.email,
        IFNULL(SUM(o.total_amount), 0.00) AS total_purchase_amount
    FROM Customers c
    LEFT JOIN Orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name, c.email
)
SELECT customer_id, customer_name, email, total_purchase_amount,
    CASE 
        WHEN total_purchase_amount >= 10000 THEN 'High Value'
        WHEN total_purchase_amount >= 5000 THEN 'Medium Value'
        WHEN total_purchase_amount > 0  THEN 'Low Value'
        ELSE 'No Purchases'
    END AS customer_category
FROM CustomerTotals
ORDER BY total_purchase_amount DESC, customer_id;

-- 3. Calculate monthly sales

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS monthly_sales
FROM Orders
WHERE order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- 4. Find the top 5 selling products

WITH ProductSales AS (
    SELECT p.product_id, p.product_name, p.category,
		SUM(oi.quantity) AS total_units_sold,
        SUM(oi.quantity * oi.unit_price) AS total_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(oi.quantity) DESC) AS sales_rank
    FROM Products p
    INNER JOIN Order_Items oi 
        ON p.product_id = oi.product_id
    INNER JOIN Orders o 
        ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY 
        p.product_id, p.product_name, p.category
)
SELECT sales_rank, product_id, product_name, category, total_units_sold, total_revenue
FROM ProductSales
WHERE sales_rank <= 5
ORDER BY sales_rank ASC, total_revenue DESC;

-- 5. Calculate product-wise revenue

SELECT p.product_id, p.product_name,  p.category,
	SUM(oi.quantity) AS total_units_sold,
	SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM Products p
INNER JOIN Order_Items oi 
	ON p.product_id = oi.product_id
INNER JOIN Orders o 
	ON oi.order_id = o.order_id   
    AND o.order_status <> 'Cancelled'
GROUP BY 
	p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC, P.product_id;

-- 6. Identify customers who have never placed an order
SELECT c.customer_id, c.customer_name, c.email, c.city, c.registration_date
FROM Customers c
WHERE NOT EXISTS ( SELECT 1 FROM Orders o WHERE o.customer_id = c.customer_id )
ORDER BY c.customer_id;

-- 7. Find customers who placed more than 3 orders

SELECT c.customer_id, c.customer_name, c.email, c.city,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM Customers c
INNER JOIN Orders o 
    ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id, c.customer_name, c.email, c.city
HAVING COUNT(o.order_id) > 3
ORDER BY total_orders DESC, total_spent DESC;

-- 8. Calculate the average order value

SELECT 
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM Orders
WHERE order_status <> 'Cancelled';