with cte_numbers as (
	select row_number() over(order by 1) as num
	from pg_catalog.pg_operator a
	cross join pg_catalog.pg_operator b
	cross join pg_catalog.pg_operator c
	limit 20000
)
select ('2016-01-01' + num)::date as "date"
from cte_numbers