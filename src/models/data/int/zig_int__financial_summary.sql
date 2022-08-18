{{
  config(
    tags=["daily"]
  )
}}

select
	rfd_events.id as eventid
  , rfd_financial_closings."type"
  , rfd_places.id as placeid
  , rfd_places.name as place_name
  , rfd_organizations.id as organizationid
  , rfd_organizations.name as organization_name
  , rfd_zig_locations.name as "location"
  , (rfd_financial_closings.date - interval '3 hours')::date as dt_ref
  , rfd_events.beginat - interval '3 hours' as beginat
  --bar_income
  , COALESCE(SUM(
      "barIncomeCash" +
      "barIncomeCredit" +
      "barIncomeDebit" +
      "barIncomeZigCredit" +
      "barIncomeZigDebit" +
      "barIncomeDeliveryOnline" +
      "barIncomeAme" +
      "barIncomeVoucher" +
      "barIncomeDashboard" +
      "barIncomeAnticipated" +
      "barIncomeApp" +
      "barIncomeRappi" +
      "barIncomePix" +
      "barIncomeUber" +
      "barIncomeIfood" +
      "barIncomePostEvent" -
      "consumedRecharges"
  ), 0)::float / 100::float as bar_income_total_value
  , COALESCE(SUM(
      FLOOR(
        ("barIncomeCash" +
        "barIncomeCredit" +
        "barIncomeDebit" +
        "barIncomeZigCredit" +
        "barIncomeZigDebit" +
        "barIncomeDeliveryOnline" +
        "barIncomeAme" +
        "barIncomeVoucher" +
        "barIncomeDashboard" +
        "barIncomeAnticipated" +
        "barIncomeApp" +
        "barIncomeRappi" +
        "barIncomeUber" +
        "barIncomePix" +
        "barIncomeIfood" +
        "barIncomePostEvent" -
        "consumedRecharges") * fee_bar_income
      )
  ), 0)::float / 100::float as bar_income_pay_value
  --entrance_income
  , COALESCE(SUM(
      "entranceIncomeApp" +
      "entranceIncomeCash" +
      "entranceIncomeCredit" +
      "entranceIncomeDebit" +
      "entranceIncomePix" +
      "entranceIncomeZigCredit" +
      "entranceIncomeAme" +
      "entranceIncomeZigDebit" +
      "entranceIncomeVoucher" +
      "entranceIncomeDashboard" +
      "entranceIncomeAnticipated" +
      "entranceIncomePostEvent"
  ), 0)::float / 100::float as entrance_income_total_value
  , COALESCE(SUM(
      FLOOR(
        ("entranceIncomeApp" +
        "entranceIncomeCash" +
        "entranceIncomeCredit" +
        "entranceIncomePix" +
        "entranceIncomeDebit" +
        "entranceIncomeZigCredit" +
        "entranceIncomeZigDebit" +
        "entranceIncomeVoucher" +
        "entranceIncomeAme" +
        "entranceIncomeDashboard" +
        "entranceIncomeAnticipated" +
        "entranceIncomePostEvent") * (fee_entrance_income)
      )
  ), 0)::float / 100::float as entrance_income_pay_value
  --entrance_minimum_consumption
  , COALESCE(SUM("entranceMinimumConsumption"), 0)::float / 100::float as entrance_minimum_consumption_total_value
  , COALESCE(SUM(
      FLOOR(
          "entranceMinimumConsumption" * fee_entrance_minimum_consumption
      )
    ), 0)::float / 100::float as entrance_minimum_consumption_pay_value
  --bar_minimum_consumption
  , COALESCE(SUM("barMinimumConsumption"), 0)::float / 100::float as bar_minimum_consumption_total_value
  , COALESCE(SUM(
      FLOOR(
          "barMinimumConsumption" * fee_bar_minimum_consumption
      )
    ), 0)::float / 100::float as bar_minimum_consumption_pay_value
  --app_transactions
  , COALESCE(SUM("appTransactions" + "appCreditTransactions"), 0)::float / 100::float as app_transactions_total_value
  , COALESCE(SUM(
      FLOOR(("appTransactions" + "appCreditTransactions") * fee_app)
    ), 0)::float / 100::float as app_transactions_pay_value
  --delivery_online
  , COALESCE(SUM("barIncomeDeliveryOnline"), 0)::float / 100::float as delivery_online_total_value
  , COALESCE(SUM(
      FLOOR(("barIncomeDeliveryOnline") * fee_delivery_online)
    ), 0)::float / 100::float as delivery_online_pay_value
  --inhouse_transactions
  , (COALESCE(SUM("inHouseTransactions" + "appTransactions" + "appCreditTransactions"), 0) + COALESCE(SUM("inHouseFromOtherEvents"), 0))::float / 100::float as inhouse_transactions_total_value
  , COALESCE(SUM(
      FLOOR(("inHouseTransactions" + "appTransactions" + "appCreditTransactions") * fee_inhouse) +
      FLOOR("inHouseFromOtherEvents" * fee_inhouse)
  ), 0)::float / 100::float as inhouse_transactions_pay_value
  --bonus
  , COALESCE(SUM("givenAndUsedBonus"), 0)::float / 100::float as bonus_total_value
  , COALESCE(SUM(
      FLOOR("givenAndUsedBonus" * fee_bonus)
    ), 0)::float / 100::float as bonus_pay_value
  --recharge_remainings
  , COALESCE(SUM("notUsedRecharges" - "consumedRecharges"), 0)::float / 100::float as recharge_remainings_total_value
  , COALESCE(SUM(
      FLOOR(("notUsedRecharges" - "consumedRecharges") * fee_recharge_remainings)
    ), 0)::float / 100::float as recharge_remainings_pay_value
  --zig_machine_credit
  , COALESCE(SUM("generalZigMachineCredit"), 0)::float / 100::float as zig_machine_credit_total_value
  , COALESCE(SUM(
      FLOOR("generalZigMachineCredit" * fee_zig_machine_credit)
    ), 0)::float / 100::float  as zig_machine_credit_pay_value
  --zig_machine_debit
  , COALESCE(SUM("generalZigMachineDebit"), 0)::float / 100::float as zig_machine_debit_total_value
  , COALESCE(SUM(
      FLOOR("generalZigMachineDebit" * fee_zig_machine_debit)
    ), 0)::float / 100::float as zig_machine_debit_pay_value
  --minimum_consumption
  , COALESCE(SUM("minimumConsumptionTransactions"), 0)::float / 100::float as minimum_consumption_total_value
  , COALESCE(SUM(0), 0)::float / 100::float as minimum_consumption_pay_value
  --recharge_expired
  , COALESCE(SUM("expiredRecharge"), 0)::float / 100::float as recharge_expired_total_value
  , COALESCE(SUM(
      CASE
        WHEN "rechargesAction" = 'Normal' THEN FLOOR("expiredRecharge" * fee_expired_recharge)
        ELSE FLOOR("expiredRecharge" * fee_expired_recharge)
        --ELSE 0
      END
    ), 0)::float / 100::float as recharge_expired_pay_value
  --not_customized_card_activations
  , COALESCE(SUM(CASE WHEN has_customized_card = FALSE THEN "cardActivationsValue" ELSE 0 END), 0)::float / 100::float as not_customized_card_activations_total_value
  --cpf_consults
  , COALESCE(SUM("cpfConsultCharges"), 0)::float / 100::float as cpf_consults_total_value
  , COALESCE(SUM(FLOOR(CASE WHEN "date" > '2018-07-30 10:00'::datetime THEN -1 ELSE 1 END * "cpfConsultCharges" * fee_cpf_consult_cost)), 0)::float / 100::float as cpf_consults_pay_value
  --sms_cost
  , COALESCE(SUM("smsCharges"), 0)::float / 100::float as sms_cost_total_value
  , COALESCE(SUM(FLOOR(CASE WHEN "date" > '2018-07-30 10:00'::datetime THEN -1 ELSE 1 END * "smsCharges" * fee_sms_cost)), 0)::float / 100::float as sms_cost_pay_value
  , coalesce(sum(totalpublic), 0) as total_public
from {{ref('rfd_financial_closings')}}
join {{ref('rfd_places')}} on rfd_financial_closings.placeid = rfd_places.id
join {{ref('rfd_organizations')}} on rfd_places.organizationid = rfd_organizations.id
join {{ref('rfd_zig_locations')}} on rfd_places.ziglocationid = rfd_zig_locations.id
left join {{ref('rfd_events')}} on rfd_financial_closings.eventid = rfd_events.id
where 1=1
  and not rfd_financial_closings.isdeleted
  and not rfd_places.isdeleted
  and not rfd_organizations.isdeleted
  and not rfd_organizations.istest
  and not rfd_events.isdeleted
group by 1, 2, 3, 4, 5, 6, 7, 8, 9