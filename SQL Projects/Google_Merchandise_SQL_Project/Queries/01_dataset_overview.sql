-- Google Merchandise Store GA4 Sample

-- Query 1: Dataset Overview

Select
  count(*) as event_count, 
  count(DISTINCT user_pseudo_id) as user_count, 
  count(DISTINCT event_date) as day_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;