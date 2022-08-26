{{
  config(
    tags=["daily"]
  )
}}
with cte_integration as (
    select nsu, dt_transacao::date as dt_transacao,dt_transacao as dt_transacao_original,  produto, valor_transacao, acquirer, cod_terminal, chave_concil
    from {{ ref('data_int__acquirer_integration_union') }}
    where 1=1
        and data_int__acquirer_integration_union.nsu is not null
        and data_int__acquirer_integration_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
    group by 1, 2, 3, 4, 5, 6, 7,8
)
,
cte_transaction as (
<<<<<<< src/models/finance/fin_acquirer_conciliation.sql
    select id, placeid, eventid, terminal_serial_number, system_origin, nsu, "date"::date as "date", "date" as date_original, "type", sum(amount) as amount
    from {{ ref('data_int__acquirer_transaction_union') }}
    where 1=1
        and data_int__acquirer_transaction_union.nsu is not null
        and data_int__acquirer_transaction_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
        and hassucceded
    group by 1, 2, 3, 4, 5, 6, 7, 8,9
)
select
    coalesce(cte_transaction.nsu, cte_integration.nsu) as nsu
    , cte_integration.acquirer
    , cte_transaction.system_origin
    , cte_transaction.id as acquirer_transaction_id
    , cte_transaction.placeid as place_id
    , cte_transaction.eventid as event_id
    , coalesce(cte_transaction.nsu is not null, false) as is_transaction_found
    , cte_transaction.terminal_serial_number as transaction_terminal
    , cte_transaction.amount as transaction_value
    , cte_transaction.date_original as transaction_date
    , cte_transaction.type as transaction_type
    , cte_integration.chave_concil
    , coalesce(cte_integration.nsu is not null, false) as is_integration_found
    , cte_integration.cod_terminal as integration_terminal
    , cte_integration.valor_transacao as integration_value
    , cte_integration.dt_transacao_original as integration_date
    , cte_integration.produto as integration_type
    , coalesce(round(cte_transaction.amount, 2) = round(cte_integration.valor_transacao, 2), false) as is_same_amount
=======
	select id, placeid, eventid, terminal_serial_number, system_origin, nsu, "date"::date as "date", "date" as date_original, "type", sum(amount) as amount
	from {{ ref('data_int__acquirer_transaction_union') }}
	where 1=1
		and data_int__acquirer_transaction_union.nsu is not null
		and data_int__acquirer_transaction_union.nsu not in (' ', '', 'TO-DO', '000000000000000')
		and hassucceded
	group by 1, 2, 3, 4, 5, 6, 7, 8,9
)
select
	coalesce(cte_transaction.nsu, cte_integration.nsu) as nsu
	, cte_integration.acquirer
	, cte_transaction.system_origin
	, cte_transaction.id as acquirer_transaction_id
	, cte_transaction.placeid as place_id
	, cte_transaction.eventid as event_id
	, coalesce(cte_transaction.nsu is not null, false) as is_transaction_found
	, cte_transaction.terminal_serial_number as transaction_terminal
	, cte_transaction.amount as transaction_value
	, cte_transaction.date_original as transaction_date
	, cte_transaction.type as transaction_type
	, cte_integration.chave_concil
	, coalesce(cte_integration.nsu is not null, false) as is_integration_found
	, cte_integration.cod_terminal as integration_terminal
	, cte_integration.valor_transacao as integration_value
	, cte_integration.dt_transacao_original as integration_date
	, cte_integration.produto as integration_type
	, coalesce(round(cte_transaction.amount, 2) = round(cte_integration.valor_transacao, 2), false) as is_same_amount
>>>>>>> src/models/finance/fin_acquirer_conciliation.sql
from cte_transaction
full outer join cte_integration
    on cte_transaction.nsu = cte_integration.nsu
    and (
        cte_transaction."date" >= cte_integration.dt_transacao - interval '1 days'
        and cte_transaction."date" <= cte_integration.dt_transacao + interval '1 days'
    )
where 1=1
    and cte_transaction."date" >= '2022-05-01'::date
    and cte_integration.dt_transacao >= '2022-05-01'::date