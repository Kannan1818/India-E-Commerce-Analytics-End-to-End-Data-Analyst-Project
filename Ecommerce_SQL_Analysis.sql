-- ============================================================
-- PROJECT  : India E-Commerce Analytics (Multi-Category)
-- TOOL     : MySQL 8.0+ / PostgreSQL 14+
-- DATASET  : 25,000 Orders | 2,000 Customers | 480 Products
-- AUTHOR   : Data Analyst Portfolio Project
-- PERIOD   : January 2022 – December 2023
-- ============================================================

-- ============================================================
-- MODULE 1: DATABASE SETUP & TABLE CREATION
-- ============================================================

CREATE DATABASE IF NOT EXISTS ecommerce_india;
USE ecommerce_india;

-- ── Customers Table ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
    customer_id        VARCHAR(10)  PRIMARY KEY,
    customer_name      VARCHAR(100) NOT NULL,
    email              VARCHAR(100),
    phone              VARCHAR(20),
    city               VARCHAR(50),
    state              VARCHAR(50),
    registration_date  DATE,
    customer_segment   VARCHAR(20),   -- Premium / Regular / Occasional
    age_group          VARCHAR(10),
    gender             VARCHAR(10)
);

-- ── Products Table ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
    product_id        VARCHAR(10)   PRIMARY KEY,
    product_name      VARCHAR(200)  NOT NULL,
    category          VARCHAR(50),
    sub_category      VARCHAR(50),
    brand             VARCHAR(50),
    mrp               DECIMAL(10,2),
    selling_price     DECIMAL(10,2),
    cost_price        DECIMAL(10,2),
    discount_pct      DECIMAL(5,2),
    rating            DECIMAL(3,1),
    review_count      INT,
    stock_quantity    INT,
    is_active         BOOLEAN
);

-- ── Orders Table ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
    order_id          VARCHAR(12)  PRIMARY KEY,
    customer_id       VARCHAR(10)  REFERENCES customers(customer_id),
    product_id        VARCHAR(10)  REFERENCES products(product_id),
    order_date        DATE,
    ship_date         DATE,
    delivery_date     DATE,
    order_status      VARCHAR(20),   -- Delivered/Shipped/Processing/Cancelled/Returned
    quantity          INT,
    unit_price        DECIMAL(10,2),
    discount_amount   DECIMAL(10,2),
    tax_amount        DECIMAL(10,2),
    total_amount      DECIMAL(12,2),
    payment_method    VARCHAR(30),
    channel           VARCHAR(20),
    city              VARCHAR(50),
    state             VARCHAR(50)
);

-- ── Returns Table ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS returns (
    return_id         VARCHAR(12)  PRIMARY KEY,
    order_id          VARCHAR(12)  REFERENCES orders(order_id),
    customer_id       VARCHAR(10)  REFERENCES customers(customer_id),
    product_id        VARCHAR(10)  REFERENCES products(product_id),
    return_date       DATE,
    return_reason     VARCHAR(100),
    refund_amount     DECIMAL(12,2),
    return_status     VARCHAR(20)
);

-- ── Indexes for Performance ───────────────────────────────────
CREATE INDEX idx_orders_date        ON orders(order_date);
CREATE INDEX idx_orders_customer    ON orders(customer_id);
CREATE INDEX idx_orders_product     ON orders(product_id);
CREATE INDEX idx_orders_status      ON orders(order_status);
CREATE INDEX idx_products_category  ON products(category);
CREATE INDEX idx_returns_order      ON returns(order_id);


-- ============================================================
-- MODULE 2: DATA QUALITY CHECKS
-- ============================================================

-- 2.1 Null check across all tables
SELECT 'orders'    AS tbl, COUNT(*) AS total_rows,
       SUM(CASE WHEN order_id      IS NULL THEN 1 ELSE 0 END) AS null_order_id,
       SUM(CASE WHEN customer_id   IS NULL THEN 1 ELSE 0 END) AS null_customer,
       SUM(CASE WHEN total_amount  IS NULL THEN 1 ELSE 0 END) AS null_amount
FROM orders
UNION ALL
SELECT 'customers', COUNT(*),
       SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN email        IS NULL THEN 1 ELSE 0 END),
       NULL
FROM customers
UNION ALL
SELECT 'products', COUNT(*),
       SUM(CASE WHEN product_id    IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN selling_price IS NULL THEN 1 ELSE 0 END),
       NULL
