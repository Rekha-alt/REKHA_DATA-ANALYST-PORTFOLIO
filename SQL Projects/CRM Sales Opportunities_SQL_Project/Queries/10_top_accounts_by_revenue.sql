-- Query 10: Top Accounts by Revenue

select
  account,
  sector,
  revenue,
  employees
from `CRM_Sales_Opportunities.accounts`
order by revenue DESC
limit 5