select order_item_key_surrogate, 'net_greater_than_gross' as broken_rule
from {{ref('fct_order_items')}}
where final_revenue > extended_price
