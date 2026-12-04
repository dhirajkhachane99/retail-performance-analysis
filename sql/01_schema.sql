-- All source values are retained as text in the raw layer.
CREATE TABLE raw_orders (
    row_id TEXT, order_id TEXT, order_date TEXT, ship_date TEXT,
    ship_mode TEXT, customer_id TEXT, customer_name TEXT, segment TEXT,
    country TEXT, city TEXT, state TEXT, postal_code TEXT, region TEXT,
    product_id TEXT, category TEXT, sub_category TEXT, product_name TEXT,
    sales TEXT, quantity TEXT, discount TEXT, profit TEXT
);

-- Monetary values and discount fractions use scale 10000.
-- Example: 261.96 is stored as 2619600. Source text remains in raw_orders.
CREATE TABLE typed_order_lines (
    row_id INTEGER PRIMARY KEY,
    order_id TEXT NOT NULL,
    order_date TEXT NOT NULL CHECK (date(order_date) = order_date),
    ship_date TEXT NOT NULL CHECK (date(ship_date) = ship_date AND ship_date >= order_date),
    ship_mode TEXT NOT NULL, customer_id TEXT NOT NULL,
    customer_name TEXT NOT NULL, segment TEXT NOT NULL,
    country TEXT NOT NULL, city TEXT NOT NULL, state TEXT NOT NULL,
    postal_code TEXT NOT NULL, region TEXT NOT NULL,
    product_id TEXT NOT NULL, category TEXT NOT NULL, sub_category TEXT NOT NULL,
    product_name TEXT NOT NULL,
    sales_scaled INTEGER NOT NULL CHECK (sales_scaled > 0),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    discount_scaled INTEGER NOT NULL CHECK (discount_scaled BETWEEN 0 AND 10000),
    profit_scaled INTEGER NOT NULL
);

CREATE INDEX idx_lines_order ON typed_order_lines(order_id);
CREATE INDEX idx_lines_customer_date ON typed_order_lines(customer_id, order_date);
CREATE INDEX idx_lines_product ON typed_order_lines(product_id);

CREATE TABLE build_metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL);
