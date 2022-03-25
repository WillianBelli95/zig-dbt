with cte_full_category as (
	select distinct upper(trim(codigo)) as codigo
		, null as terminal
		, upper(trim(equipamento)) as equipamento
		, upper(trim(categoria)) as categoria
		, null as adqui
		, case upper(trim("desconsiderar?")) when 'SIM' then true else false end as desconsiderar
	from {{ref('log_xls_inventario_equipamentos')}}
	union distinct
	select distinct upper(trim(sn))
		, upper(trim(terminal))
		, upper(trim(modelo))
		, upper(trim(tipo))
		, upper(trim(adquirencia))
		, case data_devolucao
			when '' then true
			else false end as desconsiderar
	from {{ref('log_xls_posicao_terminais')}}
	union distinct
	select distinct upper(trim(terminal))
		, upper(trim(terminal))
		, upper(trim(modelo))
		, upper(trim(tipo))
		, upper(trim(adquirencia))
		, case data_devolucao
			when '' then true
			else false end as desconsiderar
	from {{ref('log_xls_posicao_terminais')}}
)
, cte_category_rnk as (
	select *
		, row_number() over(partition by codigo) rnk
	from cte_full_category
	where codigo <> ''
		and codigo <> '0'
		and codigo is not null
)
select codigo
	, terminal
    , case equipamento
        when '' then 'SEM INFO'
        when null then 'SEM INFO'
        else equipamento end as equipamento
    , case
        when categoria = '' then 'SEM INFO'
        when categoria is null then 'SEM INFO'
        else categoria end as categoria
	, case adqui
		when '' then 'SEM INFO'
        when null then 'SEM INFO'
        else coalesce(adqui, 'SEM INFO') end as adquirencia
	, desconsiderar
from cte_category_rnk
where rnk = 1