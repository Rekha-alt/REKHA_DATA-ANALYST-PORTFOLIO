-- Query 13: Orders by Payment Installments

select
  payment_installments,
  count(distinct order_id) as order_count
from `Target.payments`
group by payment_installments
order by payment_installments
limit 10