-- Query 4: User Activity Analysis(active_users,new_users,returning_users)

with user_status as(select user_pseudo_id,
max(if (event_name in('first_visit','first_open'),1,0)) as is_new_user
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where event_date between '20201101' and '20201130'
group by user_pseudo_id)

select count(*) as active_users,
sum(is_new_user) as new_users,
count(*)-sum(is_new_user) as returning_users
from user_status