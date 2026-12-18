-- Query 10: Delivery Time and Estimated Delivery Difference

select
  order_id,
  date(order_purchase_timestamp) as purchase_date,
  date(order_delivered_customer_date) as delivered_date,
  date(order_estimated_delivery_date) as estimated_delivery_date,
  date_diff(
    date(order_delivered_customer_date),
    date(order_purchase_timestamp),
    day
  ) as time_to_deliver,
  date_diff(
    date(order_delivered_customer_date),
    date(order_estimated_delivery_date),
    day
  ) as diff_estimated_delivery
from `Target.orders`
where order_delivered_customer_date is not null
limit 10