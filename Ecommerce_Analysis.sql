
-- ============================================================
-- E-COMMERCE SALES AND CUSTOMER ANALYSIS
-- Platform: Google BigQuery
-- Dataset: Ecommerce
--
-- Source tables:
--   Ecommerce.Sales
--   Ecommerce.products
--   Ecommerce.customers
--
-- Analysis views:
--   Ecommerce.RFM_Analysis
--   Ecommerce.Customer_Cohort_Retention
--
-- NOTE:
-- This is a portfolio-ready compilation reconstructed from
-- the project schema and validated findings.
--
-- SELECT queries are read-only.
-- CREATE OR REPLACE VIEW statements replace only the two
-- named analysis views. Source tables are not modified.
-- ============================================================


-- ============================================================
-- 1. DATA EXPLORATION
-- ============================================================

-- 1.1 Row counts
SELECT 'Sales' AS table_name, COUNT(*) AS row_count
FROM `bank-analysis-512015.Ecommerce.Sales`

UNION ALL

SELECT 'products', COUNT(*)
FROM `bank-analysis-512015.Ecommerce.products`

UNION ALL

SELECT 'customers', COUNT(*)
FROM `bank-analysis-512015.Ecommerce.customers`;


-- 1.2 Inspect sample records
SELECT *
FROM `bank-analysis-512015.Ecommerce.Sales`
LIMIT 10;

SELECT *
FROM `bank-analysis-512015.Ecommerce.products`
LIMIT 10;

SELECT *
FROM `bank-analysis-512015.Ecommerce.customers`
LIMIT 10;


-- 1.3 Order status distribution
SELECT
    Order_Status,
    COUNT(DISTINCT Order_ID) AS orders
FROM `bank-analysis-512015.Ecommerce.Sales`
GROUP BY Order_Status
ORDER BY orders DESC;


-- 1.4 Payment mode distribution
SELECT
    Payment_Mode,
    COUNT(DISTINCT Order_ID) AS orders
FROM `bank-analysis-512015.Ecommerce.Sales`
GROUP BY Payment_Mode
ORDER BY orders DESC;


-- ============================================================
-- 2. DATA QUALITY AND VALIDATION
-- ============================================================

-- 2.1 NULL checks for key Sales columns
SELECT
    COUNTIF(Order_ID IS NULL) AS null_order_id,
    COUNTIF(Customer_ID IS NULL) AS null_customer_id,
    COUNTIF(Product_ID IS NULL) AS null_product_id,
    COUNTIF(Order_Date IS NULL) AS null_order_date,
    COUNTIF(Quantity IS NULL) AS null_quantity,
    COUNTIF(Unit_Price IS NULL) AS null_unit_price,
    COUNTIF(Total_Amount IS NULL) AS null_total_amount,
    COUNTIF(Coupon_Code IS NULL) AS null_coupon_code,
    COUNTIF(Rating IS NULL) AS null_rating,
    COUNTIF(Review_Text IS NULL) AS null_review_text
FROM `bank-analysis-512015.Ecommerce.Sales`;


-- 2.2 Duplicate Order_IDs
SELECT
    Order_ID,
    COUNT(*) AS record_count
FROM `bank-analysis-512015.Ecommerce.Sales`
GROUP BY Order_ID
HAVING COUNT(*) > 1;


-- 2.3 Duplicate Product_IDs
SELECT
    Product_ID,
    COUNT(*) AS record_count
FROM `bank-analysis-512015.Ecommerce.products`
GROUP BY Product_ID
HAVING COUNT(*) > 1;


-- 2.4 Duplicate Customer_IDs
SELECT
    Customer_ID,
    COUNT(*) AS record_count
FROM `bank-analysis-512015.Ecommerce.customers`
GROUP BY Customer_ID
HAVING COUNT(*) > 1;


-- 2.5 Invalid quantity or negative unit price
SELECT *
FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Quantity <= 0
   OR Unit_Price < 0;


-- 2.6 Negative final amounts
-- Investigate these records; do not silently delete them.
SELECT *
FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Total_Amount < 0;


-- 2.7 Verify Order_Value = Quantity * Unit_Price
SELECT
    COUNT(*) AS mismatch_count
FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE ABS(Order_Value - (Quantity * Unit_Price)) > 0.01;


-- 2.8 Referential integrity: Sales to products
SELECT
    COUNT(*) AS unmatched_product_rows
