--Query 8: Average number of pageviews by purchaser type (purchasers vs non-purchasers)

with user_info as(select user_pseudo_id,
countif(event_name = "page_view") as page_view_count,
countif(event_name = "purchase") as purchase_event_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_date between "20201201" and "20201231"
group by user_pseudo_id)

select
  (purchase_event_count > 0) AS purchaser,
  count(*) AS user_count,
  sum(page_view_count) AS total_page_views,
  round(sum(page_view_count) / COUNT(*),2) AS avg_page_views
from user_info
group by 1

