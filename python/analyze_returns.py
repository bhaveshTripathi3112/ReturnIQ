from pathlib import Path
import pandas as pd
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
OUT = ROOT / "outputs"
OUT.mkdir(exist_ok=True)

customers = pd.read_csv(DATA / "customers.csv")
products = pd.read_csv(DATA / "products.csv")
orders = pd.read_csv(DATA / "orders.csv", parse_dates=["order_date"])
items = pd.read_csv(DATA / "order_items.csv")
returns = pd.read_csv(DATA / "returns.csv", parse_dates=["return_date"])

# Build one row per order item; keep non-returned items in the denominator.
df = (items.merge(orders, on="order_id", how="left")
           .merge(products, on="product_id", how="left")
           .merge(customers[["customer_id", "customer_cohort"]], on="customer_id", how="left")
           .merge(returns[["order_item_id", "return_date", "return_reason",
                           "refund_amount", "return_status"]],
                  on="order_item_id", how="left"))

df["is_returned"] = df["is_returned"].astype(bool)
df["order_month"] = df["order_date"].dt.to_period("M").astype(str)
df["return_week"] = df["order_date"].dt.to_period("W").astype(str)

def rate_table(group_cols):
    result = (df.groupby(group_cols, dropna=False)
                .agg(total_items=("order_item_id", "nunique"),
                     returned_items=("is_returned", "sum"),
                     revenue=("item_revenue", "sum"),
                     refund_amount=("refund_amount", "sum"))
                .reset_index())
    result["return_rate"] = result["returned_items"] / result["total_items"]
    return result.sort_values(["return_rate", "total_items"], ascending=[False, False])

overall = pd.DataFrame([{
    "total_order_items": df["order_item_id"].nunique(),
    "returned_items": int(df["is_returned"].sum()),
    "return_rate": df["is_returned"].mean(),
    "refund_amount": df["refund_amount"].sum()
}])
overall.to_csv(OUT / "overall_kpis.csv", index=False)

rate_table(["category"]).to_csv(OUT / "category_return_rates.csv", index=False)
rate_table(["brand"]).to_csv(OUT / "brand_return_rates.csv", index=False)
rate_table(["brand", "category"]).to_csv(OUT / "brand_category_return_rates.csv", index=False)
rate_table(["payment_mode"]).to_csv(OUT / "payment_return_rates.csv", index=False)
rate_table(["customer_cohort"]).to_csv(OUT / "cohort_return_rates.csv", index=False)
rate_table(["city", "state"]).to_csv(OUT / "city_return_rates.csv", index=False)
rate_table(["warehouse"]).to_csv(OUT / "warehouse_return_rates.csv", index=False)

reason = (df[df["is_returned"]]
          .groupby("return_reason")
          .agg(returned_items=("order_item_id", "nunique"),
               refund_amount=("refund_amount", "sum"))
          .reset_index())
reason["share_of_returns"] = reason["returned_items"] / reason["returned_items"].sum()
reason.sort_values("returned_items", ascending=False).to_csv(OUT / "return_reason_breakdown.csv", index=False)

monthly = (df.groupby("order_month")
             .agg(total_items=("order_item_id", "nunique"),
                  returned_items=("is_returned", "sum"))
             .reset_index())
monthly["return_rate"] = monthly["returned_items"] / monthly["total_items"]
monthly.to_csv(OUT / "monthly_return_trend.csv", index=False)

# Simple anomaly screening: brand-category groups with >= 30 items and
# return rate > overall mean + 1 standard deviation across eligible groups.
bc = rate_table(["brand", "category"])
eligible = bc[bc["total_items"] >= 30].copy()
if not eligible.empty:
    threshold = eligible["return_rate"].mean() + eligible["return_rate"].std(ddof=0)
    eligible["flag_threshold"] = threshold
    eligible["is_flagged"] = eligible["return_rate"] > threshold
    eligible.sort_values("return_rate", ascending=False).to_csv(
        OUT / "brand_category_anomaly_screen.csv", index=False)

# Data quality checks
checks = {
    "duplicate_order_item_ids": int(items["order_item_id"].duplicated().sum()),
    "orphan_order_items": int((~items["order_id"].isin(orders["order_id"])).sum()),
    "orphan_products": int((~items["product_id"].isin(products["product_id"])).sum()),
    "duplicate_return_item_links": int(returns["order_item_id"].duplicated().sum()),
    "returns_without_item": int((~returns["order_item_id"].isin(items["order_item_id"])).sum())
}
pd.DataFrame([checks]).to_csv(OUT / "data_quality_checks.csv", index=False)

print("Analysis complete. Results saved to:", OUT)
print(overall.to_string(index=False))