FROM `bank-analysis-512015.Ecommerce.Sales` s
LEFT JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID
WHERE p.Product_ID IS NULL;


-- 2.9 Referential integrity: Sales to customers
SELECT
    COUNT(*) AS unmatched_customer_rows
FROM `bank-analysis-512015.Ecommerce.Sales` s
LEFT JOIN `bank-analysis-512015.Ecommerce.customers` c
    ON s.Customer_ID = c.Customer_ID
WHERE c.Customer_ID IS NULL;


-- 2.10 Verify Sales.Unit_Price against products.Selling_Price
SELECT
    COUNT(*) AS price_mismatch_count
FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID
WHERE ABS(s.Unit_Price - p.Selling_Price) > 0.01;


-- 2.11 Coupon discounts greater than order value
SELECT
    Coupon_Code,
    COUNT(*) AS affected_rows
FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Coupon_Discount > Order_Value
GROUP BY Coupon_Code
ORDER BY affected_rows DESC;


-- ============================================================
-- 3. CORE BUSINESS KPIs
-- Revenue is based on Delivered orders only.
-- ============================================================

-- 3.1 Executive KPIs
SELECT
    SUM(Total_Amount) AS total_revenue,
    COUNT(DISTINCT Order_ID) AS delivered_orders,
    SUM(Quantity) AS total_units_sold,

    SAFE_DIVIDE(
        SUM(Total_Amount),
        COUNT(DISTINCT Order_ID)
    ) AS average_order_value,

    COUNT(DISTINCT Customer_ID) AS unique_customers,
    AVG(Rating) AS average_rating

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered';


-- 3.2 Delivery success rate across all orders
SELECT
    COUNT(DISTINCT IF(
        Order_Status = 'Delivered',
        Order_ID,
        NULL
    )) AS delivered_orders,

    COUNT(DISTINCT Order_ID) AS all_orders,

    SAFE_DIVIDE(
        COUNT(DISTINCT IF(
            Order_Status = 'Delivered',
            Order_ID,
            NULL
        )),
        COUNT(DISTINCT Order_ID)
    ) AS delivery_success_rate

FROM `bank-analysis-512015.Ecommerce.Sales`;


-- 3.3 Order status distribution and share
WITH status_counts AS (
    SELECT
        Order_Status,
        COUNT(DISTINCT Order_ID) AS orders
    FROM `bank-analysis-512015.Ecommerce.Sales`
    GROUP BY Order_Status
)

SELECT
    Order_Status,
    orders,
    SAFE_DIVIDE(
        orders,
        SUM(orders) OVER ()
    ) AS order_share

FROM status_counts
ORDER BY orders DESC;


-- ============================================================
-- 4. TIME-BASED ANALYSIS
-- ============================================================

-- 4.1 Monthly delivered revenue and order volume
SELECT
    DATE_TRUNC(Order_Date, MONTH) AS order_month,
    SUM(Total_Amount) AS monthly_revenue,
    COUNT(DISTINCT Order_ID) AS delivered_orders

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered'
GROUP BY order_month
ORDER BY order_month;


-- 4.2 Month-over-month revenue growth
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC(Order_Date, MONTH) AS order_month,
        SUM(Total_Amount) AS revenue

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
    GROUP BY order_month
),

