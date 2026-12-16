--Query 5: Average number of transactions per purchaser during December

select 
round(count(*)/count(distinct user_pseudo_id),2) as avg_transaction_per_purchaser
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in('in_app_purchase', 'purchase')
and event_date between '20201201' AND '20201231'