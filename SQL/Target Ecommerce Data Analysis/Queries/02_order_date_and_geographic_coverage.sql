-- Query 2: Order Date Range and Geographic Coverage.
select count(distinct c.customer_id) as total_customers,
count(distinct c.customer_city) as total_cities,
count(distinct c.customer_state) as total_state,
min(extract (date from o.order_purchase_timestamp)) as start_date,
max(extract (date from o.order_purchase_timestamp)) as end_date
 from `Target.customers` as c
join 
 `Target.orders` as o
on c.customer_id = o.customer_id
