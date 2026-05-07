# 📊 India E-Commerce Analytics Project (Multi-Category)
 
## 🔹 Project Overview
 
This project analyzes a multi-category Indian e-commerce platform (inspired by Flipkart / Amazon India) to extract meaningful business insights related to revenue performance, customer behavior, product trends, and operational efficiency.
 
The goal is to understand sales distribution, customer segmentation, return patterns, and key business KPIs that support data-driven decision-making across categories like Electronics, Fashion, Home & Kitchen, Books, Beauty, Sports, Grocery, and Toys.
 
---
 
## 🔹 Dataset Information
 
- **Source:** Synthetically generated dataset (mirrors real Indian e-commerce transaction structure)
- **Total Orders:** 25,000 transactions (FY 2022 – 2023)
- **Total Customers:** 2,000 unique customers
- **Total Products:** 480 SKUs across 8 categories
- **Total Returns:** 1,308 return records
- **Key Fields:** Order ID, Customer ID, Product ID, Order Date, Order Status, Category, Brand, City, State, Payment Method, Channel, Total Amount, Return Reason
---
 
## 🔹 Tools & Technologies Used
 
- **Excel** → Data Cleaning, Power Query, Pivot Tables, KPI Dashboard & Charts
- **SQL (MySQL)** → Data Analysis (CTEs, Window Functions, JOINs, GROUP BY, CASE WHEN, Views)
- **Power BI** → Interactive Dashboard, DAX Measures & Data Visualization
---
 
## 🔹 Key KPIs
 
- **Net Revenue:** ₹85.88 Crore
- **Total Orders:** 25,000
- **Delivered Orders:** 17,500+ (70%)
- **Average Order Value (AOV):** ₹49,006
- **Unique Customers:** 2,000
- **Return Rate:** 5.2%
- **Cancellation Rate:** 9.7%
- **Top Category:** Electronics
---
 
## 🔹 Key Analysis Performed
 
### 1. Revenue & Sales Analysis
- Calculated monthly, quarterly, and yearly revenue trends using SQL and Excel
- Identified Q4 (Oct–Dec) as peak revenue quarter driven by Diwali and New Year sales
- Computed Month-over-Month (MoM) and Year-over-Year (YoY) growth rates
- Analysed revenue split by order channel: Mobile App, Website, Mobile Web
### 2. Customer Analytics & RFM Segmentation
- Applied RFM (Recency, Frequency, Monetary) scoring using SQL NTILE window functions
- Segmented 2,000 customers into: Champions, Loyal Customers, Potential Loyalists, At Risk
- Calculated Customer Lifetime Value (CLTV) by segment
- Identified top 10 revenue-generating cities and states across India
### 3. Product & Category Intelligence
- Ranked all 8 categories and 480 products by revenue, units sold, and gross margin
- Identified top 20 products and top 15 brands by revenue
- Calculated gross margin % per category (Electronics and Beauty highest)
- Flagged slow-moving products with high stock and low sales for inventory action
### 4. Operations & Fulfilment Analysis
- Analysed average delivery time by city using DATEDIFF logic in SQL
- Calculated payment method distribution: UPI, Credit Card, COD, EMI, Wallet, Net Banking
- Identified COD orders have 2x higher cancellation rate than prepaid orders
- Measured processing time (order to ship) distribution across time buckets
### 5. Returns & Refund Analysis
- Computed return rate per category and return reason breakdown
- Found "Defective Product" and "Wrong Item Delivered" are top 2 return reasons
- Calculated total refund value and monthly return trends
- Flagged high-return customers for fraud/abuse pattern detection
---
 
## 🔹 Dashboard (Power BI)
 
The interactive 5-page Power BI dashboard includes:
 
- **Page 1 – Executive Overview:** KPI Cards, Monthly Revenue Trend, India Map, Order Status Pie
- **Page 2 – Customer Analytics:** RFM Segment Bars, Segment Donut, Top Cities Bar, Age Group Column
- **Page 3 – Product Intelligence:** Top Products Bar, Gross Margin % by Category, Brand Matrix
- **Page 4 – Operations & Returns:** Delivery Time Chart, Payment Donut, Return Reason Bars
- **Page 5 – Financial Deep-Dive:** YoY Waterfall, Revenue Gauge, Running Total Line, QoQ Matrix
**DAX Measures Used:**
- Total Revenue, Revenue YoY Growth, Revenue MoM Growth
- Revenue MTD / QTD / YTD (Time Intelligence)
- Customer LTV, Repeat Purchase Rate
- Gross Margin %, Return Rate, Cancellation Rate
---
 
## 🔹 Key Insights
 
- Electronics and Fashion together contribute **40%+ of total net revenue**
- **Q4 (Oct–Dec)** is the single highest revenue quarter — Diwali + Dhanteras + New Year effect
- **Mobile App drives 55%+ of all orders** — confirming India's mobile-first shopping behaviour
- **Premium customers (20% of base)** generate a disproportionately high share of total revenue
- **UPI is the most preferred payment method** — highest order share across all cities
- **Return rate of 5.2%** — Fashion (size/fit issues) and Electronics (defects) are top return categories
- **COD cancellation rate is 2x higher** than prepaid — incentivising UPI can reduce order loss
- **Mumbai, Delhi, Bengaluru** are the top 3 revenue cities — Tier-2 cities show faster YoY growth
---
 
## 🔹 Files Included
 
- `orders.csv` → 25,000 order transactions
- `customers.csv` → 2,000 customer records
- `products.csv` → 480 product SKUs
- `returns.csv` → 1,308 return records
- `Ecommerce_Analysis.xlsx` → 7-sheet Excel workbook with KPI Dashboard
- `Ecommerce_SQL_Analysis.sql` → 35+ SQL queries across 9 modules
- `Ecommerce_Dashboard.pbix` → 5-page Power BI interactive report
- `PowerBI_Guide_DAX.txt` → Full DAX measures + Power BI setup guide
- `Ecommerce_Project_Report.pdf` → 11-module detailed project report
---
 
## 🔹 SQL Modules Covered
 
| Module | Topic |
|--------|-------|
| Module 1 | Database Setup & Table Creation |
| Module 2 | Data Quality Checks |
| Module 3 | Revenue & Sales Analysis |
| Module 4 | Category & Product Analysis |
| Module 5 | Customer Analytics & RFM |
| Module 6 | Operations & Fulfilment |
| Module 7 | Returns & Refund Analysis |
| Module 8 | Advanced Analytics (Window Functions) |
| Module 9 | Business Views (Reusable Queries) |
 
---
 
## 🔹 Conclusion
 
This project demonstrates an end-to-end data analysis workflow for a real-world Indian e-commerce business — starting from raw data and data quality checks, through SQL-based analysis and Excel reporting, to an interactive Power BI executive dashboard.
 
It highlights practical skills in SQL (CTEs, Window Functions, Joins, Views), Advanced Excel (Power Query, Pivot Tables, Dynamic Charts), and Power BI (DAX, Star Schema, Time Intelligence) — all applied to a realistic business problem that mirrors how data analysts work at companies like Flipkart and Amazon India.
