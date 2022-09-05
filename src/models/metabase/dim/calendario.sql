with cte_numbers as (
	select row_number() over(order by 1) as num
	from pg_catalog.pg_operator a
	cross join pg_catalog.pg_operator b
	cross join pg_catalog.pg_operator c
	limit 20000
)
, cte_calendar as (
    select
        "date",
        date_part(year, "date") as ano,
        date_part(month, "date") as mes,
        date_trunc('week', "date")::date as segunda_ref
    FROM 
        (select ('2015-12-31' + num)::date as "date" from cte_numbers)
    order by 
        "date" asc
)
select 
    "date",
    case
        when dense_rank() over (partition by ano || mes order by ano || mes || replace(segunda_ref, '-', '')) > 5 then 1
        else dense_rank() over (partition by ano || mes order by ano || mes || replace(segunda_ref, '-', ''))
    end as semana
FROM
    cte_calendar
order by
    "date"


