--Query 6: The total event value for all 'purchase' events.

select
 sum(
    (select coalesce(value.int_value,value.float_value,value.double_value
      )
      from unnest(event_params)
      where key = 'value'
    )
  ) AS total_event_value
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name = "purchase"
and event_date between '20201201' AND '20201202'