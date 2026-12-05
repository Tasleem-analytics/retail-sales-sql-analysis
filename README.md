# 🛒 Retail Sales Analysis Using SQL

An end-to-end analysis of about 100,000 e-commerce orders (2016 to 2018) using **MySQL, Excel and Power BI**. This project explores where revenue comes from, how sales grew, and how delivery delays relate to customer reviews.

![Dashboard](images/dashboard.png)

## 🎯 Business Problem

The marketplace has thousands of orders but no clear view of:
- Which categories and regions drive revenue.
- Whether sales are growing.
- How delivery delays relate to customer reviews.

## 📊 Dataset

- **Source:** Brazilian E-Commerce Public Dataset by Olist (Kaggle).
- **Data:** 8 related tables, about 99,000 orders from 2016 to 2018.
- **Licence:** CC BY-NC-SA 4.0.
- **Dataset link:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The raw files are not included in this repo.

## 🛠️ Tools & Technologies

- **MySQL 8:** CTEs, window functions, views.
- **Excel:** Summary workbook.
- **Power BI:** Interactive dashboard.

## 🔍 Approach

1. 📝 Wrote the business requirements and KPI definitions.
2. 🗂️ Studied each table's grain and how the tables connect.
3. 🛢️ Loaded the 8 tables and checked row counts against the source files.
4. 🧹 Checked data quality (see below).
5. 💻 Built two clean views, then answered 8 business questions with SQL.
6. 📈 Built an Excel summary and a Power BI dashboard.

## 💡 Key Findings

- 💰 **Revenue:** 13.22M from 96,478 delivered orders. Average order value is 137.04.
- 📈 **Sales Growth:** Sales grew strongly in 2017 and then levelled off. Jan to Aug revenue rose from 2.99M in 2017 to 7.22M in 2018. The peak month was Nov 2017.
- 🌎 **Regional Performance:** Sao Paulo state accounts for 38.3% of revenue. SP, RJ and MG together account for 63.3%.
- 🛍️ **Category Performance:** No category dominates. The top category (health_beauty) holds 9.3% of revenue, and the top 10 hold 62.4%.
- 🚚 **Delivery & Reviews:** Review scores fall as delivery gets later: 4.29 on time, 3.59 for 1 to 3 days late, 2.10 for 4 to 7 days late, 1.70 for 8+ days late. This is an association, not proof of cause.
- 💳 **Payment & Customer Behaviour:** Credit card is 78.5% of payment value, and only 3.0% of customers ordered more than once.

## 🧹 Data Quality Decisions

- Revenue is SUM(price) on delivered orders. Freight is reported separately.
- `customer_id` is created per order, so customers are counted with `customer_unique_id` (99,441 IDs, 96,096 real customers).
- Monthly trends use Jan 2017 to Aug 2018, because the months outside it are sparse or partial.
- 775 orders have no items (none delivered), 8 delivered orders have no delivery date, and 610 products have no category (labelled unknown).
- Payments match items plus freight within 0.02% for delivered orders.

📄 Full details: `docs/cleaning_notes.md`

## ⚠️ Limitations

- No cost data, so no profit analysis.
- The data covers 2016 to 2018 only.
- Findings show association, not cause.


```

