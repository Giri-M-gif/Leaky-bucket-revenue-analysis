import os
import pandas as pd
from sqlalchemy import create_engine
from urllib.parse import quote_plus

password = quote_plus("PASSWORD")
engine = create_engine(f"mysql+pymysql://root:{password}@127.0.0.1:3306/olist")

# go through every file in the data folder, one by one
for file in os.listdir("Data"):
    if file.endswith(".csv"):

        df = pd.read_csv("Data/" + file)   # read the file

        # turn date columns from plain text into real dates
        for col in df.columns:
            if "date" in col or "timestamp" in col:
                df[col] = pd.to_datetime(df[col])

        # make a clean table name, e.g. olist_orders_dataset.csv -> orders
        name = file.replace("olist_", "").replace("_dataset", "").replace(".csv", "")

        # send it to MySQL
        df.to_sql(name, engine, if_exists="replace", index=False, chunksize=10000)
        print("Done:", name, len(df), "rows")