FROM products;

-- 2.2 Duplicate order check
SELECT order_id, COUNT(*) AS cnt
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 2.3 Negative/zero amounts
SELECT COUNT(*) AS invalid_amounts
FROM orders
WHERE total_amount <= 0 OR unit_price <= 0;

-- 2.4 Orphan orders (no matching customer)
SELECT o.order_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 2.5 Delivery date before ship date (logical error check)
SELECT order_id, ship_date, delivery_date
FROM orders
WHERE delivery_date < ship_date
  AND delivery_date IS NOT NULL;

-- 2.6 Order timeline consistency
SELECT order_id, order_date, ship_date,
       DATEDIFF(ship_date, order_date) AS processing_days
FROM orders
WHERE DATEDIFF(ship_date, order_date) > 10;


-- ============================================================
-- MODULE 3: REVENUE & SALES ANALYSIS
-- ============================================================

-- 3.1 Overall KPIs snapshot
SELECT
    COUNT(DISTINCT order_id)                                           AS total_orders,
    COUNT(DISTINCT customer_id)                                        AS unique_customers,
    SUM(total_amount)                                                  AS gross_revenue,
    SUM(CASE WHEN order_status = 'Delivered' THEN total_amount END)    AS net_revenue,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN total_amount END),2) AS avg_order_value,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)*100.0
          / COUNT(*), 2)                                               AS cancellation_rate_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned'  THEN 1 ELSE 0 END)*100.0
          / COUNT(*), 2)                                               AS return_rate_pct
FROM orders;

-- 3.2 Monthly revenue trend with MoM growth
WITH monthly_rev AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m')           AS yr_month,
        YEAR(order_date)                            AS yr,
        MONTH(order_date)                           AS mo,
        SUM(total_amount)                           AS revenue,
        COUNT(DISTINCT order_id)                    AS orders,
        ROUND(AVG(total_amount), 2)                 AS aov
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY yr_month, yr, mo
)
SELECT *,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY yr_month))
          / LAG(revenue) OVER (ORDER BY yr_month) * 100, 2)  AS mom_growth_pct
FROM monthly_rev
ORDER BY yr_month;

-- 3.3 Quarterly performance
SELECT
    CONCAT('Q', QUARTER(order_date), '-', YEAR(order_date))  AS quarter,
    SUM(total_amount)                                          AS revenue,
    COUNT(DISTINCT order_id)                                   AS orders,
    COUNT(DISTINCT customer_id)                                AS unique_buyers,
    ROUND(AVG(total_amount), 2)                                AS aov,
    SUM(quantity)                                              AS units_sold
FROM orders
WHERE order_status = 'Delivered'
GROUP BY quarter
ORDER BY YEAR(order_date), QUARTER(order_date);

-- 3.4 Year-over-year comparison
SELECT
    YEAR(order_date) AS year,
    SUM(total_amount)           AS revenue,
    COUNT(DISTINCT order_id)    AS orders,
    SUM(quantity)               AS units,
    ROUND(AVG(total_amount),2)  AS aov,
    COUNT(DISTINCT customer_id) AS buyers
FROM orders
WHERE order_status = 'Delivered'
GROUP BY YEAR(order_date);

-- 3.5 Revenue by day of week (consumer behaviour)
SELECT
    DAYNAME(order_date)  AS day_name,
    DAYOFWEEK(order_date) AS day_num,
    COUNT(*)             AS orders,
    ROUND(SUM(total_amount),2) AS revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY day_name, day_num
ORDER BY day_num;

-- 3.6 Revenue by channel
SELECT
    channel,
    COUNT(DISTINCT order_id)                AS orders,
    ROUND(SUM(total_amount),2)              AS revenue,
    ROUND(AVG(total_amount),2)              AS aov,
    ROUND(SUM(total_amount)*100.0
          / SUM(SUM(total_amount)) OVER(),2) AS revenue_pct
FROM orders
WHERE order_status = 'Delivered'
GROUP BY channel
ORDER BY revenue DESC;


-- ============================================================
-- MODULE 4: CATEGORY & PRODUCT ANALYSIS
-- ============================================================

