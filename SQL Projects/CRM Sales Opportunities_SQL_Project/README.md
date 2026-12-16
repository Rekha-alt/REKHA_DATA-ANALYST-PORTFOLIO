# CRM Sales Opportunities — SQL Analysis

## Project Overview

This project analyzes B2B sales pipeline data using SQL in Google BigQuery. The analysis focuses on sales opportunities, deal stages, sales agent performance, product performance, accounts, revenue, and sales trends.

## Dataset

- **Source:** Maven Analytics
- **Dataset:** CRM Sales Opportunities
- **Data:** B2B sales pipeline data from a fictitious company that sells computer hardware
- **Tables:** Accounts, Products, Sales Pipeline, and Sales Teams
- **Tool:** Google BigQuery
- **Data Type:** B2B Sales / CRM


## Query 1: Overall Sales Pipeline Overview
```sql
select count(*) as total_opportunities,
count(distinct sales_agent) as total_sales_agents,
count(distinct product) as total_products,
count(distinct account) as total_accounts,
sum(close_value) as total_closed_value
 from CRM_Sales_Opportunities.sales_pipeline
 ```
 ### Result:
| total_opportunities | total_sales_agents | total_products | total_accounts | total_closed_value |
|---:|---:|---:|---:|---:|
| 8800 | 30 | 7 | 85 | 10005534 |

## Query 2: Opportunity Distribution by Deal Stage.
```sql
select deal_stage, 
count(*) as opportunity_count,
round(count(*)*100/sum(count(*)) over(),2) as opportunity_percentage
from CRM_Sales_Opportunities.sales_pipeline
group by deal_stage
order by opportunity_count desc
```
### Result:
| deal_stage | opportunity_count | opportunity_percentage |
|---|---:|---:|
| Won | 4238 | 48.16% |
| Lost | 2473 | 28.10% |
| Engaging | 1589 | 18.06% |
| Prospecting | 500 | 5.68% |

## Query 3: Sales Agent Performance Analysis.
```sql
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
```
### Result:
| sales_agent | total_opportunities | won_opportunities | lost_opportunities |win_rate | total_won_value |
|---|---:|---:|---:|---:|---:|
| Darcel Schlecht | 747 | 349 | 204 | 46.72 | 1153214.0 |
| Vicki Laflamme | 451 | 221 | 126 | 49.0 | 478396.0 |
| Kary Hendrixson | 438 | 209 | 126 | 47.72 | 454298.0 |
| Anna Snelling | 448 | 208 | 128 | 46.43 | 275056.0 |
| Versie Hillebrand | 361 | 176 | 88 | 48.75 | 187693.0 |
| Kami Bicknell | 362 | 174 | 98 | 48.07 | 316456.0 |
| Jonathan Berthelot | 345 | 171 | 93 | 49.57 | 284886.0 |

	
## Query 4: Sales Agent Performance vs. Team Average
```sql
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
```

### Result:
| sales_agent    | win_rate | team_avg_win_rate | difference |
| -------------- | -------: | ----------------: | ---------: |
| Reed Clapper   |     65.4 |              48.7 |       16.7 |
| Garret Kinder  |    60.98 |              48.7 |      12.28 |
| Donn Cantrell  |    57.45 |              48.7 |       8.76 |
| Hayden Neloms  |    52.97 |              48.7 |       4.27 |
| Cecily Lampkin |    52.71 |              48.7 |       4.01 |


### Query 5: Product Win Rate Analysis
```sql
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
```
### Result:
| product        | total_opportunities | won_opportunities | win_rate |
| -------------- | ------------------: | ----------------: | -------: |
| GTX Plus Pro   |                 968 |               479 |    49.48 |
| GTXPro         |                1480 |               729 |    49.26 |
| GTX Basic      |                1866 |               915 |    49.04 |
| MG Special     |                1651 |               793 |    48.03 |
| GTX Plus Basic |                1383 |               653 |    47.22 |
| MG Advanced    |                1412 |               654 |    46.32 |
| GTK 500        |                  40 |                15 |     37.5 |

## Query 6: Quarter-over-Quarter Sales Trends
```sql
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
  ```
  ### Result:
  | year_ | quarter | total_sales | previous_quarter_sales | qoq_growth |
| ----: | ------: | ----------: | ---------------------: | ---------: |
|  2017 |       1 |   1134672.0 |                   null |       null |
|  2017 |       2 |   3086111.0 |              1134672.0 |     171.98 |
|  2017 |       3 |   2982255.0 |              3086111.0 |      -3.37 |
|  2017 |       4 |   2802496.0 |              2982255.0 |      -6.03 |

## Query 7: Top Products by Quarterly Revenue
```sql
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
```

