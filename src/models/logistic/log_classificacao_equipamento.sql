{{
	config(
		tags=["hourly"],
		enabled=false
	)
}}

with cte_full_category as (
	select distinct translate(upper(trim(codigo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
		, null as terminal
		, translate(upper(trim(equipamento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as equipamento
		, translate(upper(trim(categoria)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as categoria
		, propriedade
		, case upper(trim("desconsiderar?")) when 'SIM' then true else false end as desconsiderar
		, case valor_unitário when '' then 0 else valor_unitário::float end as valor_unitario
		, 1 as rnking
	from {{ref('log_xls_inventario_equipamentos')}}
	/*union distinct
	select distinct translate(upper(trim(sn)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(terminal)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(modelo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(tipo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(adquirencia)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, case data_devolucao
			when '' then false
			else true end as desconsiderar
		, 0.0 as valor_unitario
		, 2 as rnking
	from {{ref('log_xls_posicao_terminais')}}
	union distinct
	select distinct translate(upper(trim(terminal)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(terminal)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(modelo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(tipo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, translate(upper(trim(adquirencia)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		, case data_devolucao
			when '' then false
			else true end as desconsiderar
		, 0.0 as valor_unitario
		, 3 as rnking
	from {{ref('log_xls_posicao_terminais')}}*/
)
, cte_category_rnk as (
	select *
		, row_number() over(partition by codigo order by rnking asc) rnk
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
        when null then 'SEM INFO'
        else equipamento end as equipamento
    , case
		when equipamento = 'PDV' then ''
        when categoria = '' then 'SEM INFO'
        when categoria is null then 'SEM INFO'
        else categoria end as categoria
	, case propriedade
		when '' then 'SEM INFO'
        when 'null' then 'SEM INFO'
        else coalesce(propriedade, 'SEM INFO') end as propriedade
	, valor_unitario
	, desconsiderar
from cte_category_rnk
where rnk = 1
