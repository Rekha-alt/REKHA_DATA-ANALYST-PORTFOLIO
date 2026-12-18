--Query 12:  Monthly Orders by Payment type

select
  format_date('%Y-%m', date(o.order_purchase_timestamp)) as order_month,
  p.payment_type,
  count(distinct p.order_id) as order_count
from `Target.orders` as o
join `Target.payments` as p
  on o.order_id = p.order_id
group by order_month, p.payment_type
order by order_month, order_count desc