-- 4.1 Category performance
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)              AS orders,
    SUM(o.quantity)                         AS units_sold,
    ROUND(SUM(o.total_amount),2)            AS revenue,
    ROUND(AVG(o.total_amount),2)            AS aov,
    ROUND(SUM(o.total_amount)*100.0
          / SUM(SUM(o.total_amount)) OVER(),2) AS revenue_share_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- 4.2 Sub-category drill-down
SELECT
    p.category,
    p.sub_category,
    COUNT(DISTINCT o.order_id)   AS orders,
    SUM(o.quantity)              AS units,
    ROUND(SUM(o.total_amount),2) AS revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category, p.sub_category
ORDER BY p.category, revenue DESC;

-- 4.3 Top 10 products by revenue
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    p.category,
    COUNT(o.order_id)            AS orders,
    SUM(o.quantity)              AS units_sold,
    ROUND(SUM(o.total_amount),2) AS revenue,
    ROUND(p.selling_price - p.cost_price, 2) AS unit_margin,
    ROUND((p.selling_price - p.cost_price)/p.selling_price * 100, 2) AS margin_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.brand, p.category,
         p.selling_price, p.cost_price
ORDER BY revenue DESC
LIMIT 10;

-- 4.4 Brand performance ranking
SELECT
    p.brand,
    COUNT(DISTINCT p.category)   AS categories_present,
    COUNT(DISTINCT o.order_id)   AS orders,
    ROUND(SUM(o.total_amount),2) AS revenue,
    ROUND(AVG(p.rating),1)       AS avg_rating,
    RANK() OVER (ORDER BY SUM(o.total_amount) DESC) AS revenue_rank
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.brand
ORDER BY revenue DESC
LIMIT 20;

-- 4.5 Slow-moving products (high stock, low orders)
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.stock_quantity,
    COALESCE(sold.units_sold, 0) AS units_sold_ytd,
    ROUND(p.stock_quantity / NULLIF(COALESCE(sold.units_sold, 0), 0), 1) AS stock_to_sales_ratio
FROM products p
LEFT JOIN (
    SELECT product_id, SUM(quantity) AS units_sold
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY product_id
) sold ON p.product_id = sold.product_id
WHERE p.stock_quantity > 100
  AND COALESCE(sold.units_sold, 0) < 20
ORDER BY p.stock_quantity DESC
LIMIT 20;

-- 4.6 Products with discount analysis
SELECT
    category,
    ROUND(AVG(discount_pct)*100, 2)     AS avg_discount_pct,
    ROUND(AVG(mrp),2)                    AS avg_mrp,
    ROUND(AVG(selling_price),2)          AS avg_selling_price,
    ROUND(AVG(mrp - selling_price),2)    AS avg_discount_value_inr
FROM products
WHERE is_active = TRUE
GROUP BY category
ORDER BY avg_discount_pct DESC;


-- ============================================================
-- MODULE 5: CUSTOMER ANALYTICS
-- ============================================================

-- 5.1 Customer lifetime value (CLTV)
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.city,
    COUNT(DISTINCT o.order_id)   AS total_orders,
    SUM(o.total_amount)          AS lifetime_value,
    MIN(o.order_date)            AS first_order,
    MAX(o.order_date)            AS last_order,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS customer_lifespan_days,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.order_id),2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.customer_segment, c.city
ORDER BY lifetime_value DESC
LIMIT 20;

-- 5.2 RFM Scoring (Recency, Frequency, Monetary)
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF('2023-12-31', MAX(order_date))  AS recency_days,
        COUNT(DISTINCT order_id)                  AS frequency,
        SUM(total_amount)                         AS monetary
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,   -- lower = better
        NTILE(5) OVER (ORDER BY frequency     ASC)  AS f_score,
        NTILE(5) OVER (ORDER BY monetary      ASC)  AS m_score
    FROM rfm_base
),
rfm_segments AS (
    SELECT *,
        r_score + f_score + m_score AS rfm_total,
        CASE
            WHEN r_score + f_score + m_score >= 12 THEN 'Champions'
            WHEN r_score + f_score + m_score >= 9  THEN 'Loyal Customers'
            WHEN r_score + f_score + m_score >= 6  THEN 'Potential Loyalists'
            WHEN r_score + f_score + m_score >= 3  THEN 'At Risk'
            ELSE 'Lost'
        END AS rfm_segment
    FROM rfm_scored
)
SELECT
    rfm_segment,
    COUNT(*)                        AS customers,
    ROUND(AVG(recency_days),0)      AS avg_recency_days,
    ROUND(AVG(frequency),1)         AS avg_frequency,
    ROUND(AVG(monetary),2)          AS avg_monetary,
    ROUND(SUM(monetary),2)          AS total_monetary
