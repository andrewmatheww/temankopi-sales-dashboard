-- =========================================================
-- TemanKopi Sales & Payments Dashboard
-- 02  KPI and insight queries behind each dashboard view
-- Revenue = SUM(total_amount) of orders with status = 'completed'
-- =========================================================

-- Q1. Headline KPIs
SELECT
    SUM(total_amount)                         AS revenue_idr,
    COUNT(*)                                  AS completed_orders,
    ROUND(AVG(total_amount))                  AS aov_idr,
    COUNT(DISTINCT customer_id)               AS buying_customers
FROM orders
WHERE status = 'completed';

-- Q2. Is revenue really falling? Compare years fairly.
--     2026 only has data to September, so compare average revenue per month.
SELECT
    EXTRACT(YEAR FROM order_datetime)::int                         AS order_year,
    COUNT(DISTINCT DATE_TRUNC('month', order_datetime))            AS months_of_data,
    SUM(total_amount)                                              AS revenue_idr,
    ROUND(SUM(total_amount)::numeric
          / COUNT(DISTINCT DATE_TRUNC('month', order_datetime)))   AS avg_monthly_revenue_idr,
    ROUND(AVG(total_amount))                                       AS aov_idr
FROM orders
WHERE status = 'completed'
GROUP BY 1
ORDER BY 1;

-- Q3. Monthly revenue with month-over-month growth (window function)
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_datetime)::date AS month,
           SUM(total_amount)                         AS revenue_idr
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    revenue_idr,
    ROUND(100.0 * (revenue_idr - LAG(revenue_idr) OVER (ORDER BY month))
          / LAG(revenue_idr) OVER (ORDER BY month), 1)               AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q4. Payment mix: share of orders, AOV and cancellation rate per method
SELECT
    payment_method,
    COUNT(*) FILTER (WHERE status = 'completed')                     AS completed_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'completed')
          / SUM(COUNT(*) FILTER (WHERE status = 'completed')) OVER (), 1) AS share_pct,
    ROUND(AVG(total_amount) FILTER (WHERE status = 'completed'))     AS aov_idr,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*), 1) AS cancel_rate_pct
FROM orders
GROUP BY 1
ORDER BY completed_orders DESC;

-- Q5. Digital payment share by year
SELECT
    EXTRACT(YEAR FROM order_datetime)::int                           AS order_year,
    ROUND(100.0 * COUNT(*) FILTER (WHERE payment_method IN ('QRIS', 'E-Wallet'))
          / COUNT(*), 1)                                             AS digital_share_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE payment_method = 'Cash')
          / COUNT(*), 1)                                             AS cash_share_pct
FROM orders
WHERE status = 'completed'
GROUP BY 1
ORDER BY 1;

-- Q6. Revenue by store type, per store
SELECT
    s.store_type,
    COUNT(DISTINCT s.store_id)                                       AS stores,
    COALESCE(SUM(o.total_amount), 0)                                 AS revenue_idr,
    ROUND(COALESCE(SUM(o.total_amount), 0)::numeric
          / COUNT(DISTINCT s.store_id))                              AS revenue_per_store_idr
FROM stores s
LEFT JOIN orders o
       ON o.store_id = s.store_id
      AND o.status   = 'completed'
GROUP BY 1
ORDER BY revenue_idr DESC;

-- Q7. Top 5 cities by revenue (store city)
SELECT
    s.city,
    SUM(o.total_amount)                                              AS revenue_idr,
    ROUND(100.0 * SUM(o.total_amount) / SUM(SUM(o.total_amount)) OVER (), 1) AS share_pct
FROM orders o
JOIN stores s ON s.store_id = o.store_id
WHERE o.status = 'completed'
GROUP BY 1
ORDER BY revenue_idr DESC
LIMIT 5;

-- Q8. Revenue by product category
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price)                                 AS revenue_idr,
    ROUND(100.0 * SUM(oi.quantity * oi.unit_price)
          / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 1)        AS share_pct
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'completed'
GROUP BY 1
ORDER BY revenue_idr DESC;

-- Q9. Do discounts drive bigger baskets?
SELECT
    CASE WHEN discount > 0 THEN 'With discount' ELSE 'No discount' END AS discount_flag,
    COUNT(*)                                                         AS orders,
    ROUND(AVG(subtotal))                                             AS avg_basket_before_discount_idr,
    ROUND(AVG(total_amount))                                         AS avg_paid_idr,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*), 1) AS cancel_rate_pct
FROM orders
GROUP BY 1;

-- Q10. Busiest hours (all orders)
SELECT
    EXTRACT(HOUR FROM order_datetime)::int                           AS order_hour,
    COUNT(*)                                                         AS orders
FROM orders
GROUP BY 1
ORDER BY orders DESC
LIMIT 5;
