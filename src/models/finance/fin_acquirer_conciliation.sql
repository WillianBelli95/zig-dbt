{{
  config(
    tags=["daily"]
  )
}}

with cte_table as (
select
	--bloco básico de infos
	nsu
	, acquirer
	, system_origin
	, case
		when system_origin is not null and transaction_value is null then 'Apartada'
		else "status"
	end as "status"
	, chave_concil
	, operacao -- apenas vem da net e nao temos zig ainda. 
	--bloco de infos de adquirente
	, integration_terminal
	, integration_value
	, integration_comissao_venda
	, integration_date
	, integration_type
	--bloc de infos transações internas
	, place_id
	, event_id
	, beginat
	, transaction_terminal
	, transaction_type	
	, sum(coalesce(transaction_value, 0)) as transaction_value
	, min(transaction_date) as transaction_date
from {{ref('data_int__acquirer_conciliation')}}
group by
	1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
)
select *
	, case when round(transaction_value, 2) = round(integration_value, 2) then true else false end as is_same_amount
from cte_table


/*
backup de processo anterior
with cte_integration as (
	select nsu, 
		dt_transacao::date as dt_transacao,
		dt_transacao as dt_transacao_original,  
		produto, 
		valor_transacao, 
		acquirer, 
		cod_terminal, 
		chave_concil
	from {{ref('data_int__acquirer_integration_union')}}
	where 1=1
		and data_int__acquirer_integration_union.nsu is not null
		and data_int__acquirer_integration_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
		and data_int__acquirer_integration_union.produto <> 'Saldo'	
	    and data_int__acquirer_integration_union.dt_transacao >= '2022-04-20'::date        
	group by 1, 2, 3, 4, 5, 6, 7,8
)
,
cte_transaction as (
	select --id, 
		placeid,
		eventid, 
		terminal_serial_number, 
		system_origin, 
		nsu, 
		"date"::date as "date", 
		"date" as date_original, 
		"type", 		 
		beginat ,
		acquirer,
		sum(amount) as amount 
	from {{ref('data_int__acquirer_transaction_union')}}
	where 1=1
		and data_int__acquirer_transaction_union.nsu is not null
		and data_int__acquirer_transaction_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
		and hassucceded
		and data_int__acquirer_transaction_union."date" >= '2022-05-01'::date       
	group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
)
	select
		coalesce(cte_transaction.nsu, cte_integration.nsu) as nsu
		, coalesce (cte_integration.acquirer, cte_transaction.acquirer ) as acquirer
		, cte_transaction.system_origin
		--, cte_transaction.id as acquirer_transaction_id
		, cte_transaction.placeid as place_id
		, cte_transaction.eventid as event_id
		, cte_transaction.beginat as beginat 
		--, coalesce(cte_transaction.nsu is not null, false) as is_transaction_found
		, cte_transaction.terminal_serial_number as transaction_terminal
		, cte_transaction.amount as transaction_value
		, cte_transaction.date_original as transaction_date
		, upper(cte_transaction.type) as transaction_type
		, cte_integration.chave_concil
		--, coalesce(cte_integration.nsu is not null, false) as is_integration_found
		, cte_integration.cod_terminal as integration_terminal
		, cte_integration.valor_transacao as integration_value
		, cte_integration.dt_transacao_original as integration_date
		, cte_integration.produto as integration_type
		, coalesce(round(cte_transaction.amount, 2) = round(cte_integration.valor_transacao, 2), false) as is_same_amount
		, case 
			when cte_transaction.nsu is not null and cte_integration.nsu is not null then 'Conciliado'
			when cte_transaction.nsu is null and cte_integration.nsu is not null then 'Não conciliado interno '
		    when cte_transaction.nsu is not null and cte_integration.nsu is null then 'Não conciliado adquirente'		
			else 'Verificar'
		end Status	 	
	from cte_transaction
	full outer join cte_integration
		on cte_transaction.nsu = cte_integration.nsu
		and (
			cte_transaction."date" >= cte_integration.dt_transacao - interval '1 days'
			and cte_transaction."date" <= cte_integration.dt_transacao + interval '1 days'
		)
*/
