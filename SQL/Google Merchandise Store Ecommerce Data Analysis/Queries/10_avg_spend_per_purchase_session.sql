-- Query 10: Average Spend per Purchase Session by User
with session_spend as(select user_pseudo_id,(select value.int_value 
from unnest(event_params)
where key = "ga_session_id") as session_id,
sum(event_value_in_usd) as total_session_spend
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name = "purchase"
and event_date between '20201101' and '20210131'
group by user_pseudo_id, session_id)

select user_pseudo_id,
count(session_id) as number_of_purchase_sessions,
round(avg(total_session_spend),2) as avg_spend_per_session
from session_spend
group by user_pseudo_id
order by avg_spend_per_session desc
limit 7