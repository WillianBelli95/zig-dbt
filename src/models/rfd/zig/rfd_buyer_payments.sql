{{
	config(
    enabled=true,
		materialized="incremental",
    unique_key="dbt_id"
	)
}}

{#- Query Variables -#}

SELECT
    md5(buyer_pre_payments.id || 'pre') as dbt_id
  , buyer_pre_payments.id
  , buyer_pre_payments.transactionid
  , buyer_pre_payments.userid
  , 'pre' as "type"
  , buyer_pre_payments.rechargeid as srcId
  , buyer_pre_payments.transactiontype
  , (
      CASE
        WHEN ((recharges.bonustype = 'MinimumConsumption') AND (recharges.relativeto = 'Entrance')) THEN 'MinimumConsumption'
        WHEN (buyer_pre_payments.type = 'MinimumConsumption') THEN 'BarConsumption'
        ELSE buyer_pre_payments.type
      END
    ) paymentType
  , buyer_pre_payments.eventid
  , buyer_pre_payments.placeid
  , buyer_pre_payments.isrelativetotip as isrelativetotip
  , True as paid
  , (buyer_pre_payments.type = 'FromApp') paidbyapp
  , transactions.isrefunded as isrefunded
  , buyer_pre_payments.value
  , buyer_pre_payments.dms_timestamp
FROM {{ref('rfd_buyer_pre_payments')}} as buyer_pre_payments
INNER JOIN {{ref('rfd_transactions')}} as transactions
  ON buyer_pre_payments.transactionid = transactions.id
  AND buyer_pre_payments.eventid = transactions.eventid
LEFT JOIN {{ref('rfd_recharges')}} as recharges
  ON recharges.id = buyer_pre_payments.rechargeid
WHERE 1=1
{%- if is_incremental() %}
  and buyer_pre_payments.dms_timestamp >= coalesce(
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'pre' and dms_timestamp >= current_date),
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'pre')
  )
{%- endif %}

UNION ALL

SELECT
    md5(buyer_post_payments.id || 'post') as dbt_id
  , buyer_post_payments.id
  , buyer_post_payments.transactionid transactionId
  , buyer_post_payments.userid userId
  , 'post' as "type"
  , buyer_post_payments.postpaymentid srcId
  , buyer_post_payments.transactiontype transactionType
  , 'post' as "paymentType"
  , buyer_post_payments.eventid eventId
  , buyer_post_payments.placeid placeId
  , buyer_post_payments.isrelativetotip as isRelativeToTip
  , buyer_post_payments.paid as paid
  , buyer_post_payments.paidbyapp as paidByApp
  , transactions.isrefunded as isRefunded
  , buyer_post_payments.value
  , buyer_post_payments.dms_timestamp
FROM {{ref('rfd_buyer_post_payments')}} as buyer_post_payments
INNER JOIN {{ref('rfd_transactions')}} as transactions
  ON buyer_post_payments.transactionid = transactions.id
  AND buyer_post_payments.eventid = transactions.eventid
WHERE 1=1
{%- if is_incremental() %}
  and buyer_post_payments.dms_timestamp >= coalesce(
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'post' and dms_timestamp >= current_date),
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'post')
  )
{%- endif %}

UNION ALL

SELECT
    md5(buyer_ppu_payments.id || 'ppu') as dbt_id
  , buyer_ppu_payments.id
  , buyer_ppu_payments.transactionid
  , buyer_ppu_payments.userid
  , 'ppu' as "type"
  , buyer_ppu_payments.creditauthorizationid srcId
  , buyer_ppu_payments.transactiontype
  , 'ppu' as "paymentType"
  , buyer_ppu_payments.eventid
  , buyer_ppu_payments.placeid
  , buyer_ppu_payments.isrelativetotip as isrelativetotip
  , True as paid
  , True as paidByApp
  , transactions.isrefunded as isrefunded
  , buyer_ppu_payments.value
  , buyer_ppu_payments.dms_timestamp
FROM {{ref('rfd_buyer_ppu_payments')}} as buyer_ppu_payments
INNER JOIN {{ref('rfd_transactions')}} as transactions
  ON buyer_ppu_payments.transactionid = transactions.id
  AND buyer_ppu_payments.eventid = transactions.eventid
WHERE 1=1
{%- if is_incremental() %}
  and buyer_ppu_payments.dms_timestamp >= coalesce(
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'ppu' and dms_timestamp >= current_date),
    (select max(dms_timestamp)::date as dms_timestamp from {{ this }} where "type" = 'ppu')
  )
{%- endif %}
