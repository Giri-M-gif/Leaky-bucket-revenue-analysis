import pandas as pd
from sqlalchemy import create_engine
from urllib.parse import quote_plus

password = quote_plus("PASSWORD")
engine = create_engine(f"mysql+pymysql://root:{password}@127.0.0.1:3306/olist")

# File 1: one row per customer's FIRST order (for the late delivery page)
pd.read_sql("""
    SELECT customer_unique_id, delivery_result, ROUND(review_score) AS stars, total_orders
    FROM first_order_summary
    WHERE order_number = 1
""", engine).to_csv("Dashboard/first_orders.csv", index=False)

# File 2: revenue per order status (for the leakage page)
pd.read_sql("""
    SELECT orders.order_status AS status,
           COUNT(DISTINCT orders.order_id) AS number_of_orders,
           ROUND(SUM(order_payments.payment_value), 2) AS revenue
    FROM orders
    JOIN order_payments ON orders.order_id = order_payments.order_id
    GROUP BY orders.order_status
""", engine).to_csv("Dashboard/revenue_by_status.csv", index=False)

print("Exported")