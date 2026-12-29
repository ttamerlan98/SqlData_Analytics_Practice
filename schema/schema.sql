CREATE TABLE branches (
    branch_id   INTEGER PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    district    VARCHAR(60) NOT NULL,
    opened_date DATE NOT NULL,
    seats       INTEGER NOT NULL
);

CREATE TABLE menu_items (
    item_id    INTEGER PRIMARY KEY,
    item_name  VARCHAR(100) NOT NULL,
    category   VARCHAR(40) NOT NULL,
    unit_cost  DECIMAL(8, 2) NOT NULL,
    unit_price DECIMAL(8, 2) NOT NULL,
    is_active  INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    district     VARCHAR(60),
    signup_date  DATE NOT NULL,
    loyalty_tier VARCHAR(20) NOT NULL,
    referred_by  INTEGER REFERENCES customers(customer_id)
);

CREATE TABLE orders (
    order_id       INTEGER PRIMARY KEY,
    branch_id      INTEGER NOT NULL REFERENCES branches(branch_id),
    customer_id    INTEGER REFERENCES customers(customer_id),
    order_date     DATE NOT NULL,
    order_hour     INTEGER NOT NULL,
    status         VARCHAR(20) NOT NULL,
    payment_method VARCHAR(20) NOT NULL
);

CREATE TABLE order_items (
    order_item_id  INTEGER PRIMARY KEY,
    order_id       INTEGER NOT NULL REFERENCES orders(order_id),
    item_id        INTEGER NOT NULL REFERENCES menu_items(item_id),
    quantity       INTEGER NOT NULL,
    unit_price_azn DECIMAL(8, 2) NOT NULL,
    discount_pct   DECIMAL(5, 2) NOT NULL DEFAULT 0
);
