# sql-data-analytics-practice

SQL practice files covering filtering, aggregations, joins, CTEs/subqueries, window functions, and two mini-cases (`06-mini-cases/`). They run against a small fake Baku café dataset in `schema/` (`branches` 4, `menu_items` 16, `customers` 35, `orders` 140 from Sep-Dec 2026, `order_items` 286). I left some `NULL` districts, customers with zero orders, and cancelled/refunded orders in there on purpose so `LEFT JOIN` and `COALESCE` actually have something to catch.

Run everything with Python 3 (stdlib `sqlite3` only, no extra packages):

```bash
python scripts/run_all.py
```

Add `--dump 06-mini-cases/monthly_sales_report.sql` if you want to print full result tables for a single file.

Quick Oracle equivalents for the SQLite syntax used here:
- `LIMIT 10` -> `FETCH FIRST 10 ROWS ONLY`
- `SUBSTR(order_date, 1, 7)` -> `TO_CHAR(order_date, 'YYYY-MM')`
- `COALESCE(district, 'Unknown')` -> `NVL(district, 'Unknown')` (or `COALESCE`)
- `ROUND(x, 2)` with `CAST(... AS REAL)` -> `ROUND(x, 2)`
