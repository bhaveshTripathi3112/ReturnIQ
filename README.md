# ReturnIQ : E-commerce Returns & Customer Experience Analytics

A portfolio project for practicing business analysis using synthetic e-commerce data.

## Important data note
All records are synthetically generated for learning. They are not Myntra data and do not represent any real company's customers, return rates, brands, operations, or performance. Do not describe findings as real-world or Myntra findings.

## Dataset
- `customers.csv`: customer city, state and new/repeat cohort
- `products.csv`: product brand, category, subcategory and list price
- `orders.csv`: order date, payment mode, channel, warehouse and location
- `order_items.csv`: item-level revenue and return flag
- `returns.csv`: return date, reason, refund amount and status

The data is relational:
`customers 1—many orders`, `orders 1—many order_items`, `products 1—many order_items`, `order_items 0—1 returns`.

## Setup
Python 3.10+ recommended.

```bash
pip install -r requirements.txt
python python/analyze_returns.py
```

The Python script writes summary CSVs into `outputs/`.

## SQL
Run `sql/analysis_queries.sql` after importing the five CSV files into a SQL database using the table names in the files. Queries use broadly compatible SQL; date syntax may need minor adjustment by database.

## Power BI
1. Get Data > Text/CSV and import all five CSV files.
2. In Model view create relationships:
   - customers[customer_id] 1:* orders[customer_id]
   - orders[order_id] 1:* order_items[order_id]
   - products[product_id] 1:* order_items[product_id]
   - order_items[order_item_id] 1:1 returns[order_item_id] (or 1:* if your model permits)
3. Create the DAX measures in `power_bi/measures.dax`.
4. Suggested pages:
   - Overview: total items, returned items, return rate, refund amount, monthly trend
   - Return drivers: reason split, category/brand ranking, brand x category matrix
   - Customer & operations: cohort, payment mode, city/state, warehouse
   - Anomaly watch: daily/weekly rate, baseline and flagged brands

## Metric definitions
- Item return rate = returned order items / all order items.
- Revenue refund amount = sum of refund_amount in returns.
- Use item-level denominator consistently when comparing categories and brands.
- A return rate is not the same as the percentage of orders with at least one returned item.

## Analysis cautions
- Compare like-for-like groups and check sample sizes before calling a brand/category an anomaly.
- A simple threshold in this project is a learning heuristic, not a statistically validated business rule.
- Explain that correlation or a segment difference does not prove causation.
