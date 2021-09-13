{{
    config(
        materialized='table'
    )
}}

SELECT
  trd_buyer_pre_payments.id
, trd_buyer_pre_payments.transactionid
, trd_buyer_pre_payments.userid
, 'pre' as "type"
, trd_buyer_pre_payments.rechargeid as srcId
, trd_buyer_pre_payments.transactiontype
, (CASE WHEN ((trd_recharges.bonustype = 'MinimumConsumption') AND (trd_recharges.relativeto = 'Entrance')) THEN 'MinimumConsumption' WHEN (trd_buyer_pre_payments.type = 'MinimumConsumption') THEN 'BarConsumption' ELSE trd_buyer_pre_payments.type END) paymentType
, trd_buyer_pre_payments.eventid
, trd_buyer_pre_payments.placeid
, trd_buyer_pre_payments.isrelativetotip
, True as paid
, (trd_buyer_pre_payments.type = 'FromApp') paidbyapp
, trd_transactions.isrefunded
, trd_buyer_pre_payments.value
FROM
  ((spectrum.trd_buyer_pre_payments
INNER JOIN spectrum.trd_transactions ON ((spectrum.trd_buyer_pre_payments.transactionid = spectrum.trd_transactions.id) AND (spectrum.trd_buyer_pre_payments.eventid = spectrum.trd_transactions.eventid)))
LEFT JOIN spectrum.trd_recharges ON (spectrum.trd_recharges.id = spectrum.trd_buyer_pre_payments.rechargeid))
UNION ALL SELECT
  trd_buyer_post_payments.id
, trd_buyer_post_payments.transactionid transactionId
, trd_buyer_post_payments.userid userId
, 'post' as "type"
, trd_buyer_post_payments.postpaymentid srcId
, trd_buyer_post_payments.transactiontype transactionType
, 'post' as "paymentType"
, trd_buyer_post_payments.eventid eventId
, trd_buyer_post_payments.placeid placeId
, trd_buyer_post_payments.isrelativetotip isRelativeToTip
, case trd_buyer_post_payments.paid when 'true' then True when 'false' then False else null end as paid
, case trd_buyer_post_payments.paidbyapp when 'true' then True when 'false' then False else null end as paidByApp
, trd_transactions.isrefunded isRefunded
, trd_buyer_post_payments.value
FROM
  (spectrum.trd_buyer_post_payments
INNER JOIN spectrum.trd_transactions ON ((spectrum.trd_buyer_post_payments.transactionid = spectrum.trd_transactions.id) AND (spectrum.trd_buyer_post_payments.eventid = spectrum.trd_transactions.eventid)))
UNION ALL SELECT
  trd_buyer_ppu_payments.id
, trd_buyer_ppu_payments.transactionid
, trd_buyer_ppu_payments.userid
, 'ppu' as "type"
, trd_buyer_ppu_payments.creditauthorizationid srcId
, trd_buyer_ppu_payments.transactiontype
, 'ppu' as "paymentType"
, trd_buyer_ppu_payments.eventid
, trd_buyer_ppu_payments.placeid
, trd_buyer_ppu_payments.isrelativetotip
, True paid
, True paidByApp
, trd_transactions.isrefunded
, trd_buyer_ppu_payments.value
FROM
  (spectrum.trd_buyer_ppu_payments
INNER JOIN spectrum.trd_transactions ON ((spectrum.trd_buyer_ppu_payments.transactionid = spectrum.trd_transactions.id) AND (spectrum.trd_buyer_ppu_payments.eventid = spectrum.trd_transactions.eventid)))