FROM rfm_segments
GROUP BY rfm_segment
ORDER BY avg_monetary DESC;

-- 5.3 New vs Returning customers per month
WITH first_orders AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS yr_month,
    COUNT(DISTINCT CASE WHEN DATE_FORMAT(o.order_date,'%Y-%m') = DATE_FORMAT(f.first_order_date,'%Y-%m')
                   THEN o.customer_id END) AS new_customers,
    COUNT(DISTINCT CASE WHEN DATE_FORMAT(o.order_date,'%Y-%m') > DATE_FORMAT(f.first_order_date,'%Y-%m')
                   THEN o.customer_id END) AS returning_customers
FROM orders o
JOIN first_orders f ON o.customer_id = f.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY yr_month
ORDER BY yr_month;

-- 5.4 Customer retention cohort (monthly)
WITH cohort_base AS (
    SELECT
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
),
order_periods AS (
    SELECT
        o.customer_id,
        c.cohort_month,
        DATE_FORMAT(o.order_date, '%Y-%m')  AS order_month,
        PERIOD_DIFF(
            DATE_FORMAT(o.order_date, '%Y%m'),
            DATE_FORMAT(c.cohort_month, '%Y%m')
        )                                    AS period_number
    FROM orders o
    JOIN cohort_base c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'Delivered'
)
SELECT
    cohort_month,
    period_number,
    COUNT(DISTINCT customer_id) AS customers
FROM order_periods
GROUP BY cohort_month, period_number
ORDER BY cohort_month, period_number;

-- 5.5 High-value customer segments
SELECT
    c.customer_segment,
    c.age_group,
    c.gender,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(AVG(o.total_amount),2)  AS avg_order_value,
    ROUND(SUM(o.total_amount),2)  AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_segment, c.age_group, c.gender
ORDER BY total_revenue DESC;

-- 5.6 Geographic analysis — State-level revenue
SELECT
    o.state,
    COUNT(DISTINCT o.customer_id)  AS buyers,
    COUNT(DISTINCT o.order_id)     AS orders,
    ROUND(SUM(o.total_amount),2)   AS revenue,
    ROUND(AVG(o.total_amount),2)   AS aov
FROM orders o
WHERE o.order_status = 'Delivered'
GROUP BY o.state
ORDER BY revenue DESC;


-- ============================================================
-- MODULE 6: OPERATIONS & FULFILMENT ANALYSIS
-- ============================================================

-- 6.1 Average delivery time by city
SELECT
    city,
    COUNT(*)                                    AS deliveries,
    ROUND(AVG(DATEDIFF(delivery_date, order_date)),1) AS avg_delivery_days,
    MIN(DATEDIFF(delivery_date, order_date))    AS fastest_days,
    MAX(DATEDIFF(delivery_date, order_date))    AS slowest_days
FROM orders
WHERE order_status = 'Delivered'
  AND delivery_date IS NOT NULL
GROUP BY city
ORDER BY avg_delivery_days DESC
LIMIT 20;

-- 6.2 Payment method analysis
SELECT
    payment_method,
    COUNT(*)                     AS orders,
    ROUND(SUM(total_amount),2)   AS revenue,
    ROUND(AVG(total_amount),2)   AS avg_order_value,
    ROUND(COUNT(*)*100.0 / SUM(COUNT(*)) OVER(), 2) AS orders_share_pct
FROM orders
WHERE order_status = 'Delivered'
GROUP BY payment_method
ORDER BY orders DESC;

-- 6.3 Cancellation pattern — by day / hour
SELECT
    DAYNAME(order_date)   AS day_name,
    COUNT(*)              AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancellations,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)*100.0
          / COUNT(*),2)   AS cancel_rate_pct
FROM orders
GROUP BY day_name, DAYOFWEEK(order_date)
ORDER BY DAYOFWEEK(order_date);

-- 6.4 Processing time distribution (order to ship)
SELECT
    CASE
        WHEN DATEDIFF(ship_date, order_date) = 0 THEN 'Same Day'
        WHEN DATEDIFF(ship_date, order_date) = 1 THEN '1 Day'
        WHEN DATEDIFF(ship_date, order_date) = 2 THEN '2 Days'
        WHEN DATEDIFF(ship_date, order_date) <= 5 THEN '3–5 Days'
        ELSE '6+ Days'
    END AS processing_bucket,
    COUNT(*)                         AS orders,
    ROUND(COUNT(*)*100.0/SUM(COUNT(*)) OVER(),2) AS pct
