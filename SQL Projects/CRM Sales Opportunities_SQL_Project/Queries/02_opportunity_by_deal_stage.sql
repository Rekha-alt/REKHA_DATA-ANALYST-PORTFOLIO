-- Query 2: Opportunity Distribution by Deal Stage.

select deal_stage, 
count(*) as opportunity_count,
round(count(*)*100/sum(count(*)) over(),2) as opportunity_percentage
from CRM_Sales_Opportunities.sales_pipeline
group by deal_stage
order by opportunity_count desc