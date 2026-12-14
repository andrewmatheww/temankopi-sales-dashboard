-- =========================================================
-- TemanKopi Sales & Payments Dashboard
-- 03  Data quality checks run before building the dashboard
-- =========================================================

-- DQ1. total_amount should equal subtotal - discount        (expected: 0)
SELECT COUNT(*) AS mismatched_orders
FROM orders
WHERE total_amount <> subtotal - discount;

-- DQ2. Order subtotal should equal the sum of its lines        (expected: 0)
SELECT COUNT(*) AS mismatched_subtotals
FROM orders o
JOIN (SELECT order_id, SUM(quantity * unit_price) AS line_total
      FROM order_items GROUP BY order_id) li ON li.order_id = o.order_id
WHERE o.subtotal <> li.line_total;

-- DQ3. Orders with no order lines                              (expected: 0)
SELECT COUNT(*) AS orders_without_items
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id);

-- DQ4. Line price differs from the product's list price        (expected: 0)
SELECT COUNT(*) AS price_mismatches
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
WHERE oi.unit_price <> p.price;

-- DQ5. Items sold before the product's launch_date             (FINDING)
SELECT
    p.category,
    COUNT(*)                         AS lines_before_launch,
    COUNT(DISTINCT p.product_id)     AS products_affected
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_datetime::date < p.launch_date
GROUP BY ROLLUP (p.category)
ORDER BY lines_before_launch DESC;

-- DQ6. Customers labelled by segment who have never ordered    (FINDING)
SELECT
    c.segment,
    COUNT(*)                                          AS customers,
    COUNT(*) FILTER (WHERE o.customer_id IS NULL)     AS never_ordered
FROM customers c
LEFT JOIN (SELECT DISTINCT customer_id FROM orders) o ON o.customer_id = c.customer_id
GROUP BY 1
ORDER BY customers DESC;
