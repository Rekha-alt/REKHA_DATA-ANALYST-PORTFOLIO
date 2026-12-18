-- Query 6: Quarter-over-Quarter Sales Trends

with quarterly_sales as(
  select extract(year from close_date) as year_,
         extract(quarter from close_date) as quarter,
         sum(close_value) as total_sales
  from `CRM_Sales_Opportunities.sales_pipeline`
  where deal_stage = "Won"
  group by year_,quarter),

  sales_with_previous as(select year_,quarter,total_sales,
                    lag(total_sales) over(order by year_,quarter) as previous_quarter_sales
                    from quarterly_sales)
  
  select year_,quarter,
  round(total_sales,2) as total_sales,
  round(previous_quarter_sales,2) as previous_quarter_sales,
  round((total_sales-previous_quarter_sales)*100/previous_quarter_sales,2) as qoq_growth
  from sales_with_previous
  order by year_,quarter
