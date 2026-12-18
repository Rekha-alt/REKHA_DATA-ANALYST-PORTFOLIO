--Query 4: Sales Agent Performance vs. Team Average

with agent_performance as(
  select
    sales_agent,
    count(opportunity_id) AS total_opportunities,
    countif(deal_stage = "Won") AS won_opportunities
  from `CRM_Sales_Opportunities.sales_pipeline`
  group by sales_agent
),

team_performance as(
  select
    sales_agent,
    won_opportunities * 100 / total_opportunities as win_rate,
    avg(won_opportunities * 100 / total_opportunities) over() as team_avg_win_rate
  from agent_performance
)

select
  sales_agent,
  round(win_rate, 2) AS win_rate,
  round(team_avg_win_rate, 2) AS team_avg_win_rate,
  round(win_rate - team_avg_win_rate, 2) AS difference
from team_performance
order by difference desc