-- E-commerce Returns & Customer Experience Analysis
-- Assumes CSVs are loaded into tables with these exact names.
-- SQL is broadly portable; date functions may vary by database.

-- 1. Overall item-level return rate
SELECT
    COUNT(*) AS total_order_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi;

-- 2. Return rate by product category
SELECT
    p.category,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY return_rate DESC;

-- 3. Brand x category return rate (filter low-volume groups)
SELECT
    p.brand, p.category,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.brand, p.category
HAVING COUNT(*) >= 30
ORDER BY return_rate DESC;

-- 4. Return reasons and refund amount
SELECT
    r.return_reason,
    COUNT(*) AS returned_items,
    SUM(r.refund_amount) AS total_refund
FROM returns r
GROUP BY r.return_reason
ORDER BY returned_items DESC;

-- 5. Payment mode comparison
SELECT
    o.payment_mode,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
GROUP BY o.payment_mode
ORDER BY return_rate DESC;

-- 6. New vs repeat customer comparison
SELECT
    c.customer_cohort,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_cohort;

-- 7. City-level return rates
SELECT
    o.city, o.state,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
GROUP BY o.city, o.state
HAVING COUNT(*) >= 25
ORDER BY return_rate DESC;

-- 8. Warehouse-level return rates
SELECT
    o.warehouse,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
GROUP BY o.warehouse
ORDER BY return_rate DESC;

-- 9. Monthly return trend (SQLite-compatible strftime; adapt for other DBs)
SELECT
    strftime('%Y-%m', o.order_date) AS order_month,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
GROUP BY strftime('%Y-%m', o.order_date)
ORDER BY order_month;

-- 10. Root-cause drilldown: return reason by category and brand
SELECT
    p.brand, p.category, r.return_reason,
    COUNT(*) AS returned_items,
    SUM(r.refund_amount) AS refund_amount
FROM returns r
JOIN order_items oi ON oi.order_item_id = r.order_item_id
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.brand, p.category, r.return_reason
ORDER BY returned_items DESC;

-- 11. Customer cohort x payment mode
SELECT
    c.customer_cohort, o.payment_mode,
    COUNT(*) AS total_items,
    SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) AS returned_items,
    1.0 * SUM(CASE WHEN oi.is_returned = 1 THEN 1 ELSE 0 END) / COUNT(*) AS return_rate
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_cohort, o.payment_mode
ORDER BY c.customer_cohort, return_rate DESC;
