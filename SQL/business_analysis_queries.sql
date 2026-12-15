
-- OLIST E-COMMERCE FP&A ANALYSIS
-- Database: olist_fpa_project
-- Tools: MySQL Workbench and Excel


-- 1. DATABASE SETUP AND TABLE VERIFICATION

CREATE DATABASE IF NOT EXISTS olist_fpa_project;
USE olist_fpa_project;

SHOW TABLES;

SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM payments;
SELECT COUNT(*) FROM sellers;
SELECT COUNT(*) FROM reviews;
SELECT COUNT(*) FROM geolocation;
SELECT COUNT(*) FROM category_translation;

SELECT * FROM orders LIMIT 10;
SELECT * FROM order_items LIMIT 10;
SELECT * FROM customers LIMIT 10;


-- 2. DATA QUALITY CHECKS

SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id, COUNT(*)
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT order_id, payment_sequential, COUNT(*)
FROM payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT review_id, order_id, COUNT(*)
FROM reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

SELECT
    SUM(order_id IS NULL) AS null_order_id,
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(order_status IS NULL) AS null_order_status
FROM orders;

SELECT
    COUNT(*) AS total_orders,
    SUM(order_delivered_customer_date IS NULL) AS null_delivery_dates,
    SUM(order_delivered_customer_date = '') AS blank_delivery_dates
FROM orders;

SELECT oi.product_id
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT o.customer_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 3. OVERALL REVENUE ANALYSIS

SELECT
    ROUND(SUM(oi.price), 2) AS total_sales_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM order_items oi;

SELECT
    ROUND(SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id;

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS delivered_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY month;

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY month;


-- 4. REVENUE GROWTH ANALYSIS

WITH monthly AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
growth AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,
    ROUND(
        (revenue - previous_revenue) /
        NULLIF(previous_revenue, 0) * 100,
        2
    ) AS mom_growth_pct
FROM growth
ORDER BY month;

SELECT
    YEAR(o.order_purchase_timestamp) AS year,
    ROUND(SUM(oi.price), 2) AS annual_revenue,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY year;

WITH yearly AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS year,
        SUM(oi.price) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.price) / COUNT(DISTINCT o.order_id) AS aov
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
      AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
    GROUP BY YEAR(o.order_purchase_timestamp)
)
SELECT
    ROUND(
        (MAX(CASE WHEN year = 2018 THEN revenue END) -
         MAX(CASE WHEN year = 2017 THEN revenue END)) /
        MAX(CASE WHEN year = 2017 THEN revenue END) * 100, 2
    ) AS revenue_growth_pct,
    ROUND(
        (MAX(CASE WHEN year = 2018 THEN orders END) -
         MAX(CASE WHEN year = 2017 THEN orders END)) /
        MAX(CASE WHEN year = 2017 THEN orders END) * 100, 2
    ) AS order_growth_pct,
    ROUND(
        (MAX(CASE WHEN year = 2018 THEN aov END) -
         MAX(CASE WHEN year = 2017 THEN aov END)) /
        MAX(CASE WHEN year = 2017 THEN aov END) * 100, 2
    ) AS aov_growth_pct
FROM yearly;


-- 5. PRODUCT AND CATEGORY ANALYSIS

SELECT
    p.product_category_name,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY revenue DESC;

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(
        SUM(oi.price) /
        (
            SELECT SUM(oi2.price)
            FROM orders o2
            JOIN order_items oi2 ON o2.order_id = oi2.order_id
            WHERE o2.order_status = 'delivered'
        ) * 100,
        2
    ) AS revenue_contribution_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY revenue DESC;

SELECT
    product_category_name,
    COUNT(DISTINCT product_id) AS product_count
FROM products
GROUP BY product_category_name
ORDER BY product_count DESC;

SELECT
    p.product_category_name,
    COUNT(DISTINCT p.product_id) AS product_count,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(AVG(oi.price), 2) AS average_selling_price
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY revenue DESC;


-- 6. CUSTOMER ANALYSIS

SELECT
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN order_count = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM customer_orders
GROUP BY customer_type;

WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    DATE_FORMAT(first_purchase_date, '%Y-%m') AS month,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY DATE_FORMAT(first_purchase_date, '%Y-%m')
ORDER BY month;


-- 7. GEOGRAPHIC ANALYSIS

SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY aov DESC;


-- 8. PAYMENT ANALYSIS

SELECT
    payment_type,
    COUNT(*) AS transactions,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;

SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(
        SUM(payment_value) /
        (SELECT SUM(payment_value) FROM payments) * 100,
        2
    ) AS payment_contribution_pct
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;


-- 9. ORDER STATUS AND CANCELLATION ANALYSIS

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS affected_orders,
    ROUND(SUM(oi.price), 2) AS item_value,
    ROUND(SUM(oi.freight_value), 2) AS freight_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status IN ('canceled', 'unavailable')
GROUP BY o.order_status;


-- 10. DELIVERY PERFORMANCE ANALYSIS

SELECT
    ROUND(AVG(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )), 2) AS average_delivery_days,
    MIN(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )) AS minimum_delivery_days,
    MAX(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )) AS maximum_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date <> '';

SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
        THEN 'On Time / Early'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND order_estimated_delivery_date <> ''
GROUP BY delivery_status;

SELECT
    ROUND(AVG(DATEDIFF(
        order_delivered_customer_date,
        order_estimated_delivery_date
    )), 2) AS average_delay_days,
    MAX(DATEDIFF(
        order_delivered_customer_date,
        order_estimated_delivery_date
    )) AS maximum_delay_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date <> ''
  AND order_estimated_delivery_date IS NOT NULL
  AND order_estimated_delivery_date <> ''
  AND order_delivered_customer_date > order_estimated_delivery_date;


