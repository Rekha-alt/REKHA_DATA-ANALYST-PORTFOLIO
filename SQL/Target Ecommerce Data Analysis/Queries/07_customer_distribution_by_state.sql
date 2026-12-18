-- Query 7: Customer Distribution Across States 

select customer_state,
count(*) as customer_count,
round(count(*) * 100.0 / sum(count(*)) over(),2) as customer_percentage
 from `Target.customers`
 group by customer_state
 order by customer_count desc
 limit 10