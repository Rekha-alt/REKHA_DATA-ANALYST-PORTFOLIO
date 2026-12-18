# Target — SQL Analysis
## Project Overview

This project analyzes Target's e-commerce operations in Brazil using SQL in Google BigQuery. The analysis focuses on order trends, customer distribution, sales and freight performance, delivery efficiency, payment methods, and installment behavior.

## Dataset

- **Dataset:** Target e-commerce data
- **Data Format:** 8 CSV files
- **Time Period:** September 2016 – October 2018
- **Orders:** Approximately 100,000 orders
- **Tool:** Google BigQuery
- **Analysis:** Customers, orders, products, payments, sellers, freight, delivery performance, and reviews
- **Dataset Files:** [Google Drive](https://drive.google.com/drive/folders/1TGEc66YKbD443nslRi1bWgVd238gJCnb)


## Query 1: Customer Table Data Types
```sql
select
  column_name,
  data_type
from Target.INFORMATION_SCHEMA.COLUMNS
where table_name = 'customers'
order by ordinal_position
```
### Result: 
| column_name              | data_type |
| ------------------------ | --------- |
| customer_id              | STRING    |
| customer_unique_id       | STRING    |
| customer_zip_code_prefix | INT64     |
| customer_city            | STRING    |
| customer_state           | STRING    |

## Query 2: Order Date Range and Geographic Coverage.
```sql
select count(distinct c.customer_id) as total_customers,
count(distinct c.customer_city) as total_cities,
count(distinct c.customer_state) as total_state,
min(extract (date from o.order_purchase_timestamp)) as start_date,
max(extract (date from o.order_purchase_timestamp)) as end_date
 from `Target.customers` as c
join 
 `Target.orders` as o
on c.customer_id = o.customer_id
```
### Result:
| total_customers | total_cities | total_state | start_date | end_date   |
| --------------: | -----------: | ----------: | ---------- | ---------- |
|          99,441 |        4,119 |          27 | 2016-09-04 | 2018-10-17 |

## Query 3: Year-over-Year Order Growth
```sql
with yearly_orders as(select 
extract(year from order_purchase_timestamp) as order_year,
count(*) as order_count
from `Target.orders`
group by  order_year)

select order_year,order_count,
lag(order_count) over(order by order_year) as previous_year_orders,
round(((order_count)-lag(order_count) over(order by order_year))*100.0/lag(order_count) over(order by order_year),2) as growth_percentage
from yearly_orders 
order by order_year
```
### Result:
| order_year | order_count | previous_year_orders | growth_percentage |
| ---------: | ----------: | -------------------: | ----------------: |
|       2016 |         329 |                    — |                 — |
|       2017 |      45,101 |                  329 |        13,608.51% |
|       2018 |      54,011 |               45,101 |            19.76% |

## Query 4: Monthly order Seasonality
```sql
select format_date("%Y-%m",order_purchase_timestamp) as order_month,
       count(*) as order_count
from `Target.orders`
group by order_month
order by order_month
```
### Result:
| order_month | order_count |
| ----------- | ----------: |
| 2016-09     |           4 |
| 2016-10     |         324 |
| 2016-12     |           1 |
| 2017-01     |         800 |
| 2017-02     |       1,780 |
| 2017-03     |       2,682 |
| 2017-04     |       2,404 |
| 2017-05     |       3,700 |
| 2017-06     |       3,245 |
| 2017-07     |       4,026 |
| 2017-08     |       4,331 |
| 2017-09     |       4,285 |
| 2017-10     |       4,631 |
| 2017-11     |       7,544 |
| 2017-12     |       5,673 |
| 2018-01     |       7,269 |
| 2018-02     |       6,728 |
| 2018-03     |       7,211 |
| 2018-04     |       6,939 |
| 2018-05     |       6,873 |
| 2018-06     |       6,167 |
| 2018-07     |       6,292 |
| 2018-08     |       6,512 |
| 2018-09     |          16 |
| 2018-10     |           4 |

## Query 5: Orders by Time of Day 
```sql
select count(*) as order_count,
(case when extract (hour from order_purchase_timestamp) between 0 and 6 then 'Dawn'
     when extract (hour from order_purchase_timestamp) between 7 and 12 then 'Mornings'
     when extract (hour from order_purchase_timestamp) between 13 and 18 then 'Afternoon'
     else 'Night' end) as time_of_day
from `Target.orders`
group by time_of_day
order by order_count desc
```
### Result:
| time_of_day | order_count |
| ----------- | ----------: |
| Afternoon   |      38,135 |
| Night       |      28,331 |
| Mornings    |      27,733 |
| Dawn        |       5,242 |

## Query 6: Month-on-Month Orders by State 
```sql
select c.customer_state, 
extract(year from o.order_purchase_timestamp) as year,
extract(month from o.order_purchase_timestamp) as month,
count(o.order_id) as order_count
from `Target.customers` as c
join `Target.orders` as o
on c.customer_id = o.customer_id
group by c.customer_state, year, month
order by year,month
limit 10
```
### Result:
| customer_state | year | month | order_count |
| -------------- | ---: | ----: | ----------: |
| RS             | 2016 |     9 |           1 |
| RR             | 2016 |     9 |           1 |
| SP             | 2016 |     9 |           2 |
| GO             | 2016 |    10 |           9 |
| DF             | 2016 |    10 |           6 |
| MT             | 2016 |    10 |           3 |
| MG             | 2016 |    10 |          40 |
| PA             | 2016 |    10 |           4 |
| MA             | 2016 |    10 |           4 |
| AL             | 2016 |    10 |           2 |

## Query 7: Customer Distribution Across States
```sql 
select customer_state,
count(*) as customer_count,
round(count(*) * 100.0 / sum(count(*)) over(),2) as customer_percentage
 from `Target.customers`
 group by customer_state
 order by customer_count desc
 limit 10
 ```
 ### Result:
 | customer_state | customer_count | customer_percentage |
| -------------- | -------------: | ------------------: |
| SP             |         41,746 |              41.98% |
| RJ             |         12,852 |              12.92% |
| MG             |         11,635 |              11.70% |
| RS             |          5,466 |               5.50% |
| PR             |          5,045 |               5.07% |
| SC             |          3,637 |               3.66% |
| BA             |          3,380 |               3.40% |
| DF             |          2,140 |               2.15% |
| ES             |          2,033 |               2.04% |
| GO             |          2,020 |               2.03% |

## Query 8: Order Cost Growth 2017–2018 
```sql 
with yearly_cost as (
  select
    extract(YEAR FROM o.order_purchase_timestamp) as order_year,
    sum(p.payment_value) AS total_order_cost
  from `Target.orders` as o
  join `Target.payments` as p
    on o.order_id = p.order_id
  where extract(MONTH FROM o.order_purchase_timestamp) between 1 and 8
    and extract(YEAR FROM o.order_purchase_timestamp) in (2017, 2018)
  group by order_year
)

select
  max(case when order_year = 2017 THEN total_order_cost END) AS cost_2017,
  MAX(case when order_year = 2018 THEN total_order_cost END) AS cost_2018,
  round(
    (
      max(case when order_year = 2018 THEN total_order_cost END)
      - max(case when order_year = 2017 THEN total_order_cost END)
    ) * 100.0
    / max(case when order_year = 2017 THEN total_order_cost END),
    2
  ) as percentage_increase
from yearly_cost
```
### Result:
|     cost_2017 |     cost_2018 | percentage_increase |
| ------------: | ------------: | ------------------: |
| 3,669,022.12 | 8,694,733.84 |             136.98% |

## Query 9: Order Value & Freight by State 
```sql 
select
  c.customer_state,
  round(sum(oi.price), 2) as total_order_value,
  round(avg(oi.price), 2) as avg_order_value,
  round(sum(oi.freight_value), 2) as total_freight,
  round(avg(oi.freight_value), 2) as avg_freight
from `Target.customers` as c
join `Target.orders` as o
  on c.customer_id = o.customer_id
join `Target.order_items` as oi
  on o.order_id = oi.order_id
group by c.customer_state
order by total_order_value desc
```
### Result:
| customer_state | total_order_value | avg_order_value | total_freight | avg_freight |
| -------------- | ----------------: | --------------: | ------------: | ----------: |
| SP             |      5,202,955.05 |          109.65 |    718,723.07 |       15.15 |
| RJ             |      1,824,092.67 |          125.12 |    305,589.31 |       20.96 |
| MG             |      1,585,308.03 |          120.75 |    270,853.46 |       20.63 |
| RS             |        750,304.02 |          120.34 |    135,522.74 |       21.74 |
| PR             |        683,083.76 |          119.00 |    117,851.68 |       20.53 |
| SC             |        520,553.34 |          124.65 |     89,660.26 |       21.47 |
| BA             |        511,349.99 |          134.60 |    100,156.68 |       26.36 |
| DF             |        302,603.94 |          125.77 |     50,625.50 |       21.04 |
| GO             |        294,591.95 |          126.27 |     53,114.98 |       22.77 |
| ES             |        275,037.31 |          121.91 |     49,764.60 |       22.06 |

## Query 10: Delivery Time and Estimated Delivery Difference
```sql
select
  order_id,
  date(order_purchase_timestamp) as purchase_date,
  date(order_delivered_customer_date) as delivered_date,
  date(order_estimated_delivery_date) as estimated_delivery_date,
  date_diff(
    date(order_delivered_customer_date),
    date(order_purchase_timestamp),
    day
  ) as time_to_deliver,
  date_diff(
    date(order_delivered_customer_date),
    date(order_estimated_delivery_date),
    day
  ) as diff_estimated_delivery
from `Target.orders`
where order_delivered_customer_date is not null
limit 10
```
### Result:
| order_id                         | purchase_date | delivered_date | estimated_delivery_date | time_to_deliver | diff_estimated_delivery |
| -------------------------------- | ------------- | -------------- | ----------------------- | --------------: | ----------------------: |
| 65d1e226dfaeb8cdc42f665422522d14 | 2016-10-03    | 2016-11-08     | 2016-11-25              |              36 |                     -17 |
| 770d331c84e5b214bd9dc70a10b829d0 | 2016-10-07    | 2016-10-14     | 2016-11-29              |               7 |                     -46 |
| dabf2b0e35b423f94618bf965fcb7514 | 2016-10-09    | 2016-10-16     | 2016-11-30              |               7 |                     -45 |
| 8beb59392e21af5eb9547ae1a9938d06 | 2016-10-08    | 2016-10-19     | 2016-11-30              |              11 |                     -42 |
| 2c45c33d2f9cb8ff8b1c86cc28c11c30 | 2016-10-09    | 2016-11-09     | 2016-12-08              |              31 |                     -29 |
| 1950d777989f6a877539f53795b4c3c3 | 2018-02-19    | 2018-03-21     | 2018-03-09              |              30 |                      12 |
| bfbd0f9bdef84302105ad712db648a6c | 2016-09-15    | 2016-11-09     | 2016-10-04              |              55 |                      36 |
| 3b697a20d9e427646d92567910af6d57 | 2016-10-03    | 2016-10-26     | 2016-10-27              |              23 |                      -1 |
| be5bc2f0da14d8071e2d45451ad119d9 | 2016-10-03    | 2016-10-27     | 2016-11-07              |              24 |                     -11 |
| cd3b8574c82b42fc8129f6d502690c3e | 2016-10-03    | 2016-10-14     | 2016-11-23              |              11 |                     -40 |

## Query 11: State Delivery & Freight Performance
```sql
select
  c.customer_state,
  round(avg(oi.freight_value), 2) as avg_freight,
  round(
    avg(
      date_diff(
        date(o.order_delivered_customer_date),
        date(o.order_purchase_timestamp),
        day
      )
    ), 2
  ) as avg_delivery_time
from `Target.customers` as c
join `Target.orders` as o
  on c.customer_id = o.customer_id
join `Target.order_items` as oi
  on o.order_id = oi.order_id
where o.order_delivered_customer_date is not null
group by c.customer_state
order by avg_freight desc
limit 10
```
### Result:
| customer_state | avg_freight | avg_delivery_time |
| -------------- | ----------: | ----------------: |
| RR             |       43.09 |             28.17 |
| PB             |       43.09 |             20.55 |
| RO             |       41.33 |             19.66 |
| AC             |       40.05 |             20.68 |
| PI             |       39.12 |             19.32 |
| MA             |       38.49 |             21.59 |
| TO             |       37.44 |             17.40 |
| SE             |       36.57 |             21.42 |
| AL             |       35.87 |             24.45 |
| RN             |       35.72 |             19.27 |

## Query 12:  Monthly Orders by Payment type
```sql
select
  format_date('%Y-%m', date(o.order_purchase_timestamp)) as order_month,
  p.payment_type,
  count(distinct p.order_id) as order_count
from `Target.orders` as o
join `Target.payments` as p
  on o.order_id = p.order_id
group by order_month, p.payment_type
order by order_month, order_count desc
```
### Result: 
| order_month | payment_type | order_count |
| ----------- | ------------ | ----------: |
| 2016-09     | credit_card  |           3 |
| 2016-10     | credit_card  |         253 |
| 2016-10     | UPI          |          63 |
| 2016-10     | voucher      |          11 |
| 2016-10     | debit_card   |           2 |
| 2016-12     | credit_card  |           1 |
| 2017-01     | credit_card  |         582 |
| 2017-01     | UPI          |         197 |
| 2017-01     | voucher      |          33 |
| 2017-01     | debit_card   |           9 |

## Query 13: Orders by Payment Installments
```sql
select
  payment_installments,
  count(distinct order_id) as order_count
from `Target.payments`
group by payment_installments
order by payment_installments
limit 10
```
### Result:
| payment_installments | order_count |
| -------------------: | ----------: |
|                    0 |           2 |
|                    1 |      49,060 |
|                    2 |      12,389 |
|                    3 |      10,443 |
|                    4 |       7,088 |
|                    5 |       5,234 |
|                    6 |       3,916 |
|                    7 |       1,623 |
|                    8 |       4,253 |
|                    9 |         644 |

## Key Findings
- The dataset contains 99,441 customers across 4,119 cities and 27 states, with orders placed between September 4, 2016 and October 17, 2018.
- Orders increased sharply from 329 in 2016 to 45,101 in 2017, followed by a further 19.76% increase in 2018.
- Order volume generally increased over time, with the highest monthly orders recorded in November 2017 (7,544 orders).
- Most orders were placed in the afternoon (38,135 orders), while the fewest were placed during dawn (5,242 orders).
- Monthly order volumes vary considerably across Brazilian states, with São Paulo (SP) showing substantially higher order activity than many other states.
- São Paulo (SP) has the largest customer base, accounting for 41.98% of all customers, followed by Rio de Janeiro (RJ) at 12.92%
- Order costs increased by 136.98%, from $3.67M in 2017 to $8.69M in 2018 for January–August.
- São Paulo (SP) generated the highest total order value at $5.20M, while Bahia (BA) had the highest average freight among the top 10 states at $26.36.
- Most of the displayed orders were delivered before the estimated delivery date, while some orders were delivered late.
- RR and PB have the highest average freight at 43.09, while RR also has the highest average delivery time among the displayed states at 28.17 days.
- Credit card was the most frequently used payment type in the displayed results, reaching 582 orders in january 2017.
- Most orders were paid in 1 installment, with 49,060 orders, followed by 2 installments with 12,389 orders.

