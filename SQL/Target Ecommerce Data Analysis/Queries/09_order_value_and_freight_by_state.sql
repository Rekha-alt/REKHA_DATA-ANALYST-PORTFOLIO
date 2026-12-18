--Query 9: Order Value & Freight by State 

select
  c.customer_state,
  round(sum(oi.price), 2) as total_order_value,
  round(avg(oi.price), 2) as avg_order_value,
  round(sum(oi.freight_value), 2) as total_freight,
  round(avg(oi.freight_value), 2) as avg_freight
from `Target.customers` as c
join `Target.orders` as o
  on c.customer_id = o.customer_id
join `Target.order_items` as oi
  on o.order_id = oi.order_id
group by c.customer_state
order by total_order_value desc