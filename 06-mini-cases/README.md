# Mini-Cases

Two short analytical cases written on the same 5-table café dataset. Outputs below come directly from running:

```bash
python scripts/run_all.py --dump 06-mini-cases/monthly_sales_report.sql
python scripts/run_all.py --dump 06-mini-cases/customer_retention.sql
```

## 1. Monthly Sales Report (`monthly_sales_report.sql`)

Monthly KPI summary (completed orders only; December covers 2026-12-01 through 2026-12-28):

| Month | Completed Orders | Gross Sales (AZN) | Discounts (AZN) | Net Sales (AZN) | Gross Profit (AZN) | Margin % | Avg Order Value (AZN) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2026-09 | 32 | 621.40 | 10.53 | 610.87 | 443.52 | 72.6% | 19.09 |
| 2026-10 | 33 | 535.30 | 11.66 | 523.64 | 376.24 | 71.9% | 15.87 |
| 2026-11 | 32 | 551.70 | 10.28 | 541.42 | 388.97 | 71.8% | 16.92 |
| 2026-12 | 23 | 428.20 | 11.67 | 416.53 | 299.53 | 71.9% | 18.11 |

Lost value from non-completed orders:
- Cancelled: 13 orders (144.37 AZN potential net sales)
- Refunded: 7 orders (118.28 AZN potential net sales)

Branch share of completed net sales:

| Branch | Completed Orders | Net Sales (AZN) | Share % | Gross Profit (AZN) | Margin % |
| --- | ---: | ---: | ---: | ---: | ---: |
| Port Baku | 41 | 762.98 | 36.5% | 551.68 | 72.3% |
| Fountain Square | 36 | 586.55 | 28.0% | 422.10 | 72.0% |
| Ganjlik | 28 | 520.37 | 24.9% | 375.17 | 72.1% |
| Yasamal | 15 | 222.56 | 10.6% | 159.31 | 71.6% |

Short notes:
- Gross margin stays consistent across branches (71.6% to 72.3%), so revenue differences are driven mostly by order volume rather than pricing or discounting.
- Cancellations and refunds together account for 262.65 AZN in lost net value across the four-month sample.

## 2. Customer Retention (`customer_retention.sql`)

Registered customer segments by completed order count:

| Segment | Customers | Total Spend (AZN) | Avg Spend / Customer (AZN) |
| --- | ---: | ---: | ---: |
| 0 orders (inactive) | 7 | 0.00 | 0.00 |
| 1 order (one-time) | 3 | 39.90 | 13.30 |
| 2-3 orders (repeat) | 12 | 455.68 | 37.97 |
| 4+ orders (regular) | 13 | 1,346.67 | 103.59 |

Loyalty tier comparison (completed orders):

| Tier | Completed Orders | Net Sales (AZN) | Avg Order Value (AZN) |
| --- | ---: | ---: | ---: |
| standard | 66 | 1,268.21 | 19.22 |
| silver | 24 | 366.50 | 15.27 |
| walk-in | 16 | 250.22 | 15.64 |
| gold | 14 | 207.53 | 14.82 |

Repeat timing:
- 25 registered customers placed 2 or more completed orders, averaging **21.9 days** between their first and second order (range: 0 to 59 days).

## Azərbaycanca qısa xülasə
Bu qovluqda iki kiçik biznes keysi var: aylıq satış/mənfəət hesabatı (o cümlədən ləğv və geri qaytarılmalardan yaranan itki və filialların payı) və müştəri təkrar alış təhlili (seqmentlər, loyallıq səviyyəsi və birinci-ikinci sifariş arasındakı orta gün sayı). Bütün rəqəmlər `scripts/run_all.py` vasitəsilə SQLite üzərində icra edilib və yoxlanılıb.
