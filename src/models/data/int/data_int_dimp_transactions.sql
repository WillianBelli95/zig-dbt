{{
	config(
		materialized= "incremental",
        unique_key="dbt_id",
        tags=["daily"]
	)
}}

with cte_conciliation as (
select    fin_acquirer_conciliation.transaction_date as datetime
        , cast(fin_acquirer_conciliation.transaction_date as date) as date
        , cast(fin_acquirer_conciliation.transaction_date as time) as time
        , fin_acquirer_conciliation.transaction_value as value
        , fin_acquirer_conciliation.place_Id as place_Id
        , fin_acquirer_conciliation.acquirer as acquirer
        , fin_acquirer_conciliation.transaction_type as transaction_type
        , fin_acquirer_conciliation.integration_cod_autorizacao as cod_autorizacao
        , fin_acquirer_conciliation.nsu as nsu
        , fin_acquirer_conciliation.integration_bandeira as bandeira
        , fin_acquirer_conciliation.integration_terminal as terminal
        , fin_acquirer_conciliation.system_origin as sistema
        , fin_acquirer_conciliation.status as status
        , case
            when left(fin_acquirer_conciliation.integration_terminal,2) = 'TF' then '2'
            when fin_acquirer_conciliation.integration_terminal in ('netPDV_ZigPay','netpdvBRL') then '4'
            else '3' end as machine_type
        , case
            when fin_acquirer_conciliation.acquirer = 'getnet' then '10440482000154'
            when fin_acquirer_conciliation.acquirer = 'auttar' then '10440482000154'
            when fin_acquirer_conciliation.acquirer = 'pagseguro' then '08561701000101'
            when fin_acquirer_conciliation.acquirer = 'paypal' then '10878448000166'
            when fin_acquirer_conciliation.acquirer = 'safra' then '32270608000122'        
            else '0' end as acquirer_id
        , case
            when upper(fin_acquirer_conciliation.transaction_type) in ('CREDIT','APP') then '1'
            when upper(fin_acquirer_conciliation.transaction_type) in ('DEBIT') then '2'
            else '9' end as transaction_type_id
        ,case
            when fin_acquirer_conciliation.integration_bandeira ilike '%visa%' then '1'
            when fin_acquirer_conciliation.integration_bandeira ilike '%master%' then '2'
            when fin_acquirer_conciliation.integration_bandeira ilike '%maestro%' then '2'
            when fin_acquirer_conciliation.integration_bandeira ilike '%AMEX%'then '3'
            when fin_acquirer_conciliation.integration_bandeira ilike '%AMERICAN%' then '3'
            when fin_acquirer_conciliation.integration_bandeira ilike '%EXPRESS%' then '3'
            when fin_acquirer_conciliation.integration_bandeira in ('BANRICOMPRAS','ELO','HIPERCARD','ELO DEBITO','ELO CREDITO','BRAND','SOROCRED CREDITO','ELO','HIPERCARD','CABAL','Cabal','cabal') then '99'
            when fin_acquirer_conciliation.integration_bandeira in ('PIX','Pix','pix') then '9'
            else '0' end as bandeira_id
from {{ref('fin_acquirer_conciliation')}}  
where fin_acquirer_conciliation.transaction_date::date >= '2022-01-01'
        and fin_acquirer_conciliation.acquirer not in ('aarin', 'adyen', 'aarin_pix')
        and fin_acquirer_conciliation.transaction_value > 0
        and fin_acquirer_conciliation.status not in ('Não conciliado adquirente')
order by 1,2,3,5
)
,
cte_final as (

select  cte_conciliation.datetime as concil_datetime
        ,cte_conciliation.date
        ,cte_conciliation.time
        ,cte_conciliation.value
        ,cte_conciliation.place_id
        ,clientes.place_name
        ,cte_conciliation.acquirer
        ,cte_conciliation.transaction_type
        ,cte_conciliation.transaction_type_id
        ,cte_conciliation.bandeira
        ,cte_conciliation.bandeira_id
        ,cte_conciliation.terminal
        ,cte_conciliation.machine_type
        ,cte_conciliation.cod_autorizacao
        ,cte_conciliation.nsu
        ,cte_conciliation.sistema
        ,cte_conciliation.acquirer_id
        ,cte_conciliation.status
from cte_conciliation
join {{ref('clientes')}} on clientes.place_id =  cte_conciliation.place_id
where place_name not in ('Mercadinho Zig')
      and transaction_type not in ('SEM INFO','PIX')
order by 1,2,3,5

)

select *
    , md5(concil_datetime::text || place_id || nsu) as dbt_id
from cte_final
