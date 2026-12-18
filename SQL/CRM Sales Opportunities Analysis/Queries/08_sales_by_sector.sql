-- Query 8: Sales by Sector

with sector_performance as(select a.sector,
count(sp.opportunity_id) as total_opportunities,
countif(sp.deal_stage = "Won") as won_opportunities,
sum(case when sp.deal_stage = "Won" then sp.close_value else 0 end) as total_won_sales,
from `CRM_Sales_Opportunities.sales_pipeline` as sp
join `CRM_Sales_Opportunities.accounts` as a
on sp.account = a.account
group by a.sector)

select
  sector,
  total_opportunities,
  won_opportunities,
  round(won_opportunities * 100 / total_opportunities, 2) AS win_rate,
  round(total_won_sales, 2) AS total_won_sales
FROM sector_performance
ORDER BY total_won_sales desc
