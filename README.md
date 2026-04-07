# SQL Portfolio – E-Commerce Analysis

A collection of SQL queries I wrote to practice working with relational data. Built around a fake e-commerce dataset with customers, orders, and products.

## What's in here

- **Customer LTV** – segments customers by how much they've spent using CTEs and a left join to catch people who never ordered
- **Cohort Retention** – groups customers by the month they first ordered and tracks how many came back each month after
- **Product Rankings** – ranks products by revenue within each category and calculates profit margin
- **Running Totals** – computes cumulative revenue and a 7-day rolling average using window functions

## Schema

5 tables: `customers`, `orders`, `order_items`, `products`, `categories`

Run `schema/create_tables.sql` to set everything up locally.

## How to run

```bash
mysql -u root -p your_db < schema/create_tables.sql
mysql -u root -p your_db < queries/01_customer_ltv.sql
```

## Tools
MySQL 8 / PostgreSQL 14
