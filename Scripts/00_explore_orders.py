import pandas as pd
orders = pd.read_csv("data/olist_orders_dataset.csv")
print(orders.head())
print(orders.shape)
print(orders.isnull().sum())