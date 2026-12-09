import pandas as pd
from sqlalchemy import create_engine
from urllib.parse import quote_plus

password = quote_plus("PASSWORD")
engine = create_engine(f"mysql+pymysql://root:{password}@127.0.0.1:3306/olist")

# read_sql runs a SQL query and gives back a table (DataFrame)
customers = pd.read_sql("SELECT * FROM customer_value", engine)
customers["last_order_date"] = pd.to_datetime(customers["last_order_date"])

print(customers.shape)
print(customers.head())

# ---- Block 2: Recency ----
today = customers["last_order_date"].max()
customers["recency_days"] = (today - customers["last_order_date"]).dt.days
print(customers["recency_days"].describe())

# ---- Block 3: R, F, M scores ----
customers["R"] = pd.qcut(customers["recency_days"], 5, labels=[5, 4, 3, 2, 1]).astype(int)
customers["M"] = pd.qcut(customers["total_spent"], 5, labels=[1, 2, 3, 4, 5]).astype(int)

customers["F"] = 1
customers.loc[customers["total_orders"] == 2, "F"] = 2
customers.loc[customers["total_orders"] >= 3, "F"] = 3

# ---- Block 4: Segments ----
def pick_segment(row):
    if row["F"] >= 2 and row["R"] >= 4:
        return "Champions"
    if row["F"] >= 2 and row["R"] == 3:
        return "Loyal"
    if row["F"] >= 2:
        return "Repeat But Fading"
    if row["M"] >= 4 and row["R"] <= 2:
        return "High-Value At Risk"
    if row["R"] >= 4:
        return "New Customers"
    if row["R"] <= 2:
        return "Lost"
    return "Needs Attention"

customers["segment"] = customers.apply(pick_segment, axis=1)
print(customers["segment"].value_counts())

summary = customers.groupby("segment").agg(
    number_of_customers=("customer_unique_id", "count"),
    total_revenue=("total_spent", "sum"),
    average_spent=("total_spent", "mean"),
)

# what share of all revenue does each segment hold?
summary["percent_of_revenue"] = summary["total_revenue"] / summary["total_revenue"].sum() * 100

summary = summary.round(2).sort_values("total_revenue", ascending=False)
print(summary)

rescue = customers[customers["segment"] == "High-Value At Risk"]
rescue = rescue.sort_values("total_spent", ascending=False)

print("Customers to rescue:", len(rescue))
print("Revenue they brought us: R$", round(rescue["total_spent"].sum(), 2))
print(rescue[["customer_unique_id", "total_spent", "recency_days"]].head(10))

# 1) as a CSV file in your Dashboard folder (easiest for Power BI)
customers.to_csv("Dashboard/rfm_customers.csv", index=False)
summary.to_csv("Dashboard/rfm_summary.csv")

# 2) also back into MySQL as a new table
customers.to_sql("rfm_customers", engine, if_exists="replace", index=False, chunksize=10000)

print("Saved")