import pandas as pd
from pandas.core.interchange import column

# read_csv opens a file. parse_dates turns text into real dates so we can compare them.
orders = pd.read_csv("Data/olist_orders_dataset.csv",
                     parse_dates=["order_delivered_customer_date",
                                  "order_estimated_delivery_date"])
items = pd.read_csv("Data/olist_order_items_dataset.csv")
customers = pd.read_csv("Data/olist_customers_dataset.csv")

print(orders.shape)
print(items.head())   
print(orders.columns)
print(items.columns)

#what happened to the orders

print(orders["order_status"].value_counts())

#how much revenue was lost for every unavilable and cancelled orders

payments = pd.read_csv("Data/olist_order_payments_dataset.csv")
order_value = payments.groupby("order_id")["payment_value"].sum().reset_index()
data = orders.merge(order_value, on="order_id")
lost_rows = data[data["order_status"].isin(["canceled", "unavailable"])]
lost = lost_rows["payment_value"].sum()
total = data["payment_value"].sum()

print("Lost orders:", len(lost_rows))
print("Lost revenue: R$", round(lost, 2))
print("Percent of all revenue:", round(lost / total * 100, 2), "%")


#how much does shipping cost
freight = items["freight_value"].sum()
sales = items["price"].sum()
print("Freight as % of product sales:", round(freight / sales * 100, 2), "%")

#how often items are delivered late

delivered = orders[orders["order_status"] == "delivered"].copy()
delivered["late"] = delivered["order_delivered_customer_date"] > delivered["order_estimated_delivery_date"]
print(delivered["late"].value_counts())
print("Late %:", round(delivered["late"].mean() * 100, 2))

#how many customers came back

oc = orders.merge(customers, on="customer_id")
per_person = oc.groupby("customer_unique_id")["order_id"].nunique()
print("Customers:", len(per_person))
print("Repeat buyers %:", round((per_person > 1).mean() * 100, 2))