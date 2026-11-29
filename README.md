# E-Commerce Sales & Customer Analytics

## 1. Project Overview

An end-to-end SQL analytics project focused on analysing e-commerce sales performance, product performance, customer purchasing behaviour, customer segmentation and retention.

The objective was to explore transactional data, identify business trends and convert raw data into actionable insights that can support business decision-making.

## 2. Business Objectives

- Evaluate overall sales and revenue performance.
- Identify top-performing products and categories.
- Understand customer purchasing behaviour.
- Analyse sales across customer demographics and geographical locations.
- Segment customers using RFM analysis.
- Measure customer retention using cohort analysis.
- Identify potential business improvement opportunities.

## 3. Dataset Overview

The project uses three relational datasets:

| Table | Records | Description |
|---|---:|---|
| Sales | 250,000 | Transaction and order information |
| Products | 2,000 | Product details, pricing and discounts |
| Customers | 40,000 | Customer demographics and location |

**Database:** Google BigQuery  
**Dataset:** Ecommerce

## 4. Tools & Technologies

- Google BigQuery
- SQL
- Power BI

## 5. SQL Skills Applied

- Data exploration and data quality checks
- Aggregate functions
- INNER JOIN and LEFT JOIN
- CASE statements
- Subqueries and Common Table Expressions (CTEs)
- Window functions
- Date and time functions
- Customer segmentation using NTILE()
- RFM analysis
- Cohort retention analysis
- Views using CREATE OR REPLACE VIEW

## 6. Data Quality & Validation

Performed data quality checks to assess the reliability of the datasets.

- Checked total records and column structures.
- Identified NULL values and evaluated their meaning.
- Checked duplicate records and unique identifiers.
- Validated relationships between Sales, Products and Customers.
- Checked pricing calculations and transaction values.
- Investigated unusual discount and negative transaction values.
- Validated customer age groups and product attributes.

## 7. Key Business Performance Metrics

| Metric | Result |
|---|---:|
| Total Delivered Revenue | ₹474.16 Crore |
| Delivered Orders | 200,139 |
| Average Order Value | ₹23,691.37 |
| Units Sold | 249,834 |
| Unique Purchasing Customers | 39,726 |
| Repeat Customers | 38,406 |
| Repeat Purchase Rate | 96.68% |

*Revenue metrics include delivered orders only.*

## 8. Business Insights & Findings

### 8.1 Revenue Concentration in Electronics

- Electronics generated ₹344.33 crore.
- Electronics contributed approximately 72.62% of total delivered revenue.
- Home was the second-highest revenue-generating category at ₹57.33 crore.

**Business Insight:** Revenue is heavily concentrated in Electronics. The business should monitor its dependence on this category while exploring opportunities to grow other categories.

### 8.2 Order Volume vs Revenue

- Electronics generated 53,576 delivered orders.
- Fashion generated 39,842 delivered orders.
- Electronics revenue was ₹344.33 crore, compared with Fashion revenue of ₹26.66 crore.

**Business Insight:** High order volume does not necessarily translate into high revenue. Category performance should be evaluated using both order volume and average order value.

### 8.3 Customer Segmentation Using RFM Analysis

Customers were segmented using Recency, Frequency and Monetary values.

| Customer Segment | Customers |
|---|---:|
| Regular | 8,271 |
| At Risk | 6,992 |
| Loyal | 6,796 |
| Lost | 5,501 |
| Champions | 5,174 |
| Potential Loyalists | 4,989 |
| Recent | 2,003 |
| **Total** | **39,726** |

- At Risk and Lost customers together accounted for 12,493 customers.
- This represents approximately 31.45% of the RFM customer base.

**Business Insight:** A significant portion of purchasing customers falls into At Risk or Lost segments. Targeted re-engagement campaigns could be tested to encourage repeat purchases.

### 8.4 Repeat Purchase Behaviour

