-- 04-ctes-and-subqueries: ctes_and_subqueries.sql
-- WITH CTEs, scalar subqueries, IN subqueries, share of total

-- Q1: Orders whose net total is above the overall average completed order value
WITH order_totals AS (
    SELECT
        o.order_id,
        o.branch_id,
        o.order_date,
        ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS order_total_azn
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.order_id, o.branch_id, o.order_date
)
SELECT
    order_id,
    branch_id,
    order_date,
    order_total_azn,
    ROUND((SELECT AVG(order_total_azn) FROM order_totals), 2) AS avg_order_azn
FROM order_totals
WHERE order_total_azn > (SELECT AVG(order_total_azn) FROM order_totals)
ORDER BY order_total_azn DESC
LIMIT 12;

-- Q2: Category revenue share of total completed revenue
WITH category_sales AS (
    SELECT
        m.category,
        SUM(oi.quantity) AS units_sold,
        SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)) AS revenue_azn
    FROM order_items oi
    INNER JOIN orders o ON o.order_id = oi.order_id
    INNER JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'completed'
    GROUP BY m.category
),
grand_total AS (
    SELECT SUM(revenue_azn) AS total_revenue FROM category_sales
)
SELECT
    cs.category,
    cs.units_sold,
    ROUND(cs.revenue_azn, 2) AS revenue_azn,
    ROUND(100.0 * cs.revenue_azn / gt.total_revenue, 1) AS revenue_share_pct
FROM category_sales cs
CROSS JOIN grand_total gt
ORDER BY cs.revenue_azn DESC;

-- Q3: Customers who bought at least one Pastry item (IN subquery)
SELECT
    customer_id,
    full_name,
    loyalty_tier
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT o.customer_id
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'completed'
      AND o.customer_id IS NOT NULL
      AND m.category = 'Pastry'
)
ORDER BY full_name;

-- Q4: Branch performance relative to seats (revenue per seat)
WITH branch_revenue AS (
    SELECT
        o.branch_id,
        COUNT(DISTINCT o.order_id) AS completed_orders,
        SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)) AS revenue_azn
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.branch_id
)
SELECT
    b.branch_name,
    b.seats,
    br.completed_orders,
    ROUND(br.revenue_azn, 2) AS revenue_azn,
    ROUND(br.revenue_azn / b.seats, 2) AS revenue_per_seat_azn
FROM branches b
INNER JOIN branch_revenue br ON br.branch_id = b.branch_id
ORDER BY revenue_per_seat_azn DESC;
