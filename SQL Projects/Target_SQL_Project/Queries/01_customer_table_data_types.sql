-- Query 1: Customer Table Data Types

select
  column_name,
  data_type
from Target.INFORMATION_SCHEMA.COLUMNS
where table_name = 'customers'
order by ordinal_position