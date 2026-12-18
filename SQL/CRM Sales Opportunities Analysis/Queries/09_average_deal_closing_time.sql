-- Query 9: Average Closing Time for Each Deal

with deal_closing_time AS (
  select
    opportunity_id,
    engage_date,
    close_date,
    date_diff(close_date, engage_date, DAY) AS closing_days
  from `CRM_Sales_Opportunities.sales_pipeline`
)

select
  round(avg(closing_days), 2) AS average_closing_days
from deal_closing_time;