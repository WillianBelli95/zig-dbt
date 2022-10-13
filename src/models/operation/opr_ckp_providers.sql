{{
	config(
		tags=["daily"]
	)
}}

with json_opened as (
select
	id,
	upper(name) as "prestador",
	custom_fields,
	1 as teste,
	json_extract_path_text(json_extract_array_element_text(replace(custom_fields, '{}', '"null"'), (cte_table_2.num)::int), 'name', true)::varchar as column_name,
	json_extract_path_text(json_extract_array_element_text(replace(custom_fields, '{}', '"null"'), (cte_table_2.num)::int), 'value', true)::varchar as column_value
from
	{{ ref('data_ckp_tasks') }},
	(select * from {{ ref('data_int__zero_to_n') }} where num < 30) as cte_table_2
where 1=1
	and list_id = '193133108'
	and cte_table_2.num < JSON_ARRAY_LENGTH(custom_fields)
	and column_name in ('CPF', 'PIX')
)
, pivot_table as (
select id, prestador, cpf, pix
from json_opened
pivot (
	max(column_value)
	for column_name in ('CPF', 'PIX')
))
, cte_final as (
select
	id
	, upper(translate(prestador, 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')) as prestador
	, regexp_replace(CPF, '([^0-9])', '', 1, 'ip')::varchar  as "CPF"
	, PIX::varchar
	, len (CPF)
from pivot_table
order by len
)
select 
	prestador
	, CPF
	, PIX
from cte_final
order by prestador asc
