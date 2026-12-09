-- =====================================================
-- Leaky Bucket: Revenue Leakage and Customer Intelligence
-- Database: olist (Olist Brazilian E-Commerce dataset)
-- Run the VIEWS section first, then the questions in any order.
-- =====================================================

USE olist;

-- =====================================================
-- VIEWS (saved queries that Python and Power BI read)
-- =====================================================

-- Average review score per order
CREATE OR REPLACE VIEW review_per_order AS
SELECT order_id, AVG(review_score) AS review_score
FROM order_reviews
GROUP BY order_id;

-- One row per delivered order, with the customer's order number and total orders
CREATE OR REPLACE VIEW first_order_summary AS
SELECT customers.customer_unique_id,
       orders.order_id,
       orders.order_purchase_timestamp,
       CASE WHEN orders.order_delivered_customer_date > orders.order_estimated_delivery_date
            THEN 'late' ELSE 'on_time' END AS delivery_result,
       review_per_order.review_score,
       ROW_NUMBER() OVER (PARTITION BY customers.customer_unique_id
                          ORDER BY orders.order_purchase_timestamp) AS order_number,
       COUNT(*) OVER (PARTITION BY customers.customer_unique_id) AS total_orders
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
LEFT JOIN review_per_order ON orders.order_id = review_per_order.order_id
WHERE orders.order_status = 'delivered';

-- One row per customer: orders, money spent, last order date
CREATE OR REPLACE VIEW customer_value AS
SELECT customers.customer_unique_id,
       COUNT(DISTINCT orders.order_id) AS total_orders,
       ROUND(SUM(order_payments.payment_value), 2) AS total_spent,
       MAX(orders.order_purchase_timestamp) AS last_order_date
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
JOIN order_payments ON orders.order_id = order_payments.order_id
WHERE orders.order_status = 'delivered'
GROUP BY customers.customer_unique_id;

-- =====================================================
-- PART A: REVENUE LEAKAGE
-- =====================================================

-- Q1. How many orders are in each status?
SELECT order_status, COUNT(*) AS number_of_orders
FROM orders
GROUP BY order_status
ORDER BY number_of_orders DESC;

-- Q2. How much money was lost to canceled and unavailable orders?
SELECT orders.order_status,
       COUNT(DISTINCT orders.order_id) AS number_of_orders,
       ROUND(SUM(order_payments.payment_value), 2) AS money_lost
FROM orders
JOIN order_payments ON orders.order_id = order_payments.order_id
WHERE orders.order_status IN ('canceled', 'unavailable')
GROUP BY orders.order_status;

-- Q3. What percent of all revenue is that?
SELECT ROUND(
  SUM(CASE WHEN orders.order_status IN ('canceled', 'unavailable')
           THEN order_payments.payment_value ELSE 0 END)
  / SUM(order_payments.payment_value) * 100, 2) AS percent_of_revenue_lost
FROM orders
JOIN order_payments ON orders.order_id = order_payments.order_id;

-- Q4. Which product categories have the heaviest shipping cost?
SELECT product_category_name_translation.product_category_name_english AS category,
       ROUND(SUM(order_items.price), 2) AS product_sales,
       ROUND(SUM(order_items.freight_value), 2) AS shipping_cost,
       ROUND(SUM(order_items.freight_value) / SUM(order_items.price) * 100, 2) AS shipping_percent
FROM order_items
JOIN products ON order_items.product_id = products.product_id
JOIN product_category_name_translation
     ON products.product_category_name = product_category_name_translation.product_category_name
GROUP BY category
HAVING SUM(order_items.price) > 50000
ORDER BY shipping_percent DESC
LIMIT 10;

-- Q5. Where does the money paid not match the value of the items?
WITH item_totals AS (
  SELECT order_id, SUM(price + freight_value) AS items_value
  FROM order_items
  GROUP BY order_id
),
payment_totals AS (
  SELECT order_id, SUM(payment_value) AS paid_value
  FROM order_payments
  GROUP BY order_id
)
SELECT
  SUM(CASE WHEN items_value - paid_value > 1 THEN 1 ELSE 0 END) AS orders_paid_less,
  ROUND(SUM(CASE WHEN items_value - paid_value > 1 THEN items_value - paid_value ELSE 0 END), 2) AS money_given_away,
  SUM(CASE WHEN paid_value - items_value > 1 THEN 1 ELSE 0 END) AS orders_paid_more,
  ROUND(SUM(CASE WHEN paid_value - items_value > 1 THEN paid_value - items_value ELSE 0 END), 2) AS extra_collected
FROM item_totals
JOIN payment_totals ON item_totals.order_id = payment_totals.order_id;

-- Q6. Which sellers have the most canceled or unavailable orders?
SELECT order_items.seller_id,
       COUNT(DISTINCT orders.order_id) AS problem_orders,
       ROUND(SUM(order_items.price), 2) AS value_lost
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
WHERE orders.order_status IN ('canceled', 'unavailable')
GROUP BY order_items.seller_id
ORDER BY value_lost DESC
LIMIT 10;

-- =====================================================
-- PART B: CUSTOMER INTELLIGENCE
-- =====================================================

-- Q7. Do customers with a late first order come back less?
SELECT delivery_result,
       COUNT(*) AS customers,
       SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS came_back,
       ROUND(SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS repeat_percent
FROM first_order_summary
WHERE order_number = 1
GROUP BY delivery_result;

-- Q8. Does the review score on the first order predict a return?
SELECT ROUND(review_score) AS stars,
       COUNT(*) AS customers,
       ROUND(SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS repeat_percent
FROM first_order_summary
WHERE order_number = 1
GROUP BY stars
ORDER BY stars;

-- Q9. Average order value (used to estimate lost lifetime revenue)
-- Lost revenue = (on-time repeat % - late repeat %) x late customers x average order value
SELECT ROUND(SUM(payment_value) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM order_payments;

-- Q10. Cohorts: how many new customers each month came back?
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS first_order_month,
       COUNT(*) AS new_customers,
       SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS came_back,
       ROUND(SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS repeat_percent
FROM first_order_summary
WHERE order_number = 1
GROUP BY first_order_month
ORDER BY first_order_month;

-- Q11. Rescue list: valuable customers who stopped buying
-- "6 months ago" is measured from the dataset's last date, not today's date
SELECT customer_unique_id, total_orders, total_spent, last_order_date
FROM customer_value
WHERE total_spent > 500
  AND last_order_date < DATE_SUB((SELECT MAX(order_purchase_timestamp) FROM orders), INTERVAL 6 MONTH)
ORDER BY total_spent DESC
LIMIT 20;
