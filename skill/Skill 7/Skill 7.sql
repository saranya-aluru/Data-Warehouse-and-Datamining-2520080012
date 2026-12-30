CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price NUMERIC(10,2)
);

CREATE TABLE store (
    store_id SERIAL PRIMARY KEY,
    store_name VARCHAR(100),
    city VARCHAR(50),
    region VARCHAR(50)
);

CREATE TABLE date_dimension (
    date_id SERIAL PRIMARY KEY,
    sale_date DATE,
    month VARCHAR(20),
    quarter VARCHAR(10),
    year INT
);

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES product(product_id),
    store_id INT REFERENCES store(store_id),
    date_id INT REFERENCES date_dimension(date_id),
    quantity INT,
    total_amount NUMERIC(12,2)
);
INSERT INTO product (product_name, category, price)
VALUES
('Laptop', 'Electronics', 50000),
('Mobile', 'Electronics', 20000),
('Chair', 'Furniture', 5000),
('Table', 'Furniture', 10000),
('Headphones', 'Accessories', 2000);
INSERT INTO store (store_name, city, region)
VALUES
('Store A', 'Hyderabad', 'South'),
('Store B', 'Bangalore', 'South'),
('Store C', 'Delhi', 'North'),
('Store D', 'Mumbai', 'West');
INSERT INTO date_dimension
(sale_date, month, quarter, year)
VALUES
('2026-01-10', 'January', 'Q1', 2026),
('2026-02-15', 'February', 'Q1', 2026),
('2026-03-20', 'March', 'Q1', 2026),
('2026-04-12', 'April', 'Q2', 2026),
('2026-05-18', 'May', 'Q2', 2026);
INSERT INTO sales
(product_id, store_id, date_id, quantity, total_amount)
VALUES
(1, 1, 1, 2, 100000),
(2, 1, 2, 3, 60000),
(3, 2, 3, 5, 25000),
(4, 3, 4, 2, 20000),
(5, 4, 5, 10, 20000),
(1, 2, 2, 1, 50000),
(2, 3, 3, 2, 40000),
(3, 4, 4, 4, 20000);
SELECT * FROM product;

SELECT * FROM store;

SELECT * FROM date_dimension;

SELECT * FROM sales;
CREATE TABLE sales_staging (
    product_id INT,
    store_id INT,
    date_id INT,
    quantity INT,
    total_amount NUMERIC(12,2)
);
INSERT INTO sales_staging
VALUES
(1, 1, 1, 2, 100000),
(2, 2, 2, 3, 60000),
(3, 3, 3, 4, 20000);
CREATE OR REPLACE PROCEDURE process_sales_data()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO sales
    (product_id, store_id, date_id, quantity, total_amount)
    SELECT
        product_id,
        store_id,
        date_id,
        quantity,
        total_amount
    FROM sales_staging
    WHERE quantity > 0
    AND total_amount > 0;

    DELETE FROM sales_staging;
CALL process_sales_data();

SELECT * FROM sales;
SELECT * FROM sales_staging;
SELECT
    st.region,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st
ON s.store_id = st.store_id
GROUP BY st.region;
SELECT
    st.region,
    st.city,
    st.store_name,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st
ON s.store_id = st.store_id
GROUP BY st.region, st.city, st.store_name;
SELECT
    dd.year,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN date_dimension dd
ON s.date_id = dd.date_id
WHERE dd.year = 2026
GROUP BY dd.year;
SELECT
    p.product_name,
    st.region,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN product p
ON s.product_id = p.product_id
JOIN store st
ON s.store_id = st.store_id
WHERE p.category = 'Electronics'
AND st.region = 'South'
GROUP BY p.product_name, st.region;
SELECT
    st.region,
    SUM(CASE
        WHEN p.category = 'Electronics'
        THEN s.total_amount ELSE 0
    END) AS electronics_sales,

    SUM(CASE
        WHEN p.category = 'Furniture'
        THEN s.total_amount ELSE 0
    END) AS furniture_sales,

    SUM(CASE
        WHEN p.category = 'Accessories'
        THEN s.total_amount ELSE 0
    END) AS accessories_sales

FROM sales s
JOIN product p
ON s.product_id = p.product_id
JOIN store st
ON s.store_id = st.store_id
GROUP BY st.region;
CREATE INDEX idx_sales_product
ON sales(product_id);

CREATE INDEX idx_sales_store
ON sales(store_id);

CREATE INDEX idx_sales_date
ON sales(date_id);
ANALYZE sales;

ANALYZE product;

ANALYZE store;

ANALYZE date_dimension;
EXPLAIN ANALYZE
SELECT
    product_id,
    SUM(total_amount)
FROM sales
GROUP BY product_id;
CREATE MATERIALIZED VIEW sales_summary AS
SELECT
    st.region,
    p.category,
    SUM(s.quantity) AS total_quantity,
    SUM(s.total_amount) AS total_revenue
FROM sales s
JOIN store st
ON s.store_id = st.store_id
JOIN product p
ON s.product_id = p.product_id
GROUP BY st.region, p.category;
SELECT * FROM sales_summary;
REFRESH MATERIALIZED VIEW sales_summary;
SELECT
    p.category,
    st.region,
    dd.year,
    SUM(s.quantity) AS total_quantity,
    SUM(s.total_amount) AS total_revenue,
    AVG(s.total_amount) AS average_sales
FROM sales s
JOIN product p
    ON s.product_id = p.product_id
JOIN store st
    ON s.store_id = st.store_id
JOIN date_dimension dd
    ON s.date_id = dd.date_id
GROUP BY
    p.category,
    st.region,
    dd.year
ORDER BY total_revenue DESC;
SELECT COUNT(*) AS total_transactions,
       SUM(quantity) AS total_quantity,
       SUM(total_amount) AS total_revenue
FROM sales;