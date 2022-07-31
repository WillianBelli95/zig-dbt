{{
	config(
		materialized="table",
		enabled=false
	)
}}

with cte_table as (
	select origem
		, max(py_timestamp) as py_timestamp
	from {{source('spectrum','lnd_xls_plano_operacional')}}
	group by 1
)
select cod_pdv
	, setor
	, "area"
	, abrev
	, cod_planta
	, operacao
	, operador
	, caixa
	, nome_pdv
	, case equip_em_uso
		when '' then null
		when 'None' then null
		when 'nan' then null
		when 'NaT' then null
		else equip_em_uso::float::int end as equip_em_uso
	, case bkp
		when '' then null
		when 'None' then null
		when 'nan' then null
		when 'NaT' then null
		else bkp::float::int end as bkp
	, case total
		when '' then null
		when 'None' then null
		when 'nan' then null
		when 'NaT' then null
		else total::float::int end as total
	, tipo_equipamento
from {{source('spectrum','lnd_xls_plano_operacional')}} as main_table
join cte_table
	on cte_table.py_timestamp = main_table.py_timestamp
	and cte_table.origem = main_table.origem
