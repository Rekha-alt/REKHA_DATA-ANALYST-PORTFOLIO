-- Query 11: State Delivery & Freight Performance

select
  c.customer_state,
  round(avg(oi.freight_value), 2) as avg_freight,
  round(
    avg(
      date_diff(
        date(o.order_delivered_customer_date),
        date(o.order_purchase_timestamp),
        day
      )
    ), 2
  ) as avg_delivery_time
from `Target.customers` as c
join `Target.orders` as o
  on c.customer_id = o.customer_id
join `Target.order_items` as oi
  on o.order_id = oi.order_id
where o.order_delivered_customer_date is not null
group by c.customer_state
order by avg_freight desc
limit 10