# Data dictionary

## customers
- customer_id: unique synthetic customer key
- city, state: synthetic delivery/customer location
- customer_cohort: New or Repeat
- signup_date: synthetic signup date

## products
- product_id: unique synthetic product key
- brand, category, subcategory: product attributes
- list_price: synthetic list price in INR
- size_sensitive: whether fit/size is plausibly relevant

## orders
- order_id: unique synthetic order key
- customer_id: customer foreign key
- order_date: order placement date
- payment_mode: Prepaid, Cash on Delivery, Wallet
- channel: App or Website
- warehouse: synthetic fulfilment warehouse
- city, state: order destination

## order_items
- order_item_id: unique item key
- order_id, product_id: foreign keys
- quantity, unit_price, item_revenue
- is_returned: Boolean item-level return indicator

## returns
- return_id: unique return key
- order_item_id: item foreign key
- return_date, return_reason, refund_amount, return_status
