--Query 11: Sales Agent Contribution to Total Revenue

with agent_sales as(
  select
    sales_agent,
    sum(close_value) as total_won_sales
  from `CRM_Sales_Opportunities.sales_pipeline`
  where deal_stage = "Won"
  group by sales_agent
)

select
  sales_agent,
  round(total_won_sales, 2) as total_won_sales,
  round(
    total_won_sales * 100 / sum(total_won_sales) over(),
    2
  ) as revenue_contribution
from agent_sales
order by revenue_contribution desc