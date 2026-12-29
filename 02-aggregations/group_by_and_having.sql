-- 02-aggregations: group_by_and_having.sql
-- COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING, CASE WHEN, COALESCE

-- Q1: Overall order count and breakdown by status
SELECT
    status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS share_pct
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- Q2: Average unit price and margin per menu category (only active items)
SELECT
    category,
    COUNT(*) AS item_count,
    ROUND(AVG(unit_price), 2) AS avg_price_azn,
    ROUND(MIN(unit_price), 2) AS min_price_azn,
    ROUND(MAX(unit_price), 2) AS max_price_azn,
    ROUND(AVG(unit_price - unit_cost), 2) AS avg_margin_azn
FROM menu_items
WHERE is_active = 1
GROUP BY category
ORDER BY avg_margin_azn DESC;

-- Q3: Customer count by district, labeling NULLs explicitly with COALESCE
SELECT
    COALESCE(district, 'Unknown') AS district_clean,
    COUNT(*) AS customer_count
FROM customers
GROUP BY COALESCE(district, 'Unknown')
ORDER BY customer_count DESC, district_clean;

-- Q4: Completed order volume by daypart using CASE WHEN
SELECT
    CASE
        WHEN order_hour < 12 THEN 'Morning (08-11)'
        WHEN order_hour < 17 THEN 'Afternoon (12-16)'
        ELSE 'Evening (17-20)'
    END AS daypart,
    COUNT(*) AS completed_orders,
    SUM(CASE WHEN payment_method = 'card' THEN 1 ELSE 0 END) AS card_orders,
    SUM(CASE WHEN payment_method = 'cash' THEN 1 ELSE 0 END) AS cash_orders
FROM orders
WHERE status = 'completed'
GROUP BY
    CASE
        WHEN order_hour < 12 THEN 'Morning (08-11)'
        WHEN order_hour < 17 THEN 'Afternoon (12-16)'
        ELSE 'Evening (17-20)'
    END
ORDER BY completed_orders DESC;

-- Q5: Branches with at least 25 completed orders
SELECT
    branch_id,
    COUNT(*) AS completed_orders,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS walk_in_orders
FROM orders
WHERE status = 'completed'
GROUP BY branch_id
HAVING COUNT(*) >= 25
ORDER BY completed_orders DESC;

-- Q6: Discount impact summary across order line items
SELECT
    CASE
        WHEN discount_pct = 0 THEN 'No discount'
        WHEN discount_pct <= 5 THEN 'Low (1-5%)'
        ELSE 'Standard (10%+)'
    END AS discount_band,
    COUNT(*) AS line_count,
    SUM(quantity) AS total_units,
    ROUND(SUM(quantity * unit_price_azn * (1 - discount_pct / 100.0)), 2) AS net_sales_azn
FROM order_items
GROUP BY
    CASE
        WHEN discount_pct = 0 THEN 'No discount'
        WHEN discount_pct <= 5 THEN 'Low (1-5%)'
        ELSE 'Standard (10%+)'
    END
ORDER BY net_sales_azn DESC;
