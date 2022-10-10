{{
	config(
		materialized="incremental",
		tags=["hourly"],
		enabled=true,
		unique_key="codigo"
	)
}}

with cte_full_category as (
	select distinct
		{{ remove_accents ('codigo') }} as codigo,
		null as terminal,
		{{ remove_accents ('equipamento') }} as equipamento,
		{{ remove_accents ('categoria') }} as categoria,
		propriedade,
		case upper(trim("desconsiderar?")) when 'SIM' then true else false end as desconsiderar,
		case valor_unitário when '' then 0 else valor_unitário::float end as valor_unitario,
		py_timestamp
	from {{ref('log_xls_inventario_equipamentos')}}
	where 1=1
	{% if is_incremental() %}
		and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
		and partition_2::int = date_part(day, current_date)
	{% endif %}
)
, cte_category_rnk as (
	select *
		, row_number() over(partition by codigo order by py_timestamp asc) rnk
	from cte_full_category
	where codigo <> ''
		and codigo <> '0'
		and codigo is not null
)
select
	-- hardcode to remove 6 first digits from some models (MOVE 5000, LINK2500) -- Diogo Kamikoga
	case
		when equipamento in ('MOVE 5000','LINK2500') then right(codigo, 18)
		else codigo
	end codigo
	, terminal
    , case equipamento
        when '' then 'SEM INFO'
        else coalesce(equipamento, 'SEM INFO') end as equipamento
    , case
		when equipamento = 'PDV' then ''
        when categoria = '' then 'SEM INFO'
        else coalesce(categoria, 'SEM INFO') end as categoria
	, case propriedade
		when '' then 'SEM INFO'
        when 'null' then 'SEM INFO'
        else coalesce(propriedade, 'SEM INFO') end as propriedade
	, valor_unitario
	, desconsiderar
from cte_category_rnk
where rnk = 1
