-- Query 6: Month-on-Month Orders by State
 
select c.customer_state, 
extract(year from o.order_purchase_timestamp) as year,
extract(month from o.order_purchase_timestamp) as month,
count(o.order_id) as order_count
from `Target.customers` as c
join `Target.orders` as o
on c.customer_id = o.customer_id
group by c.customer_state, year, month
order by year,month
limit 10