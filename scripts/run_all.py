import argparse
import csv
import pathlib
import sqlite3

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCHEMA_SQL = ROOT / "schema" / "schema.sql"
DATA_DIR = ROOT / "schema" / "data"

TABLE_LOAD_ORDER = [
    ("branches", ["branch_id", "branch_name", "district", "opened_date", "seats"]),
    ("menu_items", ["item_id", "item_name", "category", "unit_cost", "unit_price", "is_active"]),
    ("customers", ["customer_id", "full_name", "district", "signup_date", "loyalty_tier", "referred_by"]),
    ("orders", ["order_id", "branch_id", "customer_id", "order_date", "order_hour", "status", "payment_method"]),
    ("order_items", ["order_item_id", "order_id", "item_id", "quantity", "unit_price_azn", "discount_pct"]),
]


def build_db():
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.executescript(SCHEMA_SQL.read_text(encoding="utf-8"))

    for table, cols in TABLE_LOAD_ORDER:
        csv_path = DATA_DIR / f"{table}.csv"
        placeholders = ", ".join("?" for _ in cols)
        sql = f"INSERT INTO {table} ({', '.join(cols)}) VALUES ({placeholders})"
        with csv_path.open("r", encoding="utf-8", newline="") as f:
            reader = csv.DictReader(f)
            rows = []
            for row in reader:
                rows.append([None if row[c] == "" else row[c] for c in cols])
        conn.executemany(sql, rows)

    conn.commit()
    return conn


def split_queries(sql_text):
    queries = []
    current = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if not stripped and not current:
            continue
        current.append(line)
        if stripped.endswith(";"):
            block = "\n".join(current).strip()
            has_sql = any(l.strip() and not l.strip().startswith("--") for l in current)
            if has_sql:
                queries.append(block)
            current = []
    return queries


def format_table(headers, rows):
    str_rows = [[("NULL" if v is None else str(v)) for v in row] for row in rows]
    widths = [len(h) for h in headers]
    for r in str_rows:
        for i, val in enumerate(r):
            widths[i] = max(widths[i], len(val))
    header_line = " | ".join(h.ljust(widths[i]) for i, h in enumerate(headers))
    sep_line = "-+-".join("-" * w for w in widths)
    body = [" | ".join(r[i].ljust(widths[i]) for i in range(len(headers))) for r in str_rows]
    return "\n".join([header_line, sep_line, *body])


def main():
    parser = argparse.ArgumentParser(description="Load cafe sample CSVs into SQLite and execute SQL files.")
    parser.add_argument("--dump", help="Relative path to a .sql file whose full results should be printed.")
    args = parser.parse_args()

    conn = build_db()
    sql_files = sorted(
        p for p in ROOT.rglob("*.sql")
        if p.resolve() != SCHEMA_SQL.resolve()
    )

    if args.dump:
        target = (ROOT / args.dump).resolve()
        sql_files = [target]

    total_queries = 0
    for path in sql_files:
        rel = path.relative_to(ROOT).as_posix()
        queries = split_queries(path.read_text(encoding="utf-8"))
        print(f"\n=== {rel} ({len(queries)} queries) ===")
        for idx, query in enumerate(queries, start=1):
            cur = conn.execute(query)
            headers = [d[0] for d in cur.description] if cur.description else []
            rows = cur.fetchall()
            total_queries += 1
            if args.dump:
                title_lines = [l.strip() for l in query.splitlines() if l.strip().startswith("-- Q")]
                title = title_lines[0] if title_lines else f"-- Query {idx}"
                print(f"\n{title}")
                print(format_table(headers, rows))
            else:
                print(f"  Q{idx}: {len(rows)} row(s) returned")

    print(f"\nExecuted {total_queries} queries with 0 errors.")


if __name__ == "__main__":
    main()
