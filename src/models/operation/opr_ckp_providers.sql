{{
	config(
		tags=["daily"]
	)
}}

with cte_table as (
select
	data_ckp_tasks.id,
	initcap(data_ckp_tasks."name") as prestador,
	data_ckp_task_custom_fields.custom_field_name,
	data_ckp_task_custom_fields.custom_field_value
from {{ ref('data_ckp_tasks') }}
join {{ ref('data_ckp_task_custom_fields') }}
	on data_ckp_tasks.id = data_ckp_task_custom_fields.id
where 1=1
	and list_id = '193133108'
	and custom_field_name in ('CPF', 'PIX')
)
select 
	id
	, {{remove_accents('prestador')}} as prestador
	, regexp_replace(CPF, '([^0-9])','', 1,'ip') as CPF
	, PIX
from cte_table
pivot(
	max(custom_field_value) for custom_field_name in ('CPF', 'PIX')
) as piv
