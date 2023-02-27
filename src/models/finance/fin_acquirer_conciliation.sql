{{
  config(
    tags=["concil", "daily"]
  )
}}

with cte_table_rnk as (
select
	*
	, row_number() over(partition by nsu order by integration_date desc) as rnk

from {{ref('data_int__acquirer_conciliation')}}
), cte_table as (
select
	--bloco básico de infos
	nsu
	, acquirer
	, system_origin
	, case
		when integration_terminal like 'TF%' then "status"
		when integration_terminal like 'EC%' then "status"
		when system_origin is not null and transaction_value is null then  'Apartada'			
		else "status"
	end as "status"
	--, coalesce(transaction_date,integration_date) as date_concil
	, chave_concil
	, tp_operacao -- apenas vem da net e nao temos zig ainda. 
	, operacao -- apenas vem da net e nao temos zig ainda. 
	, isclientec
	--bloco de infos de adquirente
	, integration_terminal
	, integration_value
	, integration_comissao_venda
	, integration_date
	, integration_type
	, integration_cod_ec
	, integration_bandeira
	, integration_cod_autorizacao
	--bloc de infos transações internas
	, place_id
	, event_id
	, beginat
	, transaction_terminal
	, transaction_type	
	, rnk
	, sum(coalesce(transaction_value, 0)) as transaction_value
	, min(transaction_date) as transaction_date	
from cte_table_rnk
where rnk = 1
group by
	1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22
)
select *
	, case when round(transaction_value, 2) = round(integration_value, 2) then true 
	else false end as is_same_amount_
from cte_table

