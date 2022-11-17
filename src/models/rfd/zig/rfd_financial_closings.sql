{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_financial_closings' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by
                dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select id
	, createdat
	, createdby
	, case isdeleted when 'true' then true when 'false' then false else null end as isdeleted
	, "date"
	, "type"
	, case replace(replace(split_part(fee, ',',  1), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  1), '(', ''), ')', '')::float end as fee_app
	, case replace(replace(split_part(fee, ',',  2), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  2), '(', ''), ')', '')::float end as fee_inhouse
	, case replace(replace(split_part(fee, ',',  3), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  3), '(', ''), ')', '')::float end as fee_expired_recharge
	, case replace(replace(split_part(fee, ',',  4), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  4), '(', ''), ')', '')::float end as fee_card
	, case replace(replace(split_part(fee, ',',  5), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  5), '(', ''), ')', '')::float end as fee_recharge_remainings
	, case replace(replace(split_part(fee, ',',  6), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  6), '(', ''), ')', '')::float end as fee_zig_machine_credit
	, case replace(replace(split_part(fee, ',',  7), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  7), '(', ''), ')', '')::float end as fee_zig_machine_debit
	, case replace(replace(split_part(fee, ',',  8), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  8), '(', ''), ')', '')::float end as fee_debit_acquirer
	, case replace(replace(split_part(fee, ',',  9), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',',  9), '(', ''), ')', '')::float end as fee_credit_acquirer
	, case replace(replace(split_part(fee, ',', 10), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 10), '(', ''), ')', '')::float end as fee_bonus
	, case replace(replace(split_part(fee, ',', 11), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 11), '(', ''), ')', '')::float end as fee_sms_cost
	, case replace(replace(split_part(fee, ',', 12), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 12), '(', ''), ')', '')::float end as fee_cpf_consult_cost
	, case replace(replace(split_part(fee, ',', 13), '(', ''), ')', '') when 't' then true else false end as has_customized_card
	, case replace(replace(split_part(fee, ',', 14), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 14), '(', ''), ')', '')::float end as fee_bar_income
	, case replace(replace(split_part(fee, ',', 15), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 15), '(', ''), ')', '')::float end as fee_entrance_income
	, case replace(replace(split_part(fee, ',', 16), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 16), '(', ''), ')', '')::float end as fee_bar_minimum_consumption
	, case replace(replace(split_part(fee, ',', 17), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 17), '(', ''), ')', '')::float end as fee_entrance_minimum_consumption
	, case replace(replace(split_part(fee, ',', 18), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 18), '(', ''), ')', '')::float end as debit_days
	, case replace(replace(split_part(fee, ',', 19), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 19), '(', ''), ')', '')::float end as credit_days
	, case replace(replace(split_part(fee, ',', 20), '(', ''), ')', '') when 't' then true else false end as zig_should_be_charged_in_debit
	, case replace(replace(split_part(fee, ',', 21), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 21), '(', ''), ')', '')::float end as fee_rappi
	, case replace(replace(split_part(fee, ',', 22), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 22), '(', ''), ')', '')::float end as fee_ame
	, case replace(replace(split_part(fee, ',', 23), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 23), '(', ''), ')', '')::float end as fee_delivery_online
	, case replace(replace(split_part(fee, ',', 24), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 24), '(', ''), ')', '')::float end as fee_ifood
	, case replace(replace(split_part(fee, ',', 25), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 25), '(', ''), ')', '')::float end as fee_uber
	, case replace(replace(split_part(fee, ',', 26), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 26), '(', ''), ')', '')::float end as fee_pix
	, case replace(replace(split_part(fee, ',', 27), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 27), '(', ''), ')', '')::float end as fee_reserve_online
	, case replace(replace(split_part(fee, ',', 28), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 28), '(', ''), ')', '')::float end as fee_client_integrated_machine_credit
	, case replace(replace(split_part(fee, ',', 29), '(', ''), ')', '') when '' then 0::float else replace(replace(split_part(fee, ',', 29), '(', ''), ')', '')::float end as fee_client_integrated_machine_debit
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
	, entranceIncomeReserveOnline
	, grossProductSold
	, discountProductSold
	, grossEntranceSold
	, discountEntranceSold
	, grossZigCardSold
	, discountZigCardSold
	, grossCouvertSold
	, discountCouvertSold
	, manualInvoiceProductsValue
	, manualInvoiceTipsValue
	, eventEntranceConsumptionUsed
	, paidNotSyncTransactions
	, rechargeBalance
	, remainingConsumptionObligation
	, openSaleCredit
	, openSaleDebit
	, openSalePix
	, generalClientIntegratedMachineCredit
	, generalClientIntegratedMachineDebit
	, terminals
	, dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
