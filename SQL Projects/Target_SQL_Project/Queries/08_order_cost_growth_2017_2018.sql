--Query 8: Order Cost Growth 2017–2018 

with yearly_cost as (
  select
    extract(YEAR FROM o.order_purchase_timestamp) as order_year,
    sum(p.payment_value) AS total_order_cost
  from `Target.orders` as o
  join `Target.payments` as p
    on o.order_id = p.order_id
  where extract(MONTH FROM o.order_purchase_timestamp) between 1 and 8
    and extract(YEAR FROM o.order_purchase_timestamp) in (2017, 2018)
  group by order_year
)

select
  max(case when order_year = 2017 THEN total_order_cost END) AS cost_2017,
  MAX(case when order_year = 2018 THEN total_order_cost END) AS cost_2018,
  round(
    (
      max(case when order_year = 2018 THEN total_order_cost END)
      - max(case when order_year = 2017 THEN total_order_cost END)
    ) * 100.0
    / max(case when order_year = 2017 THEN total_order_cost END),
    2
  ) as percentage_increase
from yearly_cost