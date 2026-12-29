-- 06-mini-cases: monthly_sales_report.sql
-- Business case: monthly revenue, margin, branch breakdown, and lost revenue from cancellations/refunds

-- Q1: Monthly KPI summary (completed orders only)
WITH line_metrics AS (
    SELECT
        o.order_id,
        SUBSTR(o.order_date, 1, 7) AS order_month,
        oi.quantity * oi.unit_price_azn AS gross_sales,
        oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0) AS net_sales,
        oi.quantity * m.unit_cost AS cogs
    FROM orders o
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'completed'
)
SELECT
    order_month,
    COUNT(DISTINCT order_id) AS completed_orders,
    ROUND(SUM(gross_sales), 2) AS gross_sales_azn,
    ROUND(SUM(gross_sales - net_sales), 2) AS discount_azn,
    ROUND(SUM(net_sales), 2) AS net_sales_azn,
    ROUND(SUM(net_sales - cogs), 2) AS gross_profit_azn,
    ROUND(100.0 * SUM(net_sales - cogs) / SUM(net_sales), 1) AS gross_margin_pct,
    ROUND(SUM(net_sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value_azn
FROM line_metrics
GROUP BY order_month
ORDER BY order_month;

-- Q2: Lost order value from cancelled and refunded orders
SELECT
    o.status,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)), 2) AS potential_revenue_azn
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('cancelled', 'refunded')
GROUP BY o.status
ORDER BY potential_revenue_azn DESC;

-- Q3: Branch revenue and share of total completed net sales
WITH branch_sales AS (
    SELECT
        b.branch_name,
        COUNT(DISTINCT o.order_id) AS completed_orders,
        SUM(oi.quantity * oi.unit_price_azn * (1 - oi.discount_pct / 100.0)) AS net_sales_azn,
        SUM(oi.quantity * (oi.unit_price_azn * (1 - oi.discount_pct / 100.0) - m.unit_cost)) AS gross_profit_azn
    FROM orders o
    INNER JOIN branches b ON b.branch_id = o.branch_id
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'completed'
    GROUP BY b.branch_id, b.branch_name
),
totals AS (
    SELECT SUM(net_sales_azn) AS total_sales FROM branch_sales
)
SELECT
    bs.branch_name,
    bs.completed_orders,
    ROUND(bs.net_sales_azn, 2) AS net_sales_azn,
    ROUND(100.0 * bs.net_sales_azn / t.total_sales, 1) AS share_pct,
    ROUND(bs.gross_profit_azn, 2) AS gross_profit_azn,
    ROUND(100.0 * bs.gross_profit_azn / bs.net_sales_azn, 1) AS margin_pct
FROM branch_sales bs
CROSS JOIN totals t
ORDER BY bs.net_sales_azn DESC;
