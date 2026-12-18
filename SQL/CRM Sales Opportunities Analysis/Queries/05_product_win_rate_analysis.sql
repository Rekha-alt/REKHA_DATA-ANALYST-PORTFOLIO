--Query 5: Product Win Rate Analysis

with cte1 as(select product,
count(opportunity_id)as total_opportunities,
countif(deal_stage = "Won") as won_opportunities
from `CRM_Sales_Opportunities.sales_pipeline`
group by product)

select product, 
total_opportunities,
won_opportunities,
round(won_opportunities*100/total_opportunities,2) as win_rate
from cte1
order by win_rate desc