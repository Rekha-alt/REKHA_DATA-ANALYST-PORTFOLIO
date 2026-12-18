-- Query 3: Total Ecommerce Event Activity

select
  event_name,
  count(*) as total_events
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in ('page_view', 'session_start', 'purchase')
and event_date BETWEEN '20201101' AND '20201130'
group by event_name
order by total_events desc