{{
    config(    
        tags=['concil']
    )
}}


with cte_tabela as (
	select
	          lag(data, 1) over(order by data asc) as data_inicial
	        , data as data_final
	        , lag(valor, 1) over(order by data asc) as lag_valor
	        , valor 
	        , lead(valor, 1)over(order by data asc) as lead_valor
	from 
	        {{ref('fin_aarin_extrato_bancario')}}
	where 1 = 1 
	        and tipo = 'Tarifa'
) 
select 
    	lag(data_final, 1) over(order by data_final asc) as data_inicial
        , case when lead_valor is null then null else data_final end as data_final
        , valor 
        , lead_valor
from  cte_tabela
where 1 = 1
        and valor <> lead_valor or lead_valor is null 
