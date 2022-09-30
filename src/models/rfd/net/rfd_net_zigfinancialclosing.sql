{{
	config(
		materialized="table",
        tags=['daily']
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_py_zigfinancialclosing' %}

with cte_table as (
    select
        {{ normalize_null_values('date','datetime') }} as "date"
        , bartip::float as bartip
        , fee_ame::float as fee_ame
        , fee_app::float as fee_app
        , fee_pix::float as fee_pix
        , event_id
        , fee_uber::float as fee_uber
        , malezero::float as malezero
        , barincome::float as barincome
        , fee_bonus::float as fee_bonus
        , fee_ifood::float as fee_ifood
        , fee_rappi::float as fee_rappi
        , otherzero::float as otherzero
        , event_name
        , femalezero::float as femalezero
        , malepublic::float as malepublic
        , entrancetip::float as entrancetip
        , opensalepix::float as opensalepix
        , otherpublic::float as otherpublic
        , totalpublic::float as totalpublic
        , barincomeame::float as barincomeame
        , barincomeapp::float as barincomeapp
        , barincomepix::float as barincomepix
        , femalepublic::float as femalepublic
        , {{ normalize_null_values('paydates_fee','date') }} as paydates_fee
        , barincomecash::float as barincomecash
        , barincomeuber::float as barincomeuber
        , fee_barincome::float as fee_barincome
        , opensaledebit::float as opensaledebit
        , barincomedebit::float as barincomedebit
        , barincomeifood::float as barincomeifood
        , barincomerappi::float as barincomerappi
        , entranceincome::float as entranceincome
        , opensalecredit::float as opensalecredit
        , {{ normalize_null_values('paydates_debit','datetime') }} as paydates_debit
        , barincomecredit::float as barincomecredit
        , fee_anticipated::float as fee_anticipated
        , {{ normalize_null_values('paydates_credit','datetime') }} as paydates_credit
        , barincomevoucher::float as barincomevoucher
        , notusedrecharges::float as notusedrecharges
        , {{ normalize_null_values('paydates_amedate', 'datetime') }} as paydates_amedate
        , historicoenvio_id::float as historicoenvio_id
        , barincomezigdebit::float as barincomezigdebit
        , consumedrecharges::float as consumedrecharges
        , entranceincomeame::float as entranceincomeame
        , entranceincomeapp::float as entranceincomeapp
        , entranceincomepix::float as entranceincomepix
        , givenandusedbonus::float as givenandusedbonus
        , {{ normalize_null_values('paydates_uberdate', 'datetime') }} as paydates_uberdate
        , barincomedashboard::float as barincomedashboard
        , barincomepostevent::float as barincomepostevent
        , barincomezigcredit::float as barincomezigcredit
        , entranceincomecash::float as entranceincomecash
        , entranceincomeuber::float as entranceincomeuber
        , fee_deliveryonline::float as fee_deliveryonline
        , fee_entranceincome::float as fee_entranceincome
        , {{ normalize_null_values('paydates_ifooddate', 'datetime') }} as paydates_ifooddate
        , {{ normalize_null_values('paydates_rappidate', 'datetime') }} as paydates_rappidate
        , entranceincomedebit::float as entranceincomedebit
        , entranceincomeifood::float as entranceincomeifood
        , entranceincomerappi::float as entranceincomerappi
        , fee_expiredrecharge::float as fee_expiredrecharge
        , fee_zigmachinedebit::float as fee_zigmachinedebit
        , barincomeanticipated::float as barincomeanticipated
        , cardactivationsvalue::float as cardactivationsvalue
        , entranceincomecredit::float as entranceincomecredit
        , fee_zigmachinecredit::float as fee_zigmachinecredit
        , barminimumconsumption::float as barminimumconsumption
        , entranceincomevoucher::float as entranceincomevoucher
        , entranceincomezigdebit::float as entranceincomezigdebit
        , generalzigmachinedebit::float as generalzigmachinedebit
        , barincomedeliveryonline::float as barincomedeliveryonline
        , entranceincomedashboard::float as entranceincomedashboard
        , entranceincomepostevent::float as entranceincomepostevent
        , entranceincomezigcredit::float as entranceincomezigcredit
        , generalzigmachinecredit::float as generalzigmachinecredit
        , {{ normalize_null_values('paydates_expiredrecharge', 'datetime') }} as paydates_expiredrecharge
        , entranceincomeanticipated::float as entranceincomeanticipated
        , entranceminimumconsumption::float as entranceminimumconsumption
        , fee_anticipatedconsumption::float as fee_anticipatedconsumption
        , entranceincomereserveonline::float as entranceincomereserveonline
        , cardactivationcashdevolutions::float as cardactivationcashdevolutions
        , cardactivationproductdevolutions::float as cardactivationproductdevolutions
        , fee_clientintegratedmachinedebit::float as fee_clientintegratedmachinedebit
        , fee_clientintegratedmachinecredit::float as fee_clientintegratedmachinecredit
        , generalclientintegratedmachinedebit::float as generalclientintegratedmachinedebit
        , generalclientintegratedmachinecredit::float as generalclientintegratedmachinecredit
        , py_timestamp
        , rank() over(partition by "py_timestamp") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