FROM orders
WHERE ship_date IS NOT NULL
GROUP BY processing_bucket
ORDER BY FIELD(processing_bucket,'Same Day','1 Day','2 Days','3–5 Days','6+ Days');


-- ============================================================
-- MODULE 7: RETURNS ANALYSIS
-- ============================================================

-- 7.1 Return rate by category
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)          AS total_orders,
    COUNT(DISTINCT r.return_id)         AS returns,
    ROUND(COUNT(DISTINCT r.return_id)*100.0
          / COUNT(DISTINCT o.order_id),2) AS return_rate_pct,
    ROUND(SUM(r.refund_amount),2)       AS total_refunds
FROM orders o
JOIN products p ON o.product_id = p.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- 7.2 Top return reasons
SELECT
    return_reason,
    COUNT(*)                           AS return_count,
    ROUND(SUM(refund_amount),2)        AS total_refund,
    ROUND(COUNT(*)*100.0 / SUM(COUNT(*)) OVER(),2) AS pct
FROM returns
GROUP BY return_reason
ORDER BY return_count DESC;

-- 7.3 Customers with highest returns (potential fraud/abuse detection)
SELECT
    r.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(r.return_id)           AS total_returns,
    ROUND(SUM(r.refund_amount),2) AS total_refunded,
    ROUND(AVG(r.refund_amount),2) AS avg_refund
FROM returns r
JOIN customers c ON r.customer_id = c.customer_id
GROUP BY r.customer_id, c.customer_name, c.customer_segment
HAVING COUNT(r.return_id) >= 3
ORDER BY total_returns DESC;

-- 7.4 Return trend by month
SELECT
    DATE_FORMAT(return_date, '%Y-%m') AS yr_month,
    COUNT(return_id)                   AS returns,
    ROUND(SUM(refund_amount),2)        AS refund_amount
FROM returns
GROUP BY yr_month
ORDER BY yr_month;


-- ============================================================
-- MODULE 8: ADVANCED ANALYTICS — WINDOW FUNCTIONS & CTEs
-- ============================================================

-- 8.1 Running revenue total
SELECT
    DATE_FORMAT(order_date,'%Y-%m') AS yr_month,
    ROUND(SUM(total_amount),2) AS monthly_revenue,
    ROUND(SUM(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(order_date,'%Y-%m')),2) AS running_total
FROM orders
WHERE order_status = 'Delivered'
GROUP BY yr_month
ORDER BY yr_month;

-- 8.2 Product revenue percentile ranking within category
SELECT
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(o.total_amount),2)  AS revenue,
    RANK()        OVER (PARTITION BY p.category ORDER BY SUM(o.total_amount) DESC) AS rank_in_category,
    PERCENT_RANK() OVER (PARTITION BY p.category ORDER BY SUM(o.total_amount))     AS pct_rank
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY p.category, rank_in_category;

