-- 03-joins: multi_table_joins.sql
-- INNER JOIN, LEFT JOIN, anti-join (IS NULL), self-join

-- Q1: Completed net revenue and gross profit by branch
SELECT
    b.branch_name,
    b.district,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue_azn,
    ROUND(SUM(oi.quantity * (oi.unit_price_azn * (1 - oi.discount_pct / 100.0) - m.unit_cost)), 2) AS gross_profit_azn
FROM branches b
INNER JOIN orders o ON o.branch_id = b.branch_id
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN menu_items m ON m.item_id = oi.item_id
WHERE o.status = 'completed'
GROUP BY b.branch_id, b.branch_name, b.district
ORDER BY net_revenue_azn DESC;

-- Q2: Top 8 menu items by completed revenue
SELECT
    m.item_name,
    m.category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue_azn
FROM order_items oi
INNER JOIN orders o ON o.order_id = oi.order_id
INNER JOIN menu_items m ON m.item_id = oi.item_id
WHERE o.status = 'completed'
GROUP BY m.item_id, m.item_name, m.category
ORDER BY net_revenue_azn DESC
LIMIT 8;

-- Q3: Customers with zero orders (LEFT JOIN + IS NULL anti-join)
SELECT
    c.customer_id,
    c.full_name,
    COALESCE(c.district, 'Unknown') AS district,
    c.signup_date,
    c.loyalty_tier
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.signup_date;

-- Q4: Spend per customer including registered users with no completed orders
SELECT
    c.customer_id,
    c.full_name,
    c.loyalty_tier,
    COUNT(DISTINCT CASE WHEN o.status = 'completed' THEN o.order_id END) AS completed_orders,
    ROUND(
        COALESCE(
            SUM(CASE WHEN o.status = 'completed'
                     THEN oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)
                     ELSE 0 END),
            0
        ),
        2
    ) AS total_spent_azn
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name, c.loyalty_tier
ORDER BY total_spent_azn DESC
LIMIT 12;

-- Q5: Self-join showing customer referral pairs
SELECT
    c.customer_id,
    c.full_name AS referred_customer,
    r.customer_id AS referrer_id,
    r.full_name AS referred_by_name,
    c.signup_date
FROM customers c
INNER JOIN customers r ON r.customer_id = c.referred_by
ORDER BY c.signup_date;

-- Q6: Orders joined with branch and customer (keeping walk-in orders)
SELECT
    o.order_id,
    o.order_date,
    b.branch_name,
    COALESCE(c.full_name, 'Walk-in Guest') AS customer_name,
    o.status
FROM orders o
INNER JOIN branches b ON b.branch_id = o.branch_id
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_date >= '2026-12-20'
ORDER BY o.order_date DESC, o.order_id DESC;
