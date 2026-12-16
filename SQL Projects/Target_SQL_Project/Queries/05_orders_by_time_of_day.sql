-- Query 5: Orders by Time of Day 
select count(*) as order_count,
(case when extract (hour from order_purchase_timestamp) between 0 and 6 then 'Dawn'
     when extract (hour from order_purchase_timestamp) between 7 and 12 then 'Mornings'
     when extract (hour from order_purchase_timestamp) between 13 and 18 then 'Afternoon'
     else 'Night' end) as time_of_day
from `Target.orders`
group by time_of_day
order by order_count desc