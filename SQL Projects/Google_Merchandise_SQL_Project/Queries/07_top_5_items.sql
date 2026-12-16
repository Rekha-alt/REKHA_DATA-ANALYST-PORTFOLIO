--Query 7: Top 5 items added to cart by most users.

select item_id, item_name,
count(distinct user_pseudo_id) as user_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,unnest(items)
where event_date between '20201101' AND '20210131'
and event_name in('add_to_cart')
group by item_id, item_name
order by user_count desc
limit 5