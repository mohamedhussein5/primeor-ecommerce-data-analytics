-- Level 2 Task 2 | Run against Level 2 Task 1 - E-commerce.sqlite
-- Each source row is an order line. Blank customer names and profits are SQL NULLs.

-- 01. Top 10 profitable products by total recorded profit.
-- Product names match the grouping used in the Excel analysis.
SELECT product_name, ROUND(SUM(profit), 2) AS total_profit,
       COUNT(*) - COUNT(profit) AS lines_without_profit
FROM orders
GROUP BY product_name
HAVING SUM(profit) > 0
ORDER BY SUM(profit) DESC, product_name
LIMIT 10;

-- 02. Top 10 named customers by total sales.
SELECT customer_name, SUM(sales) AS total_sales
FROM orders
WHERE customer_name IS NOT NULL
GROUP BY customer_name
ORDER BY total_sales DESC, customer_name
LIMIT 10;

-- 03. Total sales and sales share by region.
SELECT region, SUM(sales) AS total_sales,
       ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2) AS sales_share_pct
FROM orders
GROUP BY region
ORDER BY total_sales DESC, region;

-- 04. Average recorded profit per order line by category.
SELECT category, ROUND(AVG(profit), 2) AS average_profit,
       COUNT(profit) AS lines_with_profit,
       COUNT(*) - COUNT(profit) AS lines_without_profit
FROM orders
GROUP BY category
ORDER BY AVG(profit) DESC, category;

-- 05. Category with the highest average discount, with one vote per order line.
-- The maximum recorded line discount is also shown for context.
SELECT category, ROUND(100.0 * AVG(discount), 2) AS average_discount_pct,
       ROUND(100.0 * MAX(discount), 2) AS maximum_discount_pct
FROM orders
GROUP BY category
ORDER BY AVG(discount) DESC, category
LIMIT 1;

-- 06. Order IDs whose recorded profits sum to a negative amount.
-- If an ID has missing profit, its result is based on known lines only.
SELECT order_id, ROUND(SUM(profit), 2) AS recorded_net_profit,
       COUNT(*) AS line_count, COUNT(*) - COUNT(profit) AS lines_without_profit
FROM orders
GROUP BY order_id
HAVING SUM(profit) < 0
ORDER BY SUM(profit), order_id;

-- 07. Monthly sales trend by order date.
SELECT strftime('%Y-%m', order_date) AS order_month, SUM(sales) AS total_sales
FROM orders
GROUP BY order_month
ORDER BY order_month;

-- 08. Revenue and revenue share by market.
SELECT market, SUM(sales) AS total_revenue,
       ROUND(100.0 * SUM(sales) / SUM(SUM(sales)) OVER (), 2) AS revenue_share_pct
FROM orders
GROUP BY market
ORDER BY total_revenue DESC, market;

-- 09. Sub-category performance ranked by total sales, with recorded profit.
SELECT sub_category, SUM(sales) AS total_sales, ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY sub_category
ORDER BY total_sales DESC, sub_category;

-- 10. Shipping mode usage by order-line count, plus distinct IDs within each mode.
-- A single order ID can appear under multiple modes.
SELECT ship_mode, COUNT(*) AS line_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_of_lines_pct,
       COUNT(DISTINCT order_id) AS distinct_order_ids
FROM orders
GROUP BY ship_mode
ORDER BY line_count DESC, ship_mode;
