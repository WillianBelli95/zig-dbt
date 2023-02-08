{{
	config(
		tags=["concil", "daily"]
	)
}}

with
cte_integration as (
	select nsu, 
		(case when date_part('hour', dt_transacao) < 8 then dt_transacao - interval '1 days' else dt_transacao end)::date as dt_transacao,
		dt_transacao as dt_transacao_original,  
		produto, 
		valor_transacao, 
		valor_comissao_venda, 
		case
			when acquirer = 'aarin_api' then 'aarin'
		else acquirer end as acquirer, 
		cod_terminal, 
		chave_concil,
		cod_ec,
		bandeira,
		cod_autorizacao,
		cartao_bin,
		cartao_holder
	from {{ref('data_int__acquirer_integration_union')}}
	where 1=1
		and data_int__acquirer_integration_union.nsu is not null
		and data_int__acquirer_integration_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
		and (data_int__acquirer_integration_union.produto <> 'Saldo' or data_int__acquirer_integration_union.produto is null)	
	    and data_int__acquirer_integration_union.dt_transacao >= '2022-01-01'::date   
		and data_int__acquirer_integration_union.fl_concil = True
		--and data_int__acquirer_integration_union.acquirer <> 'aarin_api' -- temporario para evitar conflito. 
	group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
)
, cte_transaction as (
	select id, 
		placeid,
		eventid, 
		case 
			when system_origin = 'net' and acquirer = 'getnet' then terminal_serial_number
			when system_origin = 'net' then terminal_fisico					
			else terminal_serial_number --Zig o terminal_fisico é null
			end as terminal_serial_number,
		replace(system_origin, '_pix', '') as system_origin, -- removendo tag de pix de diferenciação da transaction_union. por Diogo Kamikoga 02/01/23, 
		nsu, 
		"date"::date as "date", 
		"date" as date_original, 
		"type", 		 
		beginat ,
		acquirer,
		tipo_operacao,
		operacao, 
		isclientec,
		sum(amount) as amount 
	from {{ref('data_int__acquirer_transaction_union')}}
	where 1=1
		and data_int__acquirer_transaction_union.nsu is not null
		and data_int__acquirer_transaction_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
		and hassucceded
		and data_int__acquirer_transaction_union."date" >= '2022-01-01'::date
		-- solicitado Patricia 22/11/2022 retirar o filtro braintree
		--and acquirer <> 'braintree' -- Requisitado por Gabriel Rocha em 22/09/22 -- alterado 31/10/22
	group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 , 12, 13,14
)
select
	coalesce(cte_transaction.nsu, cte_integration.nsu) as nsu
	, coalesce (cte_integration.acquirer, cte_transaction.acquirer) as acquirer
	, case
		when cte_integration.cod_terminal like 'TF%' then cte_transaction.system_origin
		when cte_integration.cod_terminal like 'EC%'then cte_transaction.system_origin
		when cte_integration.acquirer = 'paypal' then cte_transaction.system_origin
		when cte_integration.acquirer = 'aarin' then cte_transaction.system_origin
		else
			coalesce(
				cte_transaction.system_origin,
				last_value(cte_transaction.system_origin ignore nulls) over(
					partition by cte_integration.cod_terminal, cte_integration.dt_transacao
					order by cte_transaction.date_original asc rows unbounded preceding
				)
			)
	end as system_origin
	, cte_transaction.id as acquirer_transaction_id
	, case
		when cte_integration.cod_terminal = 10931616 then '16151e0c-30df-4da8-b548-03b7c2a6844f'
		when cte_integration.cod_terminal = 11582693 then 'a961c0db-6efb-4500-a51f-51d71c161661'
		when cte_integration.cod_terminal = 11659517 then 'f97b2598-ec3e-4199-9e48-86c346e1f8f1'
		when cte_integration.cod_terminal = 11796226 then '4b0133fd-8210-4154-aada-1031c4484434'
		when cte_integration.cod_terminal like 'TF%' then cte_transaction.placeid
		when cte_integration.cod_terminal like 'EC%'then cte_transaction.placeid
		when cte_integration.acquirer = 'paypal' then cte_transaction.placeid
		when cte_integration.acquirer = 'aarin' then cte_transaction.placeid
		else
			coalesce(
				cte_transaction.placeid,
				last_value(cte_transaction.placeid ignore nulls) over(
					partition by cte_integration.cod_terminal, cte_integration.dt_transacao
					order by cte_transaction.date_original asc rows unbounded preceding
				)
			)
	end as place_id
	, case
		when cte_integration.cod_terminal like 'TF%' then cte_transaction.eventid
		when cte_integration.cod_terminal like 'EC%'then cte_transaction.eventid
		when cte_integration.acquirer = 'paypal' then cte_transaction.eventid
		when cte_integration.acquirer = 'aarin' then cte_transaction.eventid
		else
			coalesce(
				cte_transaction.eventid,
				last_value(cte_transaction.eventid ignore nulls) over(
					partition by cte_integration.cod_terminal, cte_integration.dt_transacao
					order by cte_transaction.date_original asc rows unbounded preceding
				)
			)
	end as event_id
	, case
		when cte_integration.cod_terminal like 'TF%' then cte_transaction.beginat
		when cte_integration.cod_terminal  like 'EC%'then cte_transaction.beginat
		when cte_integration.acquirer = 'paypal' then cte_transaction.beginat
		when cte_integration.acquirer = 'aarin' then cte_transaction.beginat
		else
			coalesce(
				cte_transaction.beginat,
				last_value(cte_transaction.beginat ignore nulls) over(
					partition by cte_integration.cod_terminal, cte_integration.dt_transacao
					order by cte_transaction.date_original asc rows unbounded preceding
				)
			)
	end as beginat 
	--, coalesce(cte_transaction.nsu is not null, false) as is_transaction_found
	, cte_transaction.terminal_serial_number as transaction_terminal
	, cte_transaction.amount as transaction_value
	, cte_transaction.date_original as transaction_date
	, upper(cte_transaction.type) as transaction_type
	, cte_integration.chave_concil
	--, coalesce(cte_integration.nsu is not null, false) as is_integration_found
	, cte_integration.cod_terminal as integration_terminal
	, cte_integration.valor_transacao as integration_value
	, cte_integration.valor_comissao_venda as integration_comissao_venda
	, cte_integration.dt_transacao_original as integration_date
	, cte_integration.produto as integration_type
	, cte_integration.cod_ec as integration_cod_ec
	, cte_integration.bandeira as integration_bandeira
	, cte_integration.cod_autorizacao as integration_cod_autorizacao
	, cte_integration.cartao_holder as integration_cartao_holder
	, cte_integration.cartao_bin as integration_cartao_bin
	, coalesce(round(cte_transaction.amount, 2) = round(cte_integration.valor_transacao, 2), false) as is_same_amount
	, cte_transaction.tipo_operacao as tp_operacao
	, cte_transaction.operacao as operacao
	, cte_transaction.isclientec as isclientec
	, case 
		when cte_transaction.nsu is not null and cte_integration.nsu is not null then 'Conciliado'
		when cte_transaction.nsu is null and cte_integration.nsu is not null then 'Não conciliado interno'
		when cte_transaction.nsu is not null and cte_integration.nsu is null then 'Não conciliado adquirente'
		else 'Verificar'
	end Status	 	
from cte_transaction
full outer join cte_integration
	on cte_transaction.nsu = cte_integration.nsu
	and ( 
		cte_transaction."date" >= cte_integration.dt_transacao - interval '20 days'
		and cte_transaction."date" <= cte_integration.dt_transacao + interval '20 days'
	) -- solicitacao Patricia Silva alteracao de 1 day para 7 days 01/11/2022 -- Patricia Silva alteracao de 7 day para 20 days 27/12/2022