-- 8.3 Month-over-month revenue with 3-month moving average
SELECT
    yr_month,
    revenue,
    ROUND(AVG(revenue) OVER (ORDER BY yr_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS moving_avg_3m
FROM (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS yr_month,
           SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY yr_month
) m
ORDER BY yr_month;

-- 8.4 Customer purchase gap analysis
WITH order_gaps AS (
    SELECT
        customer_id,
        order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
    FROM orders
    WHERE order_status = 'Delivered'
)
SELECT
    CASE
        WHEN DATEDIFF(order_date, prev_order_date) <= 30  THEN '≤ 30 days'
        WHEN DATEDIFF(order_date, prev_order_date) <= 60  THEN '31–60 days'
        WHEN DATEDIFF(order_date, prev_order_date) <= 90  THEN '61–90 days'
        ELSE '90+ days'
    END AS purchase_gap_bucket,
    COUNT(*) AS occurrences
FROM order_gaps
WHERE prev_order_date IS NOT NULL
GROUP BY purchase_gap_bucket
ORDER BY FIELD(purchase_gap_bucket,'≤ 30 days','31–60 days','61–90 days','90+ days');

-- 8.5 Category contribution per state (pivoted)
SELECT
    state,
    ROUND(SUM(CASE WHEN p.category = 'Electronics'       THEN o.total_amount END),0) AS electronics,
    ROUND(SUM(CASE WHEN p.category = 'Fashion'           THEN o.total_amount END),0) AS fashion,
    ROUND(SUM(CASE WHEN p.category = 'Home & Kitchen'    THEN o.total_amount END),0) AS home_kitchen,
    ROUND(SUM(CASE WHEN p.category = 'Books'             THEN o.total_amount END),0) AS books,
    ROUND(SUM(CASE WHEN p.category = 'Beauty & Personal' THEN o.total_amount END),0) AS beauty,
    ROUND(SUM(CASE WHEN p.category = 'Sports & Fitness'  THEN o.total_amount END),0) AS sports,
    ROUND(SUM(o.total_amount),0)                                                       AS total
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY state
ORDER BY total DESC;

-- 8.6 YoY growth per category
SELECT
    p.category,
    SUM(CASE WHEN YEAR(o.order_date) = 2022 THEN o.total_amount ELSE 0 END) AS revenue_2022,
    SUM(CASE WHEN YEAR(o.order_date) = 2023 THEN o.total_amount ELSE 0 END) AS revenue_2023,
    ROUND((SUM(CASE WHEN YEAR(o.order_date) = 2023 THEN o.total_amount ELSE 0 END)
           - SUM(CASE WHEN YEAR(o.order_date) = 2022 THEN o.total_amount ELSE 0 END))
          / NULLIF(SUM(CASE WHEN YEAR(o.order_date) = 2022 THEN o.total_amount ELSE 0 END),0)*100,2)
          AS yoy_growth_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY yoy_growth_pct DESC;


-- ============================================================
-- MODULE 9: BUSINESS INSIGHTS VIEWS (Reusable)
-- ============================================================

-- View 1: Full order enriched view
CREATE OR REPLACE VIEW vw_orders_enriched AS
SELECT
    o.*,
    c.customer_name, c.customer_segment, c.age_group, c.gender,
    p.product_name,  p.category,         p.sub_category, p.brand,
    p.cost_price,
    ROUND(o.unit_price - p.cost_price, 2)                      AS unit_gross_margin,
    ROUND((o.unit_price - p.cost_price)/o.unit_price * 100, 2) AS margin_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products  p ON o.product_id  = p.product_id;

-- View 2: Monthly KPI summary
CREATE OR REPLACE VIEW vw_monthly_kpi AS
SELECT
    DATE_FORMAT(order_date,'%Y-%m')   AS yr_month,
    COUNT(DISTINCT order_id)           AS total_orders,
    COUNT(DISTINCT customer_id)        AS unique_buyers,
    SUM(total_amount)                  AS revenue,
    AVG(total_amount)                  AS aov,
    SUM(quantity)                      AS units_sold,
    SUM(CASE WHEN order_status='Cancelled' THEN 1 ELSE 0 END) AS cancellations,
    SUM(CASE WHEN order_status='Returned'  THEN 1 ELSE 0 END) AS returns
FROM orders
GROUP BY yr_month;

-- View 3: Customer 360 summary
CREATE OR REPLACE VIEW vw_customer_360 AS
SELECT
    c.customer_id, c.customer_name, c.customer_segment, c.city, c.state,
    c.age_group, c.gender,
    COUNT(DISTINCT o.order_id)           AS total_orders,
    SUM(o.total_amount)                  AS total_spend,
    AVG(o.total_amount)                  AS avg_order_value,
    MIN(o.order_date)                    AS first_purchase,
    MAX(o.order_date)                    AS last_purchase,
    DATEDIFF('2023-12-31', MAX(o.order_date)) AS days_since_last_purchase,
    COUNT(DISTINCT r.return_id)          AS total_returns
FROM customers c
LEFT JOIN orders  o ON c.customer_id = o.customer_id AND o.order_status = 'Delivered'
LEFT JOIN returns r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.customer_name, c.customer_segment,
         c.city, c.state, c.age_group, c.gender;

-- ============================================================
-- END OF SQL ANALYSIS SCRIPT
-- Total Queries : 35+  |  Modules : 9
-- Techniques    : CTEs, Window Functions, CASE WHEN, JOINs,
--                 PIVOT, Subqueries, Views, Indexes
-- ============================================================
