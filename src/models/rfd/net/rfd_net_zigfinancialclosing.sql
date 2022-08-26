{{
	config(
		materialized="table"
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_net_abt_zigfinancialclosing' %}

with cte_table as (
    select
        date::datetime as "date"
        , bartip
        , fee_ame
        , fee_app
        , fee_pix
        , event_id
        , fee_uber
        , malezero
        , barincome
        , fee_bonus
        , fee_ifood
        , fee_rappi
        , otherzero
        , event_name
        , femalezero
        , malepublic
        , entrancetip
        , opensalepix
        , otherpublic
        , totalpublic
        , barincomeame
        , barincomeapp
        , barincomepix
        , femalepublic
        , paydates_fee::date as paydates_fee
        , barincomecash
        , barincomeuber
        , fee_barincome
        , opensaledebit
        , barincomedebit
        , barincomeifood
        , barincomerappi
        , entranceincome
        , opensalecredit
        , paydates_debit::datetime as paydates_debit
        , barincomecredit
        , fee_anticipated
        , paydates_credit::datetime as paydates_credit
        , barincomevoucher
        , notusedrecharges
        , paydates_amedate::datetime as paydates_amedate
        , historicoenvio_id
        , barincomezigdebit
        , consumedrecharges
        , entranceincomeame
        , entranceincomeapp
        , entranceincomepix
        , givenandusedbonus
        , paydates_uberdate::datetime as paydates_uberdate
        , barincomedashboard
        , barincomepostevent
        , barincomezigcredit
        , entranceincomecash
        , entranceincomeuber
        , fee_deliveryonline
        , fee_entranceincome
        , paydates_ifooddate::datetime as paydates_ifooddate
        , paydates_rappidate::datetime as paydates_rappidate
        , entranceincomedebit
        , entranceincomeifood
        , entranceincomerappi
        , fee_expiredrecharge
        , fee_zigmachinedebit
        , barincomeanticipated
        , cardactivationsvalue
        , entranceincomecredit
        , fee_zigmachinecredit
        , barminimumconsumption
        , entranceincomevoucher
        , entranceincomezigdebit
        , generalzigmachinedebit
        , barincomedeliveryonline
        , entranceincomedashboard
        , entranceincomepostevent
        , entranceincomezigcredit
        , generalzigmachinecredit
        , paydates_expiredrecharge::datetime as paydates_expiredrecharge
        , entranceincomeanticipated
        , entranceminimumconsumption
        , fee_anticipatedconsumption
        , entranceincomereserveonline
        , cardactivationcashdevolutions
        , cardactivationproductdevolutions
        , fee_clientintegratedmachinedebit
        , fee_clientintegratedmachinecredit
        , generalclientintegratedmachinedebit
        , generalclientintegratedmachinecredit
        , _airbyte_ab_id
        , _airbyte_emitted_at
        , rank() over(partition by "_airbyte_emitted_at") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
