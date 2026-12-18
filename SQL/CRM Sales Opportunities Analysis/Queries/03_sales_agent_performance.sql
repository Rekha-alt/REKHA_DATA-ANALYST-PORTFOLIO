-- Query 3: Sales Agent Performance Analysis.

with agent_performance as(select sales_agent,
count(opportunity_id) as total_opportunities,
countif(deal_stage = "Won") as won_opportunities,
countif(deal_stage = "Lost") as lost_opportunities,
sum(case when deal_stage = "Won" then close_value
else 0
end) as total_won_value
from `CRM_Sales_Opportunities.sales_pipeline`
group by sales_agent)

select sales_agent,
total_opportunities,
won_opportunities,
lost_opportunities,
round(won_opportunities*100/total_opportunities,2) as win_rate,
round(total_won_value,2) as total_won_value
from agent_performance
order by won_opportunities desc
limit 7