- Unique purchasing customers: 39,726.
- Repeat customers: 38,406.
- Repeat purchase rate: 96.68%.

**Business Insight:** Most purchasing customers placed more than one delivered order. This indicates high repeat purchasing within the dataset. The unusually high rate should be interpreted cautiously and verified against real business data before making broader loyalty claims.

### 8.5 Customer Age Group Analysis

- Customers aged 26–35 generated the highest revenue of ₹205.26 crore.
- Customers aged 18–25 generated ₹118.99 crore.
- Customers aged 36–45 generated ₹116.42 crore.
- The 26–35 age group had an average order value of ₹29,181.92.

**Business Insight:** Customers aged 26–35 are the largest revenue contributors. The business could evaluate targeted marketing strategies for this group and investigate lower average order values among older age groups.

### 8.6 Payment Mode Analysis

| Payment Mode | Revenue | Average Order Value |
|---|---:|---:|
| UPI | ₹253.92 Cr | ₹24,688.87 |
| COD | ₹147.51 Cr | ₹22,459.25 |
| Debit Card | ₹50.37 Cr | ₹21,781.38 |
| Credit Card | ₹22.36 Cr | ₹26,341.72 |

**Business Insight:** UPI is the largest payment channel by revenue, while Credit Card has the highest average order value. Payment preferences and suitable payment-based promotions could be investigated.

### 8.7 Cohort Retention Analysis

Customers were grouped according to their first delivered-order month.

For the June 2024 cohort:

- Initial cohort size: 7,225 customers.
- Month 1 active customers: 1,337.
- Month 1 retention: 18.51%.
- Month 12 retention: 17.58%.
- Month 24 retention: 18.35%.

**Business Insight:** Monthly purchasing activity after the initial purchase is substantially lower than the original cohort size. Customers can return after skipping months, so this analysis measures monthly activity rather than continuous retention.

### 8.8 Geographical Sales Analysis

Top revenue-generating states:

| State | Revenue |
|---|---:|
| Uttar Pradesh | ₹61.87 Cr |
| Rajasthan | ₹60.47 Cr |
| Haryana | ₹59.77 Cr |
| Maharashtra | ₹48.48 Cr |
| Punjab | ₹47.68 Cr |

**Business Insight:** Uttar Pradesh, Rajasthan and Haryana are the leading revenue contributors. The business could investigate customer volume, purchase frequency and order value to understand the differences in regional performance.

## 9. Business Recommendations

Based on the analysis:

1. **Category Diversification:** Monitor Electronics revenue concentration and identify opportunities to grow other categories.
2. **Customer Retention:** Develop targeted re-engagement campaigns for At Risk and Lost customer segments.
3. **Customer Targeting:** Evaluate marketing strategies for the 26–35 age group, which contributes the highest revenue.
4. **Payment Strategy:** Investigate payment preferences and test suitable promotions across payment methods.
5. **Retention Monitoring:** Track cohort activity over time to identify changes in repeat purchasing behaviour.
6. **Regional Strategy:** Investigate the factors contributing to higher revenue in the leading states.

## 10. Project Deliverables

- `Ecommerce_Analysis.sql` — SQL queries covering data exploration, quality checks, business analysis and customer analytics.
- `RFM_Analysis` — BigQuery view containing customer RFM scores and segments.
- `Customer_Cohort_Retention` — BigQuery view containing monthly cohort activity and retention rates.
- Power BI Dashboard — Visual representation of sales performance and customer analytics.

## 11. Conclusion

This project demonstrates practical SQL skills applied to a large e-commerce dataset, covering data exploration, data quality assessment, business performance analysis, customer segmentation and cohort retention.

It highlights the ability to transform transactional data into meaningful business findings and recommendations to support data-driven decision-making.

---

**Project Type:** Data Analytics  
**Domain:** E-Commerce  
**Primary Tool:** Google BigQuery  
**Visualization Tool:** Power BI