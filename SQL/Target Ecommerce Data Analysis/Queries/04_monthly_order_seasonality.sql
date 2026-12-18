-- Query 4: Monthly order Seasonality

select format_date("%Y-%m",order_purchase_timestamp) as order_month,
       count(*) as order_count
from `Target.orders`
group by order_month
order by order_month