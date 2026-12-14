-- =========================================================
-- TemanKopi Sales & Payments Dashboard
-- 01  Build the two analysis-ready tables used by the Looker Studio dashboard
-- Database: PostgreSQL (TemanKopi). Read-only: SELECTs only.
-- Personal columns (names, email, phone) are left out on purpose.
-- =========================================================

-- 1) One row per order, joined to its store and customer
--    Export as data/tk_orders.csv
SELECT
    o.order_id,
    o.order_datetime,
    o.order_datetime::date                                AS order_date,
    EXTRACT(YEAR  FROM o.order_datetime)::int             AS order_year,
    EXTRACT(MONTH FROM o.order_datetime)::int             AS order_month,
    EXTRACT(HOUR  FROM o.order_datetime)::int             AS order_hour,
    TRIM(TO_CHAR(o.order_datetime, 'Day'))                AS order_weekday,
    o.order_type,
    o.payment_method,
    CASE
        WHEN o.payment_method IN ('QRIS', 'E-Wallet')        THEN 'Digital (QRIS / E-Wallet)'
        WHEN o.payment_method IN ('Debit Card', 'Credit Card') THEN 'Card'
        ELSE 'Cash'
    END                                                   AS payment_group,
    o.status,
    o.subtotal,
    o.discount,
    CASE WHEN o.discount > 0 THEN 'Yes' ELSE 'No' END    AS has_discount,
    o.total_amount,
    s.store_id,
    s.store_name,
    s.city                                                AS store_city,
    s.province                                            AS store_province,
    s.store_type,
    c.customer_id,
    c.segment                                             AS customer_segment,
    c.city                                                AS customer_city,
    c.gender                                              AS customer_gender,
    CASE
        WHEN c.birth_date IS NULL                                      THEN 'Unknown'
        WHEN DATE_PART('year', AGE(o.order_datetime, c.birth_date)) < 25 THEN '<25'
        WHEN DATE_PART('year', AGE(o.order_datetime, c.birth_date)) < 35 THEN '25-34'
        WHEN DATE_PART('year', AGE(o.order_datetime, c.birth_date)) < 45 THEN '35-44'
        ELSE '45+'
    END                                                   AS customer_age_group
FROM orders o
JOIN stores    s ON s.store_id    = o.store_id
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- 2) One row per order line, joined to its product and order
--    Export as data/tk_order_items.csv
SELECT
    oi.order_item_id,
    oi.order_id,
    o.order_datetime::date                                AS order_date,
    o.status,
    p.product_id,
    p.product_name,
    p.category,
    p.launch_date,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price                           AS line_revenue,
    CASE WHEN o.order_datetime::date < p.launch_date
         THEN 'Yes' ELSE 'No' END                         AS sold_before_launch
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
ORDER BY oi.order_item_id;
