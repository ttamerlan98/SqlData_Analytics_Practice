-- 06-mini-cases: customer_retention.sql
-- Business case: repeat vs one-time buyers, loyalty tier spend, and walk-in share

-- Q1: Customer order-frequency segments (including registered users with 0 orders)
WITH customer_counts AS (
    SELECT
        c.customer_id,
        COUNT(DISTINCT CASE WHEN o.status = 'completed' THEN o.order_id END) AS order_count,
        COALESCE(
            SUM(CASE WHEN o.status = 'completed'
                     THEN oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)
                     ELSE 0 END),
            0
        ) AS total_spent_azn
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    LEFT JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY c.customer_id
)
SELECT
    CASE
        WHEN order_count = 0 THEN '0 orders (inactive)'
        WHEN order_count = 1 THEN '1 order (one-time)'
        WHEN order_count <= 3 THEN '2-3 orders (repeat)'
        ELSE '4+ orders (regular)'
    END AS segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_spent_azn), 2) AS segment_revenue_azn,
    ROUND(AVG(total_spent_azn), 2) AS avg_spend_per_customer_azn
FROM customer_counts
GROUP BY
    CASE
        WHEN order_count = 0 THEN '0 orders (inactive)'
        WHEN order_count = 1 THEN '1 order (one-time)'
        WHEN order_count <= 3 THEN '2-3 orders (repeat)'
        ELSE '4+ orders (regular)'
    END
ORDER BY segment;

-- Q2: Revenue comparison by loyalty tier (including walk-in guests)
SELECT
    COALESCE(c.loyalty_tier, 'walk-in') AS loyalty_tier,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS net_sales_azn,
    ROUND(
        SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0))
        / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value_azn
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'completed'
GROUP BY COALESCE(c.loyalty_tier, 'walk-in')
ORDER BY net_sales_azn DESC;

-- Q3: Average days between first and second completed order (repeat buyers)
WITH numbered_orders AS (
    SELECT
        o.customer_id,
        o.order_date,
        ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date, o.order_id) AS order_num
    FROM orders o
    WHERE o.status = 'completed'
      AND o.customer_id IS NOT NULL
),
first_two AS (
    SELECT
        customer_id,
        MAX(CASE WHEN order_num = 1 THEN order_date END) AS first_order_date,
        MAX(CASE WHEN order_num = 2 THEN order_date END) AS second_order_date
    FROM numbered_orders
    WHERE order_num <= 2
    GROUP BY customer_id
    HAVING COUNT(*) = 2
)
SELECT
    COUNT(*) AS repeat_customers,
    -- SQLite date diff; in PostgreSQL/Oracle use: second_order_date - first_order_date
    ROUND(AVG(JULIANDAY(second_order_date) - JULIANDAY(first_order_date)), 1) AS avg_days_to_second_order,
    MIN(CAST(JULIANDAY(second_order_date) - JULIANDAY(first_order_date) AS INTEGER)) AS min_days,
    MAX(CAST(JULIANDAY(second_order_date) - JULIANDAY(first_order_date) AS INTEGER)) AS max_days
FROM first_two;
