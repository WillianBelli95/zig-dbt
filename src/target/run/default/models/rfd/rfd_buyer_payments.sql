

  create  table
    "lakehouse_prd"."rfd"."rfd_buyer_payments__dbt_tmp"
    
    
  as (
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
, case trd_buyer_pre_payments.isrelativetotip when 'true' then True else False end as isrelativetotip
, True as paid
, (trd_buyer_pre_payments.type = 'FromApp') paidbyapp
, case trd_transactions.isrefunded when 'true' then True else False end as isrefunded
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
, case trd_buyer_post_payments.isrelativetotip when 'true' then True else False end as isRelativeToTip
, case trd_buyer_post_payments.paid when 'true' then True else False end as paid
, case trd_buyer_post_payments.paidbyapp when 'true' then True else False end as paidByApp
, case trd_transactions.isrefunded when 'true' then True else False end as isRefunded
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
, case trd_buyer_ppu_payments.isrelativetotip when 'true' then True else False end as isrelativetotip
, True as paid
, True as paidByApp
, case trd_transactions.isrefunded when 'true' then True else False end as isrefunded
, trd_buyer_ppu_payments.value
FROM
  (spectrum.trd_buyer_ppu_payments
INNER JOIN spectrum.trd_transactions ON ((spectrum.trd_buyer_ppu_payments.transactionid = spectrum.trd_transactions.id) AND (spectrum.trd_buyer_ppu_payments.eventid = spectrum.trd_transactions.eventid)))
  );