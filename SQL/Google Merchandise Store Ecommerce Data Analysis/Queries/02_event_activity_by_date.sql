-- Query 2: How frequently do important ecommerce events(page_view,session_start,purchase) occur between November 1 and November 30, 2020?

select parse_date('%Y%m%d', event_date) as event_date, 
event_name, 
count(*) as event_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in("page_view", "session_start", "purchase")
and event_date between '20201101' and '20201130'
group by event_date,event_name
order by event_date,event_name