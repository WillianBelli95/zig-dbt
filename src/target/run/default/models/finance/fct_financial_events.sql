

  create view "lakehouse_prd"."finance"."fct_financial_events__dbt_tmp" as (
    

with tpv as(
    select "placeId",
           "eventId",
            ("pay_date_debit" - interval '3 hours')::date as paydate,
           'generalZigMachineDebitTPV' as "relativeTo",
           sum("generalZigMachineDebit")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
            ("pay_date_debit" - interval '3 hours')::date as paydate,
           'generalZigMachineDebitFee' as "relativeTo",
           - sum("generalZigMachineDebit")::float/100 * "fee_zig_machine_debit" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, fee_zig_machine_debit
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'generalZigMachineCreditTPV' as "relativeTo",
           sum("generalZigMachineCredit")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'generalZigMachineCreditFee' as "relativeTo",
           - sum("generalZigMachineCredit")::float/100 * "fee_zig_machine_credit" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_zig_machine_credit"
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'deliveryOnlineTPV' as "relativeTo",
           sum("barIncomeDeliveryOnline")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'deliveryOnlineFee' as "relativeTo",
           - sum("barIncomeDeliveryOnline")::float/100 * "fee_delivery_online" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_delivery_online"
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'appTransactionsTPV' as "relativeTo",
           sum("appTransactions")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'appTransactionsFee' as "relativeTo",
           - sum("appTransactions")::float/100 * "fee_app" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_app"
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'appCreditTransactionsTPV' as "relativeTo",
           sum("appCreditTransactions")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_credit" - interval '3 hours')::date as paydate,
           'appCreditTransactionsFee' as "relativeTo",
           - sum("appCreditTransactions")::float/100 * "fee_app" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_app"
    union all
    select "placeId",
           "eventId",
           ("pay_date_ifood" - interval '3 hours')::date as paydate,
           'ifoodTPV' as "relativeTo",
           sum("barIncomeIfood"+"entranceIncomeIfood")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_ifood" - interval '3 hours')::date as paydate,
           'ifoodFee' as "relativeTo",
           - sum("barIncomeIfood"+"entranceIncomeIfood")::float/100 * "fee_ifood" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_ifood"
    union all
    select "placeId",
           "eventId",
           ("pay_date_uber" - interval '3 hours')::date as paydate,
           'uberTPV' as "relativeTo",
           sum("barIncomeUber"+"entranceIncomeUber")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_uber" - interval '3 hours')::date as paydate,
           'uberFee' as "relativeTo",
           - sum("barIncomeUber"+"entranceIncomeUber")::float/100 * "fee_uber" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_uber"
    union all
    select "placeId",
           "eventId",
           ("pay_date_rappi" - interval '3 hours')::date as paydate,
           'rappiTPV' as "relativeTo",
           sum("entranceIncomeRappi" + "barIncomeRappi")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_rappi" - interval '3 hours')::date as paydate,
           'rappiFee' as "relativeTo",
           - sum("entranceIncomeRappi" + "barIncomeRappi")::float/100 * "fee_rappi" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_rappi"
    union all
    select "placeId",
           "eventId",
           ("pay_date_ame" - interval '3 hours')::date as paydate,
           'ameTPV' as "relativeTo",
           sum("entranceIncomeAme" + "barIncomeAme")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_ame" - interval '3 hours')::date as paydate,
           'ameFee' as "relativeTo",
           - sum("entranceIncomeAme" + "barIncomeAme")::float/100 * "fee_ame" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_ame"
    union all
    select "placeId",
           "eventId",
           ("pay_date_debit" - interval '3 hours')::date as paydate,
           'pixTPV' as "relativeTo",
           sum("entranceIncomePix" + "barIncomePix")::float/100 as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4
    union all
    select "placeId",
           "eventId",
           ("pay_date_debit" - interval '3 hours')::date as paydate,
           'pixFee' as "relativeTo",
           - sum("entranceIncomePix" + "barIncomePix")::float/100 * "fee_pix" as value
    from "lakehouse_prd"."rfd"."rfd_financial_closings"
    where not "isDeleted"
    group by 1,2,3,4, "fee_pix"
)
select fcv."placeId",
    p."name"                                                                                                               as placeName,
    pc."isHouse",
    fcv."eventId",
    to_char(coalesce((e."beginAt" - interval '3 hours'), (fcv."payDate" - interval '3 hours'))::date,'yyyy-mm-dd')::text as fineventdate,
    to_char((fcv."originalPayDate" - interval '3 hours')::date,'yyyy-mm-dd')::text                                       as originalPayDate,
    to_char((fcv."payDate" - interval '3 hours')::date,'yyyy-mm-dd')::text                                               as payDate,
    (fcv."relativeTo")::text                                                                                             as "type",
    null                                                                                                                 as obs,
    sum(fcv."value")::float / 100                                                                                        as "value",
    to_char((fcv."createdAt" - interval '3 hours')::date,'yyyy-mm-dd')::text                                             as "createdAt",
    'fcv'                                                                                                                as source,
    md5(fcv."placeId" || coalesce(e."beginAt",fcv."originalPayDate")::text || fcv."relativeTo")                       	 as "relativeToId",
    md5(fcv."placeId" || coalesce(e."beginAt",fcv."originalPayDate")::text || fcv."relativeTo" || sum("value")::text)    as "completeId"
from "lakehouse_prd"."rfd"."rfd_financial_closing_values" fcv
left join "lakehouse_prd"."rfd"."rfd_events" e on fcv."eventId" = e.id
inner join "lakehouse_prd"."rfd"."rfd_places" p on fcv."placeId" = p.id
inner join "lakehouse_prd"."rfd"."rfd_organizations" o on p."organizationId" = o.id
inner join "lakehouse_prd"."rfd"."rfd_place_configs" pc on p.id = pc."placeId"
where not fcv."isDeleted"
    and not o."isTest"
    and not p."isDeleted"
    and "relativeTo" <> 'adjust'
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, e."beginAt",fcv."originalPayDate",fcv."relativeTo"
union all
select fcv."placeId",
    p."name"                                                                               							 as placeName,
    pc."isHouse",
    fcv."eventId",
    to_char(coalesce((fa.date - interval '3 hours'), (fcv."payDate" - interval '3 hours'))::date,'yyyy-mm-dd')::text as fineventdate,
    to_char((fcv."originalPayDate" - interval '3 hours')::date,'yyyy-mm-dd')::text                                   as originalPayDate,
    to_char((fcv."payDate" - interval '3 hours')::date,'yyyy-mm-dd')::text                                           as payDate,
    coalesce((fa.category)::text,'adjust')                                               as type,
    regexp_replace(fa.obs, '\r|\n', '')                                             as obs,
    sum(fcv.value)::float / 100                                                          as value,
    to_char((fcv."createdAt" - interval '3 hours')::date,'yyyy-mm-dd')::text as "createdAt",
    'adjust' as source,
    md5(fcv."placeId"||coalesce(fa.date,fcv."originalPayDate")::text||fa."category") as "relativeToId",
    md5(fcv."placeId"||coalesce(fa.date,fcv."originalPayDate")::text||fa."category"||sum(fcv.value)::text) as "completeId"
from "lakehouse_prd"."rfd"."rfd_financial_closing_values" fcv
left join "lakehouse_prd"."rfd"."rfd_events" e on fcv."eventId" = e.id
inner join "lakehouse_prd"."rfd"."rfd_places" p on fcv."placeId" = p.id
inner join "lakehouse_prd"."rfd"."rfd_organizations" o on p."organizationId" = o.id
inner join "lakehouse_prd"."rfd"."rfd_place_configs" pc on pc."placeId" = p.id
left join "lakehouse_prd"."rfd"."rfd_financial_adjusts" fa on fcv.id = fa."financialClosingValueId"
where not fcv."isDeleted"
    and not o."isTest"
    and not fa."isDeleted"
    and not p."isDeleted"
    and "relativeTo" = 'adjust'
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, fa.date,fcv."originalPayDate",fa.category
union all
select wr."placeId",
    p."name"                                        as placeName,
    pc."isHouse",
    null                                          as eventId,
    to_char(("requestDate" - interval '3 hours')::date,'yyyy-mm-dd')::text    as fineventDate,
    to_char(coalesce((wr."paymentDate" - interval '3 hours')::date,
    case when wr.type = 'Anticipation' then
        case when ("requestDate" - interval '3 hours')::time <= '18:00' then ("requestDate" - interval '3 hours')::date + 1 else ("requestDate" - interval '3 hours')::date + 2 end
    else
        case when ("requestDate" - interval '3 hours')::time <= '10:30' and value > 0 then  ("requestDate" - interval '3 hours')::date else ("requestDate" - interval '3 hours')::date + 1 end
    end),'yyyy-mm-dd')::text as originalpaydate,
    to_char(coalesce((wr."paymentDate" - interval '3 hours')::date,
    case when wr.type = 'Anticipation' then
        case when ("requestDate" - interval '3 hours')::time <= '18:00' then ("requestDate" - interval '3 hours')::date + 1 else ("requestDate" - interval '3 hours')::date + 2 end
    else
        case when ("requestDate" - interval '3 hours')::time <= '10:30' and value > 0 then  ("requestDate" - interval '3 hours')::date else ("requestDate" - interval '3 hours')::date + 1 end
    end),'yyyy-mm-dd')::text as paydate,
    case when value < 0 then 'Payment' else (wr.type)::text end as type,
    wr.status::text                               as obs,
    -value::float / 100                           as value,
    to_char((wr."createdAt" - interval '3 hours')::date,'yyyy-mm-dd')::text as "createdAt",
    'withdraw' as source,
    md5(wr."placeId"||"requestDate"::text||case when value < 0 then 'Payment' else (wr.type)::text end) as "relativeToId",
    md5(wr."placeId"||"requestDate"::text||case when value < 0 then 'Payment' else (wr.type)::text end||value::text) as "completeId"
from "lakehouse_prd"."rfd"."rfd_withdraw_requests" wr
inner join "lakehouse_prd"."rfd"."rfd_places" p on wr."placeId" = p.id
inner join "lakehouse_prd"."rfd"."rfd_organizations" o on p."organizationId" = o.id
inner join "lakehouse_prd"."rfd"."rfd_place_configs" pc on p.id = pc."placeId"
where not wr."isDeleted"
    and not o."isTest"
    and not p."isDeleted"
    and wr.status <> 'Refused'
union all
select tpv."placeId",
    p."name"                                   as placename,
    pc."isHouse",
    tpv."eventId"                            as eventId,
    to_char((e."beginAt" - interval '3 hours')::date,'yyyy-mm-dd')::text as fineventdate,
    to_char(tpv.paydate,'yyyy-mm-dd')::text                              as originalpaydate,
    to_char(tpv.paydate,'yyyy-mm-dd')::text                              as paydate,
    tpv."relativeTo"                         as type,
    null                                     as obs,
    tpv.value                                as value,
    to_char((e."endAt" - interval '3 hours')::date,'yyyy-mm-dd')::text as "createdAt",
    'tpv' as source,
    md5(tpv."placeId"||e."beginAt"::text||tpv."relativeTo") as "relativeToId",
    md5(tpv."placeId"||e."beginAt"::text||tpv."relativeTo"||"value"::text) as "completeId"
from tpv
inner join "lakehouse_prd"."rfd"."rfd_events" e on e.id = tpv."eventId"
inner join "lakehouse_prd"."rfd"."rfd_places" p on p.id = tpv."placeId"
inner join "lakehouse_prd"."rfd"."rfd_organizations" o on o.id = p."organizationId"
inner join "lakehouse_prd"."rfd"."rfd_place_configs" pc on p.id = pc."placeId"
where not e."isDeleted"
    and not p."isDeleted"
    and not o."isTest"
    and "value" <> 0
    and "value" is not null
  ) ;