-- 11. ESTIMATED PROFITABILITY ANALYSIS

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) * 0.70, 2) AS estimated_cogs,
    ROUND(SUM(oi.price) * 0.30, 2) AS estimated_gross_profit
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY estimated_gross_profit DESC;

SELECT
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) * 0.65, 2) AS optimistic_cogs,
    ROUND(SUM(oi.price) * 0.35, 2) AS optimistic_gross_profit,
    ROUND(SUM(oi.price) * 0.70, 2) AS base_cogs,
    ROUND(SUM(oi.price) * 0.30, 2) AS base_gross_profit,
    ROUND(SUM(oi.price) * 0.75, 2) AS conservative_cogs,
    ROUND(SUM(oi.price) * 0.25, 2) AS conservative_gross_profit
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) * 0.70, 2) AS estimated_cogs,
    ROUND(SUM(oi.price) * 0.30, 2) AS estimated_gross_profit
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY month;


-- 12. SELLER PERFORMANCE ANALYSIS

SELECT
    s.seller_id,
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_state
ORDER BY revenue DESC
LIMIT 10;

WITH seller_revenue AS (
    SELECT
        s.seller_id,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id
),
ranked_sellers AS (
    SELECT
        seller_id,
        revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS rn
    FROM seller_revenue
)
SELECT
    ROUND(SUM(CASE WHEN rn <= 10 THEN revenue ELSE 0 END), 2)
        AS top_10_revenue,
    ROUND(
        SUM(CASE WHEN rn <= 10 THEN revenue ELSE 0 END)
        / SUM(revenue) * 100,
        2
    ) AS top_10_contribution_pct
FROM ranked_sellers;

SELECT
    s.seller_id,
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN o.order_id
    END) AS late_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN o.order_id
        END) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date <> ''
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_estimated_delivery_date <> ''
GROUP BY s.seller_id, s.seller_state
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY late_delivery_pct DESC;

SELECT
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN o.order_id
    END) AS late_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN o.order_id
        END) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date <> ''
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_estimated_delivery_date <> ''
GROUP BY s.seller_state
ORDER BY late_delivery_pct DESC;

SELECT
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) * 0.70, 2) AS estimated_cogs,
    ROUND(SUM(oi.price) * 0.30, 2) AS estimated_gross_profit
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_state
ORDER BY revenue DESC;

WITH state_revenue AS (
    SELECT
        s.seller_state,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_state
),
contribution AS (
    SELECT
        seller_state,
        revenue,
        revenue / SUM(revenue) OVER () * 100 AS contribution_pct
    FROM state_revenue
)
SELECT
    seller_state,
    ROUND(revenue, 2) AS revenue,
    ROUND(contribution_pct, 2) AS contribution_pct,
    ROUND(SUM(contribution_pct) OVER (ORDER BY revenue DESC), 2)
        AS cumulative_contribution_pct
FROM contribution
ORDER BY revenue DESC;

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'),
    s.seller_state
ORDER BY month, revenue DESC;


-- 13. REVIEW AND CUSTOMER SATISFACTION ANALYSIS

SELECT
    r.review_score,
    COUNT(*) AS review_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM reviews r
JOIN orders o ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY r.review_score
ORDER BY r.review_score;

SELECT
    CASE
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
        THEN 'On Time / Early'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS review_count,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date <> ''
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_estimated_delivery_date <> ''
GROUP BY delivery_status;

WITH order_category AS (
    SELECT DISTINCT
        oi.order_id,
        p.product_category_name
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
)
SELECT
    oc.product_category_name,
    COUNT(DISTINCT r.review_id) AS review_count,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
JOIN order_category oc ON o.order_id = oc.order_id
WHERE o.order_status = 'delivered'
GROUP BY oc.product_category_name
ORDER BY average_review_score;

WITH order_category AS (
    SELECT DISTINCT
        oi.order_id,
        p.product_category_name
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
)
SELECT
    oc.product_category_name,
    COUNT(DISTINCT r.review_id) AS total_reviews,
    COUNT(DISTINCT CASE
        WHEN r.review_score IN (1, 2) THEN r.review_id
    END) AS negative_reviews,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN r.review_score IN (1, 2) THEN r.review_id
        END) * 100.0 / COUNT(DISTINCT r.review_id),
        2
    ) AS negative_review_pct
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
JOIN order_category oc ON o.order_id = oc.order_id
WHERE o.order_status = 'delivered'
GROUP BY oc.product_category_name
ORDER BY negative_review_pct DESC;


-- 14. DELIVERY PERFORMANCE BY PRODUCT CATEGORY

SELECT
    p.product_category_name,
    COUNT(*) AS total_items,
    SUM(CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS late_items,
    ROUND(
        SUM(CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date <> ''
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_estimated_delivery_date <> ''
GROUP BY p.product_category_name
ORDER BY late_delivery_pct DESC;


-- 15. SEASONALITY ANALYSIS

SELECT
    MONTH(o.order_purchase_timestamp) AS month_number,
    MONTHNAME(o.order_purchase_timestamp) AS month_name,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    MONTH(o.order_purchase_timestamp),
    MONTHNAME(o.order_purchase_timestamp)
ORDER BY month_number;

SELECT
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month_number,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp),
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY year, month_number;


-- 16. FINAL MONTHLY REVENUE VIEW FOR EXCEL

CREATE OR REPLACE VIEW monthly_revenue_baseline AS
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS aov
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m');

SELECT *
FROM monthly_revenue_baseline
ORDER BY month;
