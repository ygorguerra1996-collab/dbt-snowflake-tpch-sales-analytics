
with customers as (select * from {{ref('dim_customers')}}),


customer_and_count_orders as (
select customer_key_surrogate, count(distinct a.order_id) as order_count,
max(order_date) as last_order,
sum(final_revenue) as total_revenue
from {{ref('fct_order_items')}} as a
group by 1
)

select a.customer_key_surrogate, c.CUSTOMER_NAME,a.order_count,a.last_order,a.total_revenue
from customer_and_count_orders as a 
inner join customers as c
on a.customer_key_surrogate = c.customer_key_surrogate