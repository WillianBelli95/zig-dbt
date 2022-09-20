with cte_calendar as (
    select
        "date",
        date_part(year, "date") as ano,
        date_part(month, "date") as mes,
        date_trunc('week', "date")::date as segunda_ref
    FROM 
        (select ('2016-01-01' + num)::date as "date" from {{ref('data_int__zero_to_n')}})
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


