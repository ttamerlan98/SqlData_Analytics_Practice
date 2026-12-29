-- 05-window-functions: rankings_and_trends.sql
-- ROW_NUMBER, RANK, DENSE_RANK, LAG, running totals, top-N per group

-- Q1: Top 2 best-selling menu items inside each branch by net revenue
WITH branch_item_sales AS (
    SELECT
        b.branch_name,
        m.item_name,
        SUM(oi.quantity) AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS revenue_azn
    FROM orders o
    INNER JOIN branches b ON b.branch_id = o.branch_id
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'completed'
    GROUP BY b.branch_name, m.item_name
),
ranked AS (
    SELECT
        branch_name,
        item_name,
        units_sold,
        revenue_azn,
        ROW_NUMBER() OVER (PARTITION BY branch_name ORDER BY revenue_azn DESC, item_name) AS rn
    FROM branch_item_sales
)
SELECT
    branch_name,
    rn AS rank_in_branch,
    item_name,
    units_sold,
    revenue_azn
FROM ranked
WHERE rn <= 2
ORDER BY branch_name, rn;

-- Q2: Compare RANK vs DENSE_RANK on customer completed order counts
WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.full_name,
        COUNT(o.order_id) AS completed_orders
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'completed'
    GROUP BY c.customer_id, c.full_name
)
SELECT
    full_name,
    completed_orders,
    RANK() OVER (ORDER BY completed_orders DESC) AS order_rank,
    DENSE_RANK() OVER (ORDER BY completed_orders DESC) AS order_dense_rank
FROM customer_orders
ORDER BY completed_orders DESC, full_name
LIMIT 12;

-- Q3: Monthly revenue with previous month (LAG) and month-over-month change %
WITH monthly AS (
    SELECT
        SUBSTR(o.order_date, 1, 7) AS order_month,
        COUNT(DISTINCT o.order_id) AS completed_orders,
        ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS revenue_azn
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY SUBSTR(o.order_date, 1, 7)
)
SELECT
    order_month,
    completed_orders,
    revenue_azn,
    LAG(revenue_azn) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue_azn - LAG(revenue_azn) OVER (ORDER BY order_month))
        / NULLIF(LAG(revenue_azn) OVER (ORDER BY order_month), 0),
        1
    ) AS mom_change_pct
FROM monthly
ORDER BY order_month;

-- Q4: Cumulative (running) monthly revenue
WITH monthly AS (
    SELECT
        SUBSTR(o.order_date, 1, 7) AS order_month,
        ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS revenue_azn
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY SUBSTR(o.order_date, 1, 7)
)
SELECT
    order_month,
    revenue_azn,
    ROUND(SUM(revenue_azn) OVER (ORDER BY order_month), 2) AS cumulative_revenue_azn
FROM monthly
ORDER BY order_month;

-- Q5: Days since previous completed order for repeat customers
WITH customer_order_dates AS (
    SELECT
        c.customer_id,
        c.full_name,
        o.order_id,
        o.order_date,
        LAG(o.order_date) OVER (PARTITION BY c.customer_id ORDER BY o.order_date, o.order_id) AS prev_order_date
    FROM orders o
    INNER JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.status = 'completed'
)
SELECT
    customer_id,
    full_name,
    order_date,
    prev_order_date,
    -- SQLite date diff; in PostgreSQL/Oracle use: order_date - prev_order_date
    CAST(JULIANDAY(order_date) - JULIANDAY(prev_order_date) AS INTEGER) AS days_between_orders
FROM customer_order_dates
WHERE prev_order_date IS NOT NULL
ORDER BY days_between_orders
LIMIT 12;
