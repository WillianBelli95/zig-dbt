{{
	config(
		materialized="incremental",
		unique_key="placeid",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_place_configs' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by placeid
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
select placeid
	, rechargeexpiresin
	, rechargesaction
	, givesbonusforfirstppu
	, givesbonusforcardregister
	, givespromotionforfirstppu
	, ppuauthorizationvalue
	, rechargevalidplaces
	, pagarmesplitrecipient
	, bonuscomission
	, zigcomission
	, transactionwithplacecreditcomission
	, expirerechargecomission
	, rechargeremainingscomission
	, zigmachinecreditcomission
	, zigmachinedebitcomission
	, case checkuserage when 'true' then true else false end as checkuserage
	, smscost
	, cpfconsultcost
	, case blocktransactionswithoutcheckin when 'true' then true else false end as blocktransactionswithoutcheckin
	, reportmails
	, case blockminoralcoholconsumption when 'true' then true else false end as blockminoralcoholconsumption
	, case getuserdatainbackground when 'true' then true else false end as getuserdatainbackground
	, case hascustomizedcard when 'true' then true else false end as hascustomizedcard
	, case ishouse when 'true' then true else false end as ishouse
	, barincomecomission
	, entranceincomecomission
	, placeaccountid
	, zigaccountid
	, zigsupplierid
	, barminimumconsumptioncomission
	, entranceminimumconsumptioncomission
	, generalpassword
	, overridenplaceaccountid
	--, REGEXP_SUBSTR(split_part(everest, ',', 1), '[A-z0-9.:-]+') as everest_host
	--, split_part(everest, ',', 2) as everest_user
	--, split_part(everest, ',', 3) as everest_password
	--, split_part(everest, ',', 4) as everest_cnpj
	--, REGEXP_SUBSTR(split_part(everest, ',', 5), '[A-z0-9.:-]+') as everest_token
	, fixedfee
	, fixedfeeday
	, case zigfeeshouldbechargedindebit when 'true' then true else false end as zigfeeshouldbechargedindebit
	, debitdays
	, creditdays
	, preferredacquirer
	, minversion
	--, REGEXP_SUBSTR(split_part(fiscalprinters, ',', 1), '[A-z0-9.:-]+') as fiscalprinters_ip
	--, split_part(fiscalprinters, ',', 2) as fiscalprinters_name
	--, REGEXP_SUBSTR(split_part(fiscalprinters, ',', 1), '[A-z0-9.:-]+') as fiscalprinters_type
	, rappidays
	, rappicomission
	, rappicashdiscount
	, rappipercentagediscount
	, localserverip
	, rappitoken
	, monthlyzigfeecap
	, monthlyzigfeefloor
	, totemfee
	, totemcount
	, coala
	, case grabandgocanreceiveatbalcony when 'true' then true else false end as grabandgocanreceiveatbalcony
	, case grabandgocanreceiveatseat when 'true' then true else false end as grabandgocanreceiveatseat
	, ppulimitmultiplier
	, amedays
	, amecomission
	, deliveryonlinecomission
	, ifooddays
	, ifoodcomission
	, uberdays
	, ubercomission
	, pixcomission
	, consumptionobligationfiscal
	, contractnumber
	, cearafiscalip
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
