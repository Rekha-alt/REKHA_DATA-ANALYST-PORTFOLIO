-- Query 1: Overall Sales Pipeline Overview

select count(*) as total_opportunities,
count(distinct sales_agent) as total_sales_agents,
count(distinct product) as total_products,
count(distinct account) as total_accounts,
sum(close_value) as total_closed_value
 from CRM_Sales_Opportunities.sales_pipeline