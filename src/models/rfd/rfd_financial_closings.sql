{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_financial_closings')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
        {% endif %}
    {% endif %}

)
select id
	, createdat
	, createdby
	, case isdeleted when 'true' then true when 'false' then false else null end as isdeleted
	, "date"
	, "type"
	, cast(REGEXP_SUBSTR(split_part(fee, ',', 1), '[0-9.]+') || '0' as float) as fee_app
	, cast(split_part(fee, ',', 2) || '0' as float) as fee_inhouse
	, cast(split_part(fee, ',', 3) || '0' as float) as fee_expired_recharge
	, cast(split_part(fee, ',', 4) || '0' as float) as fee_card
	, cast(split_part(fee, ',', 5) || '0' as float) as fee_recharge_remainings
	, cast(split_part(fee, ',', 6) || '0' as float) as fee_zig_machine_credit
	, cast(split_part(fee, ',', 7) || '0' as float) as fee_zig_machine_debit
	, cast(split_part(fee, ',', 8) || '0' as float) as fee_debit_acquirer
	, cast(split_part(fee, ',', 9) || '0' as float) as fee_credit_acquirer
	, cast(split_part(fee, ',', 10) || '0' as float) as fee_bonus
	, cast(split_part(fee, ',', 11) || '0' as float) as fee_sms_cost
	, cast(split_part(fee, ',', 12) || '0' as float) as fee_cpf_consult_cost
	, case split_part(fee, ',', 13) when 'true' then true else 'false' end as has_customized_card
	, cast(split_part(fee, ',', 14) || '0' as float) as fee_bar_income
	, cast(split_part(fee, ',', 15) || '0' as float) as fee_entrance_income
	, cast(split_part(fee, ',', 16) || '0' as float) as fee_bar_minimum_consumption
	, cast(split_part(fee, ',', 17) || '0' as float) as fee_entrance_minimum_consumption
	, cast(split_part(fee, ',', 18) || '0' as float) as debit_days
	, cast(split_part(fee, ',', 19) || '0' as float) as credit_days
	, case split_part(fee, ',', 20) when 'true' then true else 'false' end as zig_should_be_charged_in_debit
	, cast(split_part(fee, ',', 21) || '0' as float) as fee_rappi
	, cast(split_part(fee, ',', 22) || '0' as float) as fee_ame
	, cast(split_part(fee, ',', 23) || '0' as float) as fee_delivery_online
	, cast(split_part(fee, ',', 24) || '0' as float) as fee_ifood
	, cast(split_part(fee, ',', 25) || '0' as float) as fee_uber
	, cast(REGEXP_SUBSTR(split_part(fee, ',', 26), '[0-9.]+') || '0' as float) as fee_pix
	, REGEXP_SUBSTR(split_part(paydates, ',', 1), '[0-9.:-]+')::datetime as pay_date_debit
	, split_part(paydates, ',', 1)::datetime as pay_date_credit
	, split_part(paydates, ',', 1)::datetime as pay_date_expired_recharge
	, split_part(paydates, ',', 1)::datetime as pay_date_fee
	, split_part(paydates, ',', 1)::datetime as pay_date_rappi
	, split_part(paydates, ',', 1)::datetime as pay_date_ame
	, split_part(paydates, ',', 1)::datetime as pay_date_ifood
	, REGEXP_SUBSTR(split_part(paydates, ',', 1), '[0-9.:-]+')::datetime as pay_date_uber
	, apptransactions
	, appcredittransactions
	, inhousetransactions
	, inhousefromotherevents
	, bonustransactions
	, minimumconsumptiontransactions
	, generalzigmachinecredit
	, generalzigmachinedebit 
	, notusedrecharges 
	, consumedrecharges 
	, totalrecharges
	, rechargesaction 
	, expiredrecharge
	, expiredrechargeid
	, smscharges 
	, cpfconsultcharges
	, eventid
	, placeid
	, organizationid
	, case reportsent when 'true' then true else false end as reportsent
	, cardactivationsvalue
	, case shouldbeupdated when 'true' then true else false end as shouldbeupdated
	, barincomecash 
	, barincomecredit 
	, barincomedebit 
	, barincomezigcredit 
	, barincomezigdebit 
	, barincomevoucher 
	, barincomedashboard 
	, barincomeanticipated 
	, barincomeapp 
	, barincomepostevent 
	, barincomerappi 
	, barincomeame 
	, barincomedeliveryonline 
	, barincomeifood 
	, barincomeuber 
	, barincomepix 
	, barincome
	, bartip 
	, entranceincomeapp 
	, entranceincomecash 
	, entranceincomecredit 
	, entranceincomedebit 
	, entranceincomezigcredit 
	, entranceincomezigdebit 
	, entranceincomevoucher 
	, entranceincomedashboard 
	, entranceincomeanticipated 
	, entranceincomepostevent
	, entranceincomerappi 
	, entranceincomeame
	, entranceincomeifood 
	, entranceincomeuber 
	, entranceincomepix 
	, entranceincome 
	, entrancetip 
	, barminimumconsumption 
	, entranceminimumconsumption
	, REGEXP_SUBSTR(split_part(billids, ',', 1), '[A-z0-9.:-]+') as bill_id_cash
	, split_part(billids, ',', 2) as bill_id_credit
	, split_part(billids, ',', 3) as bill_id_debit
	, split_part(billids, ',', 4) as bill_id_voucher
	, split_part(billids, ',', 5) as bill_id_dashboard
	, split_part(billids, ',', 6) as bill_id_antecipated
	, split_part(billids, ',', 7) as bill_id_post_event
	, split_part(billids, ',', 8) as bill_id_app_transactions
	, split_part(billids, ',', 9) as bill_id_app_credit_trnsactions
	, split_part(billids, ',', 10) as bill_id_inhouse_transactions
	, split_part(billids, ',', 11) as bill_id_inhose_from_other_events
	, split_part(billids, ',', 12) as bill_id_bonus_transactions
	, split_part(billids, ',', 13) as bill_id_general_zigmachine_credit
	, split_part(billids, ',', 14) as bill_id_general_zigmachine_debit
	, split_part(billids, ',', 15) as bill_id_not_used_recharges
	, split_part(billids, ',', 16) as bill_id_consumed_recharges
	, split_part(billids, ',', 17) as bill_id_card_activations_value
	, split_part(billids, ',', 18) as bill_id_bar_income
	, split_part(billids, ',', 19) as bill_id_entrance_income
	, split_part(billids, ',', 20) as bill_id_bar_minimum_consumption
	, split_part(billids, ',', 21) as bill_id_entrance_minimum_consumption
	, split_part(billids, ',', 22) as bill_id_card_activation_cash_devolutions
	, split_part(billids, ',', 23) as bill_id_card_activation_product_devolutions
	, REGEXP_SUBSTR(split_part(billids, ',', 24), '[A-z0-9.:-]+') as bill_id_rappi
	, malepublic
	, malezero
	, femalepublic 
	, femalezero 
	, otherpublic
	, otherzero 
	, totalpublic
	, cardactivationcashdevolutions 
	, cardactivationproductdevolutions 
	, case hasfiscalmodule when 'true' then true else false end as hasfiscalmodule
	, paidconsumptionobligation 
	, givenandusedbonus 
	, everestuploadtime 
	, dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