### Result:
| product      | year_ | quarter | total_sales |
| ------------ | ----: | ------: | ----------: |
| GTXPro       |  2017 |       1 |    376966.0 |
| MG Advanced  |  2017 |       1 |    290207.0 |
| GTX Plus Pro |  2017 |       1 |    278081.0 |
| GTXPro       |  2017 |       2 |   1078522.0 |
| GTX Plus Pro |  2017 |       2 |    780434.0 |
| MG Advanced  |  2017 |       2 |    681955.0 |
| GTXPro       |  2017 |       3 |   1096599.0 |
| GTX Plus Pro |  2017 |       3 |    775606.0 |
| MG Advanced  |  2017 |       3 |    625063.0 |
| GTXPro       |  2017 |       4 |    958491.0 |
| GTX Plus Pro |  2017 |       4 |    795530.0 |
| MG Advanced  |  2017 |       4 |    619162.0 |

## Query 8: Sales by Sector
```sql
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
```
### Result:
| sector             | total_opportunities | won_opportunities | win_rate | total_won_sales |
| ------------------ | ------------------: | ----------------: | -------: | --------------: |
| retail             |                1397 |               799 |    57.19 |       1867528.0 |
| technolgy          |                1165 |               671 |     57.6 |       1515487.0 |
| medical            |                1051 |               592 |    56.33 |       1359595.0 |
| software           |                 757 |               450 |    59.45 |       1077934.0 |
| finance            |                 678 |               375 |    55.31 |        950908.0 |
| marketing          |                 674 |               404 |    59.94 |        922321.0 |
| entertainment      |                 451 |               260 |    57.65 |        689007.0 |
| telecommunications |                 501 |               285 |    56.89 |        653574.0 |
| services           |                 390 |               223 |    57.18 |        533006.0 |
| employment         |                 311 |               179 |    57.56 |        436174.0 |

## Query 9: Average Closing Time for Each Deal
```sql
with deal_closing_time AS (
  select
    opportunity_id,
    engage_date,
    close_date,
    date_diff(close_date, engage_date, DAY) AS closing_days
  from `CRM_Sales_Opportunities.sales_pipeline`
)

select
  round(avg(closing_days), 2) AS average_closing_days
from deal_closing_time;
```
### Result:
| average_closing_days |
| -------------------: |
|                47.99 |

## Query 10: Top Accounts by Revenue
```sql
select
  account,
  sector,
  revenue,
  employees
from `CRM_Sales_Opportunities.accounts`
order by revenue DESC
limit 5
```
### Result:
| account    | sector             |  revenue | employees |
| ---------- | ------------------ | -------: | --------: |
| Kan-code   | software           | 11698.03 |     34288 |
| Hottechi   | technolgy          |  8170.38 |     16499 |
| Konex      | technolgy          |  7708.38 |     13756 |
| Xx-holding | finance            |  7537.24 |     20293 |
| Initech    | telecommunications |  6395.05 |     20275 |

## Query 11: Sales Agent Contribution to Total Revenue
```sql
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
```
### Result: 
| sales_agent     | total_won_sales | revenue_contribution |
| --------------- | --------------: | -------------------: |
| Darcel Schlecht |       1153214.0 |                11.53 |
| Vicki Laflamme  |        478396.0 |                 4.78 |
| Kary Hendrixson |        454298.0 |                 4.54 |
| Cassey Cress    |        450489.0 |                 4.50 |
| Donn Cantrell   |        445860.0 |                 4.46 |

## Key Findings
- The sales pipeline contains 8,800 opportunities across 30 sales agents, 7 products, and 85 accounts, with a total closed value of $10.01M.
- Nearly half of the opportunities (48.16%) are Won, while 28.10% are Lost, with the remaining 23.74% still in Engaging or Prospecting stages.
- Darcel Schlecht handled the most opportunities (747) and generated the highest total won value ($1.15M), while Reed Clapper had the highest win rate at 65.4%.
- Reed Clapper had the highest win rate at 65.4%, performing 16.7 percentage points above the team average of 48.7%.
- GTX Plus Pro had the highest win rate at 49.48%, while GTK 500 had the lowest at 37.5%.
- Sales increased sharply by 171.98% in Q2, but then declined by 3.37% in Q3 and 6.03% in Q4.
- GTXPro was the top-revenue product in every quarter, generating its highest quarterly revenue of $1.10M in Q3 2017.
- Retail generated the highest won sales at $1.87M, while marketing had the highest win rate at 59.94%.
- On average, a sales opportunity took approximately 48 days to close.
- Kan-code had the highest reported account revenue at 11,698.03, followed by Hottechi at 8,170.38.
- Darcel Schlecht contributed the highest share of total won sales at 11.53%, more than twice the contribution of the next highest agent.
