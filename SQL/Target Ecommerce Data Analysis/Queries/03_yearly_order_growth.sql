-- Query 3: Year-over-Year Order Growth

with yearly_orders as(select 
extract(year from order_purchase_timestamp) as order_year,
count(*) as order_count
from `Target.orders`
group by  order_year)

select order_year,order_count,
lag(order_count) over(order by order_year) as previous_year_orders,
round(((order_count)-lag(order_count) over(order by order_year))*100.0/lag(order_count) over(order by order_year),2) as growth_percentage
from yearly_orders 
order by order_year