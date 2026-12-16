-- Query 11: Average Spend Across All Purchase Sessions

with session_spend as (
  SELECT 
    user_pseudo_id, 
    (select value.int_value 
     from unnest(event_params) 
     where key = 'ga_session_id') as session_id, 
    sum(event_value_in_usd) AS total_session_spend 
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` 
  where event_name = 'purchase' 
    and event_date BETWEEN '20201101' AND '20210131' 
  group by user_pseudo_id, session_id 
)

select 
  count(session_id) AS total_purchase_sessions,
  round(AVG(total_session_spend), 2) AS avg_spend_per_session
from session_spend