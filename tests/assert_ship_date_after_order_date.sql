select order_item_key_surrogate, 'ship_before_order' as broken_rule
from {{ ref('fct_order_items') }}
where ship_date < order_date