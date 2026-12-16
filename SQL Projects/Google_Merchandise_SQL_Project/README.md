# Google Merchandise Store — SQL Analysis
## Project Overview

This project analyzes Google Merchandise Store ecommerce data using SQL in Google BigQuery. The analysis focuses on user behavior, event activity, traffic sources, product performance, purchases, revenue, and ecommerce conversion.

## Dataset

- **Source:** Google BigQuery Public Dataset
- **Dataset:** `ga4_obfuscated_sample_ecommerce`
- **Data:** Google Merchandise Store GA4 ecommerce event data
- **Date Range:** November 1, 2020 – January 31, 2021
- **Tool:** Google BigQuery
- **Analytics Platform:** Google Analytics 4 (GA4)

## Query 1: Dataset Overview
```sql
select 
  count(*) AS event_count, 
  count(distinct user_pseudo_id) AS user_count, 
  count(distinct event_date) AS day_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;
```
### Result:
| event_count | user_count | day_count |
|---:|---:|---:|
| 4,295,584 | 270,154 | 92 |

## Query 2: How frequently do important ecommerce events(page_view,session_start,purchase) occur between November 1 and November 30, 2020?
```sql
select 
parse_date('%Y%m%d', event_date) as event_date, 
event_name, 
count(*) as event_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in('page_view', 'session_start', 'purchase')
and event_date between '20201101' and '20201130'
group by event_date,event_name
order by event_date,event_name
limit 7
```
### Result:
| event_date | event_name | event_count |
|---:|---:|---:|
| 2020-11-01 | page_view | 9767 |
| 2020-11-01 | purchase | 14 |
| 2020-11-01 | session_start | 2594 |
| 2020-11-02 | page_view | 14964 |
| 2020-11-02 | purchase | 49 |
| 2020-11-02 | session_start | 3682 |
| 2020-11-03 | page_view | 18665 |


## Query 3: Total Ecommerce Event Activity
```sql
select
  event_name,
  count(*) as total_events
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in ('page_view', 'session_start', 'purchase')
and event_date BETWEEN '20201101' AND '20201130'
group by event_name
order by total_events desc
```
### Result:
| event_name | total_events |
|---|---:|
| page_view | 453904 |
| session_start | 106585 |
| purchase | 2054 |

## Query 4: User Status Analysis(active_users,new_users returning_users)
```sql
with user_status as(select user_pseudo_id,
max(if (event_name in('first_visit','first_open'),1,0)) as is_new_user
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_date between '20201101' and '20201130'
group by user_pseudo_id)

select count(*) as active_users,
sum(is_new_user) as new_users,
count(*)-sum(is_new_user) as returning_users
from user_status
```
### Result:
| active_users | new_users | returning_users |
|---:|---:|---:|
| 79421 | 71734 | 7687 |

## Query 5: Average number of transactions per purchaser during December
```sql
select 
round(count(*)/count(distinct user_pseudo_id),2) as avg_transaction_per_purchaser
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_name in('in_app_purchase', 'purchase')
and event_date between '20201201' AND '20201231'
```
### Result:
| avg_transaction_per_purchaser |
|---:|
| 1.23 |

## Query 6: The total event value for all 'purchase' events.
```sql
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
```
### Result:
| total_event_value |
|---:|
| 11455.08 |

## Query 7: Top 5 items added to cart by most users.
```sql
select item_id, item_name,
count(distinct user_pseudo_id) as user_count
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,unnest(items)
where event_date between '20201101' AND '20210131'
and event_name in('add_to_cart')
group by item_id, item_name
order by user_count desc
limit 5
```
### Result:
| item_id | item_name | user_count |
|---:|---:|---:|
| GGOEGAPH161899 | Google Land & Sea Cotton Cap | 3567 |
| GGOEGXXX1344 | Google Navy Speckled Tee | 3526 |
| GGOEGXXX1109 | Google Zip Hoodie F/C | 3519 |
| GGOEGXXX1613 | Super G Unisex Joggers | 3247 |
| GGOEYHPB121110 | YouTube Leather Strap Hat Black | 3190 |

## Query 8: Average number of pageviews by purchaser type (purchasers vs non-purchasers)
```sql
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
```
### Result:
| purchaser | user_count | total_page_views | avg_page_views | 
|---:|---:|---:|---:|
| false | 102340 | 380561 | 3.72 |
| true | 1975 | 96959 |49.09 |

## Query 9: Products purchased by customers who purchased a specific product(Google Navy Speckled Tee)
```sql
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
```
### Result:
| item_name | item_quantity |
|---:|---:|
| Google Red Speckled Tee | 37|
| Google 24oz Ring Bottle Blue | 32 |
| Google Pen White | 28 |
| Google Metallic Notebook Set | 23 |
| Google Heather Green Speckled Tee | 18 |
| Google Unisex Eco Tee Black | 16 |
| Google Clear Pen 4-Pack | 15 |

## Query 10: Average Spend per Purchase Session by User
```sql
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
```
### Result:
| user_pseudo_id | number_of_purchase_sessions | avg_spend_per_session |
|---:|---:|---:|
| 81036435.1157569602 | 1 | 1530.0 |
| 15046526.4562004600 | 1 | 1424.0 |
| 7134559299.4601048201 | 1 | 1200.0 |
| 12306432.7939489449 | 1 | 1170.0 |
| 5645225.6917653454 | 1 | 1121.0 |
| 51248671.8133898155 | 1 | 998.0 |
| 41474740.1017155695 | 1 | 904.0 |

## Query 11: Average Spend Across All Purchase Sessions
```sql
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
```
### Result:
| total_purchase_sessions | avg_spend_per_session |
|---|---:|
| 4848 | 81.46 |

## Key Findings
- The dataset contains 4,295,584 events from 270,154 unique users across 92 days.
- During November 2020, page views occurred substantially more frequently than sessions and purchases.
- During November 1–30, 2020, page views were the most frequent event (453,904), while purchases were much lower at 2,054.
- Out of 79,421 active users, 71,734 (90.3%) were new users, while 7,687 (9.7%) were returning users, indicating that the website had a strongly new-user-driven audience during November 2020.
- On average, each purchaser made 1.23 transactions during November 2020. This indicates that most customers made around one purchase, with some making repeat purchases.
- Purchase events generated a total value of $11,455.08 between December 1 and December 2, 2020.
- The Google Land & Sea Cotton Cap was the most frequently added-to-cart item, with 3,567 unique users, followed by the Google Navy Speckled Tee (3,526) and Google Zip Hoodie F/C (3,519).
- Purchasers viewed an average of 49.09 pages, compared with 3.72 pages for non-purchasers, indicating that purchasers were significantly more engaged with the website.
- Most users made purchases in one session, with the highest average spend being $1,530 per session.
- There were 4,848 purchase sessions, with an average spend of $81.46 per session.

