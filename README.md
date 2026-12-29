# SQL Data Analytics Practice

Structured SQL practice repository built while studying Data Analytics. Queries follow a standard course progression from basic filtering through CTEs, window functions, and two small analytical cases on a relational café chain dataset.

All `.sql` files use ANSI/PostgreSQL-style syntax and are verified locally against SQLite via Python's built-in `sqlite3` module. Notes on Oracle SQL equivalents are included below where syntax differs.

## Topics Covered

- [x] `01-basics`: `SELECT`, `WHERE`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`, `DISTINCT`, `ORDER BY`, `LIMIT`
- [x] `02-aggregations`: `COUNT`, `SUM`, `AVG`, `MIN`/`MAX`, `GROUP BY`, `HAVING`, `CASE WHEN`, `COALESCE`
- [x] `03-joins`: `INNER JOIN`, `LEFT JOIN`, anti-join (`IS NULL`), self-join
- [x] `04-ctes-and-subqueries`: `WITH` CTEs, scalar and `IN` subqueries, revenue share
- [x] `05-window-functions`: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, running totals, top-N per group
- [x] `06-mini-cases`: monthly sales report and repeat-customer retention breakdown

## Dataset

A small fictional Baku café chain schema (`schema/schema.sql`) with 5 related tables stored as CSVs under `schema/data/`:

| Table | Rows | Description |
| --- | --- | --- |
| `branches` | 4 | Café locations and opening dates |
| `menu_items` | 16 | Products, categories, unit cost, and menu price (AZN) |
| `customers` | 35 | Registered customers, districts, signup dates, loyalty tiers |
| `orders` | 140 | Orders from Sep to Dec 2026 (completed, cancelled, refunded) |
| `order_items` | 286 | Order line items with quantity, unit price, and discount % |

The data is sample data created purely for SQL practice. It intentionally includes a few `NULL` customer districts, customers with zero orders, cancelled/refunded orders, and varied order timing so joins, `COALESCE`, and filters behave like real tables.

## Structure

```text
sql-data-analytics-practice/
├── schema/
│   ├── schema.sql
│   └── data/
│       ├── branches.csv
│       ├── menu_items.csv
│       ├── customers.csv
│       ├── orders.csv
│       └── order_items.csv
├── 01-basics/
│   └── filtering_and_sorting.sql
├── 02-aggregations/
│   └── group_by_and_having.sql
├── 03-joins/
│   └── multi_table_joins.sql
├── 04-ctes-and-subqueries/
│   └── ctes_and_subqueries.sql
├── 05-window-functions/
│   └── rankings_and_trends.sql
├── 06-mini-cases/
│   ├── monthly_sales_report.sql
│   ├── customer_retention.sql
│   └── README.md
├── scripts/
│   └── run_all.py
├── .gitignore
└── README.md
```

## Running Locally

No external packages are required — only Python 3 (built-in `sqlite3` and `csv` modules):

```bash
python scripts/run_all.py
```

This builds an in-memory SQLite database from `schema/schema.sql` and `schema/data/*.csv` and runs every `.sql` file in the repository, printing query counts and sample outputs. Pass `--dump 06-mini-cases/monthly_sales_report.sql` to print full tables for a specific file.

## Oracle SQL Equivalents

| PostgreSQL / SQLite used here | Oracle SQL |
| --- | --- |
| `LIMIT 10` | `FETCH FIRST 10 ROWS ONLY` |
| `SUBSTR(order_date, 1, 7)` | `TO_CHAR(order_date, 'YYYY-MM')` |
| `COALESCE(district, 'Unknown')` | `NVL(district, 'Unknown')` (or `COALESCE`) |
| `ROUND(x, 2)` with `CAST(... AS REAL)` | `ROUND(x, 2)` |

---

## Azərbaycanca qısa xülasə

Bu repozitoriya Data Analitika üzrə SQL dərslərinin ardıcıllığına uyğun hazırlanmış praktika sorğuları və iki kiçik analitik keysdən ibarətdir. Sorğular əsas filtrləmədən başlayaraq qruplaşdırma, `JOIN`, CTE/subquery və window funksiyalarına qədər bütün əsas mövzuları əhatə edir.

Nümunə kimi 5 əlaqəli cədvəldən ibarət şərti Bakı kafe şəbəkəsi bazası (`branches`, `menu_items`, `customers`, `orders`, `order_items`) istifadə olunub. Cədvəllərdə qəsdən boş sahələr, sifarişi olmayan müştərilər və ləğv/geri qaytarılmış sifarişlər saxlanılıb ki, `LEFT JOIN`, `COALESCE` və status filtrləri real ssenaridə işləsin.

Bütün sorğular Python-un daxili `sqlite3` modulu ilə lokal olaraq işlədilib və yoxlanılıb:

```bash
python scripts/run_all.py
```
