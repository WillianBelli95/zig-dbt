with cte_tabela as (
select data
, lag(valor, 1) over(order by data asc)
, valor 
, lead (valor, 1)over(order by data asc) 
from finance.fin_aarin_extrato_bancario 
where 1 = 1 
--and data::date = '2023-02-03' 
and tipo = 'Tarifa'
)
select * 
from  cte_tabela
where valor <> "lead"
order by data asc