select 
{{ dbt_utils.generate_surrogate_key(['order_id', 'line_number']) }} as order_item_key_surrogate,
order_id,
line_number,
{{ dbt_utils.generate_surrogate_key(['customer_id']) }} as customer_key_surrogate,
{{ dbt_utils.generate_surrogate_key(['supplier_id']) }} as supplier_key_surrogate,
{{ dbt_utils.generate_surrogate_key(['part_id']) }} as part_key_surrogate,

order_status,
order_date,
ship_date,
commit_date,
receipt_date,
quantity,
extended_price,
discount_rate,
tax_rate,
final_revenue,
extended_price * discount_rate as discount_amount
from {{ref("int_order_items_enriched")}}

