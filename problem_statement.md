# Problem Statement: Zomato SQL Analytics Project

## Objective
Design and implement a SQL-based analytics solution for a food delivery platform (similar to Zomato) to answer key business questions about customers, restaurants, orders, and menu items.

## Requirements
- Create normalized dimension and fact tables for:
  - Localities (city, locality)
  - Customers (demographics, gold membership)
  - Restaurants (cuisine, gold partnership)
  - Menu items (category, price)
  - Orders (order details, payment, status)
  - Order items (item-level details)
- Insert sample data for demonstration and testing.
- Build analytical views to:
  - Clean and filter order data
  - Analyze customer spend, order frequency, and discounts
  - Measure menu item popularity and revenue
- Provide test queries to demonstrate insights from the data.

## Business Questions Addressed
1. What is the total spend and average basket value for each customer?
2. How many orders has each customer placed and how much discount have they received?
3. Which menu items are most popular by order count, quantity sold, and revenue?
4. What are the details of all customers and orders?

## Deliverables
- SQL script with table definitions, sample data, views, and test queries (`queries.sql`)
- Documentation (`README.md`)
- Problem statement (`problem_statement.md`)

---
This project is suitable for learning SQL analytics, data modeling, and business intelligence for food delivery platforms.