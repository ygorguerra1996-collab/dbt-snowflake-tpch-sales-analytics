-----mart_revenue_monthly (receita bruta, desconto e receita líquida por mês × região × segmento).
with customers as (
select * from {{ref('dim_customers')}}
)

select 
date_trunc('month', a.order_date) as order_month,
c.REGION_NAME,
c.MARKET_SEGMENT,

sum (a.extended_price) as gross_revenue,
sum (a.discount_amount) as total_discount,
sum (a.final_revenue) as net_revenue

from {{ref('fct_order_items')}} as a
left join customers as c 
on a.CUSTOMER_KEY_SURROGATE = c.CUSTOMER_KEY_SURROGATE
group by date_trunc('month', a.order_date),c.REGION_NAME,c.MARKET_SEGMENT
