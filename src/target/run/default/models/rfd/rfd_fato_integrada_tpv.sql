

  create  table
    "lakehouse_prd"."rfd"."rfd_fato_integrada_tpv__dbt_tmp"
    
    
  as (
    select e.id "eventId"
    ,fc."placeId"
    ,to_char(e."beginAt" - interval '3 hours','yyyy-mm-dd')::date                                                 as "date"
    ,sum("barIncome" + "entranceIncome" + "barMinimumConsumption")::float/100                                     as "totalTPV"
    ,sum("barIncome" + "entranceIncome" + "barMinimumConsumption")::float/100 * (fc.fee_bar_income)               as "zigFee"
    ,sum("appCreditTransactions" + "appTransactions")::decimal / 100                                              as "AppGrabAndGoTPV"        -- TPV App + GrabAndGo
    ,sum("appCreditTransactions" + "appTransactions")::float/100 * (fc.fee_app)                                   as "AppGrabAndGoFee"
    ,sum("barIncomeDeliveryOnline")::decimal / 100                                                                as "deliveryTPV"            -- TPV delivery
    ,sum("barIncomeDeliveryOnline")::float/100 * (fc.fee_delivery_online)                                         as "deliveryFee"
    ,(sum("generalZigMachineCredit")-coalesce("totemCredit",0))::decimal / 100                                    as "zigAcquirerCreditTPV"   -- TPV Crédito integrado
    ,(sum("generalZigMachineCredit")-coalesce("totemCredit",0))::decimal / 100 * (fc.fee_zig_machine_credit)      as "creditAcquirerFee"
    ,(sum("generalZigMachineDebit")-coalesce("totemDebit",0))::decimal / 100                                      as "zigAcquirerDebitTPV"    -- TPV Débito integrado
    ,(sum("generalZigMachineDebit")-coalesce("totemDebit",0))::decimal / 100 * (fc.fee_zig_machine_debit)         as "debitAcquirerFee"
    ,sum(coalesce("totemCredit",0))::decimal/100                                                                  as "totemCreditTPV"
    ,sum(coalesce("totemCredit",0))::decimal/100* (fc.fee_zig_machine_credit)                                     as "totemCreditFee"
    ,sum(coalesce("totemDebit",0))::decimal/100                                                                   as "totemDebitTPV"
    ,sum(coalesce("totemDebit",0))::decimal/100*(fc.fee_zig_machine_debit)                                        as "totemDebitFee"
    ,sum("barIncomeCredit"+fc."entranceIncomeCredit")::decimal/100                                                as "otherCreditTPV"         -- TPV Crédito outra Adq
    ,sum("barIncomeCredit"+fc."entranceIncomeCredit")::decimal/100* (fc.fee_bar_income)                           as "otherCreditFee"
    ,sum("barIncomeDebit"+fc."entranceIncomeDebit")::decimal/100                                                  as "otherDebitTPV"          -- TPV Débito outra Adq
    ,sum("barIncomeDebit"+fc."entranceIncomeDebit")::decimal/100 * (fc.fee_bar_income)                            as "otherDebitFee"
    ,sum("barIncomeCash"+fc."entranceIncomeCash")::decimal/100                                                    as "cashTPV"
    ,sum("barIncomeCash"+fc."entranceIncomeCash")::decimal/100 * (fc.fee_bar_income)                              as "cashFee"
    ,sum("barIncomePix" + fc."entranceIncomePix")::decimal/100                                                    as "pixTPV"
    ,sum("barIncomePix" + fc."entranceIncomePix")::decimal/100* (fc.fee_bar_income)                               as "pixFee"
    ,sum("barMinimumConsumption")::decimal/100                                                                    as "barMinimumConsumption"
    ,sum("barMinimumConsumption")::decimal/100* (fc.fee_bar_income)                                               as "barMinimumConsumptionFee"
    ,sum("barIncomeVoucher" + "entranceIncomeVoucher")::decimal/100                                               as "voucherTPV"
    ,SUM("barIncomeDashboard" + "entranceIncomeDashboard")::decimal/100                                           AS "dashboard"
    ,SUM("barIncomeAnticipated" + "entranceIncomeAnticipated")::decimal/100                                       AS "anticipated"
    ,SUM("barIncomeRappi" + "entranceIncomeRappi")::decimal/100                                                   AS "rappi"
    ,SUM("barIncomeUber" + "entranceIncomeUber")::decimal/100                                                     AS "uber"
    ,SUM("barIncomeIfood" + "entranceIncomeIfood")::decimal/100                                                   AS "ifood"
    ,SUM("barIncomePostEvent" + "entranceIncomePostEvent")::decimal/100                                           AS "postEvent"
    ,SUM("consumedRecharges")::decimal/100                                                                        AS "rechargeDevolutions"
    ,SUM("totalPublic")                                                                                           AS "totalPublic"
    ,SUM("malePublic")                                                                                            AS "malePublic"
    ,SUM("femalePublic")                                                                                          AS "femalePublic"
    ,SUM("otherPublic")                                                                                           AS "otherPublic"
    ,SUM("barTip"+"entranceTip")::decimal/100                                                                     AS "tip"
from "lakehouse_prd"."rfd"."rfd_financial_closings" fc
inner join "lakehouse_prd"."spectrum"."trd_places" p on fc."placeId" = p.id
inner join "lakehouse_prd"."spectrum"."trd_events" e on fc."eventId" = e.id
inner join "lakehouse_prd"."spectrum"."trd_organizations" o on fc."organizationId" = o.id
left join "lakehouse_prd"."rfd"."rfd_fato_totem_tpv" tt on fc."eventId" = tt."eventId"
where fc."isDeleted"='false'
  and o."isTest"='false'
group by 1, 2, 3, tt."totemDebit", tt."totemCredit"
 	, fc.fee_bar_income
 	, fc.fee_app
 	, fc.fee_delivery_online
 	, fc.fee_zig_machine_credit
 	, fc.fee_zig_machine_debit
having sum("barIncome" + "entranceIncome" + "barMinimumConsumption") > 0
  );