-- 01-basics: filtering_and_sorting.sql
-- SELECT, WHERE, IN, BETWEEN, LIKE, IS NULL, DISTINCT, ORDER BY, LIMIT

-- Q1: Active menu items ordered by gross margin (AZN) descending
SELECT
    item_id,
    item_name,
    category,
    unit_cost,
    unit_price,
    ROUND(unit_price - unit_cost, 2) AS gross_margin_azn
FROM menu_items
WHERE is_active = 1
ORDER BY gross_margin_azn DESC;

-- Q2: Distinct categories available in the menu
SELECT DISTINCT category
FROM menu_items
ORDER BY category;

-- Q3: Customers registered without a recorded district (data quality check)
SELECT
    customer_id,
    full_name,
    signup_date,
    loyalty_tier
FROM customers
WHERE district IS NULL
ORDER BY signup_date;

-- Q4: Silver and Gold customers living in Nasimi or Sabail
SELECT
    customer_id,
    full_name,
    district,
    loyalty_tier
FROM customers
WHERE loyalty_tier IN ('silver', 'gold')
  AND district IN ('Nasimi', 'Sabail')
ORDER BY loyalty_tier DESC, full_name;

-- Q5: Morning completed orders between 08:00 and 11:00 in December 2026
SELECT
    order_id,
    branch_id,
    order_date,
    order_hour,
    payment_method
FROM orders
WHERE status = 'completed'
  AND order_hour BETWEEN 8 AND 11
  AND order_date BETWEEN '2026-12-01' AND '2026-12-31'
ORDER BY order_date, order_hour
LIMIT 15;

-- Q6: Coffee or Latte-named items using LIKE
SELECT
    item_name,
    category,
    unit_price
FROM menu_items
WHERE item_name LIKE '%Latte%'
   OR item_name LIKE '%Croissant%'
ORDER BY unit_price DESC;

-- Q7: Cancelled or refunded orders for follow-up review
SELECT
    order_id,
    branch_id,
    customer_id,
    order_date,
    status
FROM orders
WHERE status <> 'completed'
ORDER BY order_date DESC;