with_previous AS (
    SELECT
        order_month,
        revenue,

        LAG(revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue

    FROM monthly_revenue
)

SELECT
    order_month,
    revenue,
    previous_month_revenue,

    SAFE_DIVIDE(
        revenue - previous_month_revenue,
        previous_month_revenue
    ) AS mom_growth

FROM with_previous
ORDER BY order_month;


-- ============================================================
-- 5. PRODUCT AND CATEGORY ANALYSIS
-- ============================================================

-- 5.1 Revenue, orders, units and AOV by category
SELECT
    p.Category,
    SUM(s.Total_Amount) AS revenue,
    COUNT(DISTINCT s.Order_ID) AS delivered_orders,
    SUM(s.Quantity) AS units_sold,

    SAFE_DIVIDE(
        SUM(s.Total_Amount),
        COUNT(DISTINCT s.Order_ID)
    ) AS average_order_value

FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID

WHERE s.Order_Status = 'Delivered'
GROUP BY p.Category
ORDER BY revenue DESC;


-- 5.2 Top 10 products by revenue
SELECT
    s.Product_ID,
    p.Product_Name,
    p.Category,
    SUM(s.Total_Amount) AS revenue,
    SUM(s.Quantity) AS units_sold

FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID

WHERE s.Order_Status = 'Delivered'
GROUP BY
    s.Product_ID,
    p.Product_Name,
    p.Category

ORDER BY revenue DESC
LIMIT 10;


-- 5.3 Top 10 products by units sold
SELECT
    s.Product_ID,
    p.Product_Name,
    p.Category,
    SUM(s.Quantity) AS units_sold,
    SUM(s.Total_Amount) AS revenue

FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID

WHERE s.Order_Status = 'Delivered'
GROUP BY
    s.Product_ID,
    p.Product_Name,
    p.Category

ORDER BY units_sold DESC
LIMIT 10;


-- 5.4 Revenue by product discount band
SELECT
    CASE
        WHEN p.Discount_Percent >= 0
             AND p.Discount_Percent <= 10
            THEN '0-10%'

        WHEN p.Discount_Percent > 10
             AND p.Discount_Percent <= 20
            THEN '10-20%'

        WHEN p.Discount_Percent > 20
             AND p.Discount_Percent <= 30
            THEN '20-30%'

        WHEN p.Discount_Percent > 30
             AND p.Discount_Percent <= 40
            THEN '30-40%'

        WHEN p.Discount_Percent > 40
             AND p.Discount_Percent <= 50
            THEN '40-50%'

        ELSE 'Other'
    END AS discount_band,

    COUNT(DISTINCT p.Product_ID) AS products,
    SUM(s.Quantity) AS units_sold,
    SUM(s.Total_Amount) AS revenue

FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.products` p
    ON s.Product_ID = p.Product_ID

WHERE s.Order_Status = 'Delivered'
GROUP BY discount_band

ORDER BY
    CASE discount_band
        WHEN '0-10%' THEN 1
        WHEN '10-20%' THEN 2
        WHEN '20-30%' THEN 3
        WHEN '30-40%' THEN 4
        WHEN '40-50%' THEN 5
        ELSE 6
    END;


-- ============================================================
-- 6. CUSTOMER AND GEOGRAPHIC ANALYSIS
-- ============================================================

-- 6.1 Revenue and AOV by age group
SELECT
    Customer_Age_Group,
    COUNT(DISTINCT Customer_ID) AS customers,
    COUNT(DISTINCT Order_ID) AS delivered_orders,
    SUM(Total_Amount) AS revenue,

    SAFE_DIVIDE(
        SUM(Total_Amount),
        COUNT(DISTINCT Order_ID)
    ) AS average_order_value

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered'
GROUP BY Customer_Age_Group
ORDER BY revenue DESC;


-- 6.2 Revenue by gender
-- Gender is taken from the customer master table.
SELECT
    c.Gender,
    COUNT(DISTINCT s.Customer_ID) AS customers,
    COUNT(DISTINCT s.Order_ID) AS delivered_orders,
    SUM(s.Total_Amount) AS revenue,

    SAFE_DIVIDE(
        SUM(s.Total_Amount),
        COUNT(DISTINCT s.Order_ID)
    ) AS average_order_value

FROM `bank-analysis-512015.Ecommerce.Sales` s
JOIN `bank-analysis-512015.Ecommerce.customers` c
    ON s.Customer_ID = c.Customer_ID

WHERE s.Order_Status = 'Delivered'
GROUP BY c.Gender
ORDER BY revenue DESC;


-- 6.3 Top 10 states by revenue
SELECT
    State,
    COUNT(DISTINCT Customer_ID) AS customers,
    COUNT(DISTINCT Order_ID) AS delivered_orders,
    SUM(Total_Amount) AS revenue

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered'
GROUP BY State
ORDER BY revenue DESC
LIMIT 10;


-- 6.4 Top 10 cities by revenue
SELECT
    City,
    COUNT(DISTINCT Customer_ID) AS customers,
    COUNT(DISTINCT Order_ID) AS delivered_orders,
    SUM(Total_Amount) AS revenue

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered'
GROUP BY City
ORDER BY revenue DESC
LIMIT 10;


-- 6.5 Revenue by payment mode
SELECT
    Payment_Mode,
    COUNT(DISTINCT Order_ID) AS delivered_orders,
    COUNT(DISTINCT Customer_ID) AS customers,
    SUM(Quantity) AS units_sold,
    SUM(Total_Amount) AS revenue,

    SAFE_DIVIDE(
        SUM(Total_Amount),
        COUNT(DISTINCT Order_ID)
    ) AS average_order_value

FROM `bank-analysis-512015.Ecommerce.Sales`
WHERE Order_Status = 'Delivered'
GROUP BY Payment_Mode
ORDER BY revenue DESC;


-- ============================================================
-- 7. REPEAT CUSTOMER ANALYSIS
-- ============================================================

-- 7.1 One-time customers, repeat customers and repeat purchase rate
WITH customer_orders AS (
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS delivered_order_count

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
    GROUP BY Customer_ID
)

SELECT
    COUNT(*) AS unique_customers,

    COUNTIF(
        delivered_order_count > 1
    ) AS repeat_customers,

    COUNTIF(
        delivered_order_count = 1
    ) AS one_time_customers,

    SAFE_DIVIDE(
        COUNTIF(delivered_order_count > 1),
        COUNT(*)
    ) AS repeat_purchase_rate

FROM customer_orders;


-- 7.2 Monthly repeat activity rate
-- Measures customers with multiple delivered orders
-- in the same month. This is not cohort retention.
WITH monthly_customer_orders AS (
    SELECT
        DATE_TRUNC(Order_Date, MONTH) AS order_month,
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS order_count

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
    GROUP BY order_month, Customer_ID
)

SELECT
    order_month,
    COUNT(*) AS active_customers,

    COUNTIF(
        order_count > 1
    ) AS customers_with_multiple_orders,

    SAFE_DIVIDE(
        COUNTIF(order_count > 1),
        COUNT(*)
    ) AS monthly_repeat_activity_rate

FROM monthly_customer_orders
GROUP BY order_month
ORDER BY order_month;


-- ============================================================
-- 8. CUSTOMER COHORT RETENTION VIEW
--
-- Retention rate =
-- Active customers at a monthly offset / Original cohort size.
--
-- Month 0 should equal 100%.
-- ============================================================

CREATE OR REPLACE VIEW
`bank-analysis-512015.Ecommerce.Customer_Cohort_Retention` AS

WITH first_purchase AS (
    SELECT
        Customer_ID,
        DATE_TRUNC(
            MIN(Order_Date),
            MONTH
        ) AS Cohort_Month

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
    GROUP BY Customer_ID
),

monthly_activity AS (
    SELECT DISTINCT
        Customer_ID,
        DATE_TRUNC(
            Order_Date,
            MONTH
        ) AS Activity_Month

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
),

cohort_activity AS (
    SELECT
        f.Cohort_Month,

        DATE_DIFF(
            m.Activity_Month,
            f.Cohort_Month,
            MONTH
        ) AS Months_Since_First_Purchase,

        m.Customer_ID

    FROM first_purchase f
    JOIN monthly_activity m
        ON f.Customer_ID = m.Customer_ID

    WHERE m.Activity_Month >= f.Cohort_Month
),

retention_counts AS (
    SELECT
        Cohort_Month,
        Months_Since_First_Purchase,
        COUNT(DISTINCT Customer_ID) AS Customers

    FROM cohort_activity
    GROUP BY
        Cohort_Month,
        Months_Since_First_Purchase
),

cohort_sizes AS (
    SELECT
        Cohort_Month,
        COUNT(DISTINCT Customer_ID) AS Cohort_Size

    FROM first_purchase
    GROUP BY Cohort_Month
)

SELECT
    r.Cohort_Month,
    r.Months_Since_First_Purchase,
    r.Customers,
    c.Cohort_Size,

    SAFE_DIVIDE(
        r.Customers,
        c.Cohort_Size
    ) AS Retention_Rate

FROM retention_counts r
JOIN cohort_sizes c
    USING (Cohort_Month);


-- 8.1 Preview cohort retention
SELECT *
FROM `bank-analysis-512015.Ecommerce.Customer_Cohort_Retention`
ORDER BY
    Cohort_Month,
    Months_Since_First_Purchase;


-- ============================================================
-- 9. RFM CUSTOMER SEGMENTATION VIEW
--
-- Recency is measured against the latest delivered Order_Date
-- in the dataset, not the current calendar date.
--
-- R = Recency score: 5 means most recent.
-- F = Frequency score: 5 means highest frequency.
-- M = Monetary score: 5 means highest spending.
--
-- Customer_ID is used as a tie-breaker for repeatability.
-- ============================================================

CREATE OR REPLACE VIEW
`bank-analysis-512015.Ecommerce.RFM_Analysis` AS

WITH customer_metrics AS (
    SELECT
        Customer_ID,

        DATE_DIFF(
            (
                SELECT MAX(Order_Date)
                FROM `bank-analysis-512015.Ecommerce.Sales`
                WHERE Order_Status = 'Delivered'
            ),
            MAX(Order_Date),
            DAY
        ) AS Recency,

        COUNT(DISTINCT Order_ID) AS Frequency,
        SUM(Total_Amount) AS Monetary

    FROM `bank-analysis-512015.Ecommerce.Sales`
    WHERE Order_Status = 'Delivered'
    GROUP BY Customer_ID
),

scored AS (
    SELECT
        Customer_ID,
        Recency,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency DESC, Customer_ID
        ) AS R_Score,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, Customer_ID
        ) AS F_Score,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, Customer_ID
        ) AS M_Score

    FROM customer_metrics
),

segmented AS (
    SELECT
        *,

        CONCAT(
            CAST(R_Score AS STRING),
            CAST(F_Score AS STRING),
            CAST(M_Score AS STRING)
        ) AS RFM_Score,

        CASE
            WHEN R_Score >= 4
                 AND F_Score >= 4
                 AND M_Score >= 4
                THEN 'Champions'

            WHEN R_Score >= 3
                 AND F_Score >= 4
                THEN 'Loyal'

            WHEN R_Score = 5
                 AND F_Score <= 2
                THEN 'Recent'

            WHEN R_Score >= 3
                 AND F_Score <= 2
                THEN 'Potential Loyalists'

            WHEN R_Score <= 2
                 AND F_Score >= 3
                THEN 'At Risk'

            WHEN R_Score = 1
                 AND F_Score <= 2
                THEN 'Lost'

            ELSE 'Regular'
        END AS Customer_Segment

    FROM scored
)

SELECT *
FROM segmented;


-- 9.1 RFM segment distribution
SELECT
    Customer_Segment,
    COUNT(*) AS customers,

    SAFE_DIVIDE(
        COUNT(*),
        SUM(COUNT(*)) OVER ()
    ) AS customer_share

FROM `bank-analysis-512015.Ecommerce.RFM_Analysis`
GROUP BY Customer_Segment
ORDER BY customers DESC;


-- 9.2 RFM segment profile
SELECT
    Customer_Segment,
    COUNT(*) AS customers,
    AVG(Recency) AS average_recency_days,
    AVG(Frequency) AS average_frequency,
    AVG(Monetary) AS average_monetary_value

FROM `bank-analysis-512015.Ecommerce.RFM_Analysis`
GROUP BY Customer_Segment
ORDER BY customers DESC;


-- ============================================================
-- 10. INTERPRETATION NOTES AND LIMITATIONS
-- ============================================================

-- Reference results previously validated:
--
-- Total delivered revenue:       INR 474.16 crore
-- Delivered orders:              200,139
-- Units sold:                    249,834
-- Average order value:           INR 23,691.37
-- Unique delivered customers:    39,726
-- Average rating:                4.40
-- Delivered share of all orders: 80.06%
-- Electronics revenue share:     72.62%
--
-- Data quality and interpretation notes:
--
-- 1. Coupon_Code NULLs likely indicate no coupon was used.
--
-- 2. Rating and Review_Text NULLs occur together and likely
--    indicate that no review was submitted. Do not replace
--    these NULLs with zero.
--
-- 3. A small number of Total_Amount values are negative.
--    Investigate the records before making corrections.
--
-- 4. Some coupon discounts exceed Order_Value. Confirm the
--    applicable business rules before changing these records.
--
-- 5. Delivery_Date is present on some non-delivered statuses.
--    Interpret delivery-duration analysis cautiously.
--
-- 6. Product cost is unavailable. Profit and profit margin
--    cannot be calculated reliably from this dataset.
--
-- 7. Cohort retention represents monthly active customers
--    divided by original cohort size. It is not cumulative
--    retention.
--
-- 8. RFM segment names depend on the scoring method and
--    CASE statement thresholds.
--
-- 9. Repeat purchase rate is unusually high. Avoid making
--    strong claims about customer loyalty, particularly if
--    the dataset is synthetic.
--
-- 10. RFM tie-breakers make bucket assignment repeatable.
--     Customers with tied values may still be split across
--     adjacent NTILE buckets.
--
-- ============================================================
-- END OF FILE
-- ============================================================
