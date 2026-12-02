
with customers as (select * from {{ref('dim_customers')}}),


customer_and_calculations as (
select customer_key_surrogate, count(distinct a.order_id) as order_count,
max(order_date) as last_order,
sum(final_revenue) as total_revenue
from {{ref('fct_order_items')}} as a
group by 1
),

customer_and_quartiles as (
select a.customer_key_surrogate, c.CUSTOMER_NAME,a.order_count,a.last_order,a.total_revenue,
ntile(4) over (order by a.order_count asc) as order_count_rating,
ntile(4) over (order by a.total_revenue asc) as total_revenue_rating,
ntile(4) over (order by a.last_order asc) as last_order_rating

from customer_and_calculations as a 
inner join customers as c
on a.customer_key_surrogate = c.customer_key_surrogate),

customers_with_score as (
select *,
order_count_rating+total_revenue_rating+last_order_rating as score
from customer_and_quartiles)

select *,
case 
    when last_order_rating <= 2 and order_count_rating >= 3 and total_revenue_rating >= 3
    then 'At_risk'
    when score >= 10 then 'Champion'
    when score >6 and score <10 then 'Normal'
    when score >4 and score <7 then 'At_risk'
    when score >2 and score <5 then 'Critical'
    end as customer_classification

from customers_with_score