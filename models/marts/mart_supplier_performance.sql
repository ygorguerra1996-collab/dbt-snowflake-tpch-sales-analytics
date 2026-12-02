
with fact_with_delay_days as (
select *,
commit_date - receipt_date as delay_days,
{{ net_revenue('extended_price', 'discount_rate') }} as net_revenue_calc    
from {{ref('fct_order_items')}}),

all_suppliers as (
select SUPPLIER_KEY_SURROGATE, supplier_name
from {{ref('dim_suppliers')}}
),

suppliers_with_delivered_items as (
select supplier_key_surrogate, count(*) as total_items_delivered
from fact_with_delay_days
group by 1
),

suppliers_with_items_delivered_with_delay as (
select supplier_key_surrogate, delay_days, net_revenue_calc
from fact_with_delay_days
where delay_days <0),

supplier_count_delay_happenings as (
select supplier_key_surrogate, count(*) as delayed_deliveries, sum(net_revenue_calc) as revenue_at_risk
from suppliers_with_items_delivered_with_delay
group by 1),

suppliers_deliveries_and_delayed_items as (
select a.SUPPLIER_KEY_SURROGATE,
b.total_items_delivered,
c.delayed_deliveries,
c.revenue_at_risk 
from all_suppliers as a
left join suppliers_with_delivered_items as b 
on a.supplier_key_surrogate = b.supplier_key_surrogate
left join supplier_count_delay_happenings as c 
on a.supplier_key_surrogate = c.supplier_key_surrogate
),

average_delay_per_supplier as (
select supplier_key_surrogate, avg(abs(delay_days)) as avg_delay_days
from suppliers_with_items_delivered_with_delay
group by 1
)

select a.SUPPLIER_KEY_SURROGATE,c.supplier_name,
a.total_items_delivered,
coalesce(a.delayed_deliveries,0) as delayed_deliveries,
(coalesce(a.delayed_deliveries,0)/a.total_items_delivered)*100 as pct_delayed,
b.avg_delay_days,
coalesce(a.revenue_at_risk,0) as revenue_at_risk
from suppliers_deliveries_and_delayed_items as a
left join average_delay_per_supplier as b 
on a.supplier_key_surrogate = b.supplier_key_surrogate
left join all_suppliers as c 
on a.supplier_key_surrogate = c.supplier_key_surrogate
