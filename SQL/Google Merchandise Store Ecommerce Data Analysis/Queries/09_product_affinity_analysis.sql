--Query 9: Products purchased by customers who purchased a specific product(Google Navy Speckled Tee)

with tee_buyers as (select distinct user_pseudo_id
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
unnest(items) as item
where event_date between '20201101' and '20210131'
and event_name = "purchase"
and item.item_name = 'Google Navy Speckled Tee'),

purchase_events as(
  select
    user_pseudo_id,
    items
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  where event_date BETWEEN '20201101' AND '20210131'
    and event_name = 'purchase'
)

select
  item.item_name,
  sum(item.quantity) AS item_quantity
from purchase_events
join tee_buyers
  on purchase_events.user_pseudo_id = tee_buyers.user_pseudo_id,
unnest(purchase_events.items) AS item
where item.item_name != 'Google Navy Speckled Tee'
group by item.item_name
order by item_quantity desc
limit 7