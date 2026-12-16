--Query 7: Top Products by Quarterly Revenue

with quarterly_sales as(
  select product,
  extract(year from close_date) as year_,
         extract(quarter from close_date) as quarter,
         sum(close_value) as total_sales
  from `CRM_Sales_Opportunities.sales_pipeline`
  where deal_stage = "Won"
  group by product, year_,quarter),

ranked_products as(select product, year_,quarter,total_sales,
                   dense_rank() over(partition by year_, quarter order by total_sales desc) as revenue_rank
                   from quarterly_sales)

select product, year_, quarter, 
round(total_sales,2) as total_sales
from ranked_products
where revenue_rank <=3
order by year_,quarter,revenue_rank