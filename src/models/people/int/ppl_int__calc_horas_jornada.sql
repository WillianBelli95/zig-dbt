{{
	config(
		enabled=false
	)
}}

with cte_time_table as (
	select
		employee_id,
		"date",
		("date"::text || ' ' || nullif(first_reg, ''))::datetime as first_reg,
		("date"::text || ' ' || nullif(second_reg, ''))::datetime as second_reg,
		("date"::text || ' ' || nullif(third_reg, ''))::datetime as third_reg,
		("date"::text || ' ' || nullif(forth_reg, ''))::datetime as forth_reg
	from {{ ref('ppl_ptm_work_days') }}
)
, cte_norm_time_table as (
	select
		employee_id,
		"date",
		first_reg,
		case
			when second_reg is null then null
			when second_reg < first_reg then second_reg + interval '1 days'
			else second_reg
		end as second_reg,
		case
			when third_reg is null then null
			when third_reg < second_reg then third_reg + interval '1 days'
			else third_reg
		end as third_reg,
		case
			when forth_reg is null then null
			when forth_reg < third_reg then forth_reg + interval '1 days'
			else forth_reg
		end as forth_reg
	from cte_time_table
)
select
    employee_id,
	"date",
    sum(datediff('minute', first_reg, second_reg) + datediff('minute', third_reg, forth_reg)) as total_jornada,
    sum(datediff('minute', second_reg, third_reg)) as total_intervalo,
	sum(coalesce(datediff(
		'minute',
		case
			when first_reg < ("date"::text || ' 22:00:00')::datetime then ("date"::text || ' 22:00:00')::datetime
			when first_reg > (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime then (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime
			else first_reg
		end,
		case
			when second_reg < ("date"::text || ' 22:00:00')::datetime then ("date"::text || ' 22:00:00')::datetime
			when second_reg > (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime then (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime
			else second_reg
		end
	), 0) +
	coalesce(datediff(
		'minute',
		case
			when third_reg < ("date"::text || ' 22:00:00')::datetime then ("date"::text || ' 22:00:00')::datetime
			when third_reg > (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime then (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime
			else third_reg
		end,
		case
			when forth_reg < ("date"::text || ' 22:00:00')::datetime then ("date"::text || ' 22:00:00')::datetime
			when forth_reg > (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime then (("date" + interval '1 days')::date::text || ' 05:00:00')::datetime
			else forth_reg
		end
	), 0)) as total_noturno
from cte_norm_time_table
group by 1