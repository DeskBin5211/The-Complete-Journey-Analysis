import os
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

load_dotenv()

user = os.getenv("USER")
password = os.getenv("PASSWORD")
host = os.getenv("HOST")
port = os.getenv("PORT")
dbname = os.getenv("DBNAME")

def main():
    engine = create_engine('postgresql+psycopg2://' + user + ':' + password + '@' + host + ':' + port + '/' + dbname, echo=True)
    print(engine)
    transactions = pd.read_sql("SELECT * FROM analytics.transaction_data", engine)
    redemptions = pd.read_sql("SELECT * FROM analytics.redemptions", engine)
    raw_check = pd.read_sql("SELECT COUNT(*) AS row_count, SUM(sales_value::NUMERIC(10,2)) AS total_sales FROM raw.transaction_data", engine)
    #print(validate_transactions(transactions, raw_check))
    #print(transactions["basket_value"].avg())

def validate_transactions(tx, raw):
    raw_rows = raw["row_count"].iloc[0]
    raw_sales = raw["total_sales"].iloc[0]
    checks = {
        "duplicate rows": tx.duplicated().sum(),
        "missing values": tx.isna().any(axis=1).sum(),
        "negative quantity or sales": ((tx["quantity"] < 0) | (tx["sales_value"] < 0)).sum(),
        "one of quantity/sales is zero": ((tx["quantity"] == 0) != (tx["sales_value"] == 0)).sum(),
        "row count difference": abs(len(tx) - raw_rows),
        "sales total differs": int(abs(tx["sales_value"].sum() - raw_sales) > 0.01),
    }
    result = pd.DataFrame(checks.items(), columns=["check", "count"])
    result["status"] = result["count"].map(lambda n: "PASS" if n == 0 else "REVIEW")
    return result

main()