{{
    config(
        enabled=true
    )
}}

{% set listagg_query %}
    select '\'' || listagg(distinct "date", '\',\'') within group (order by "date" asc) || '\''
    from {{ ref('calendario') }}
    where 1=1
            and "date" >= current_date - interval '14 days'
            and "date" <= current_date -  interval '8 days'

{% endset %}

{% set results = run_query(listagg_query) %}

{% if execute %}
    {% set pivot_columns = results.columns[0][0] %}
{% else %}
    {% set pivot_columns = [] %}
{% endif %}

with cte_pivot_table as  (select rfd_events.placeid as place_id
	, (rfd_events.beginat - interval '3 hours')::date as beginat
	,(rfd_financial_closings.barincome + rfd_financial_closings.entranceincome + rfd_financial_closings.barminimumconsumption)::float/100  as tpv
	,rfd_places.name as Estabelecimento
	,rfd_organizations.id as organizations_id

from {{ref('rfd_events')}}
join {{ref('rfd_financial_closings')}} on rfd_events.id = rfd_financial_closings.eventid
join {{ref('rfd_places')}} on rfd_events.placeid = rfd.rfd_places.id
join {{ref('rfd_organizations')}} on rfd.rfd_places.organizationid = rfd.rfd_organizations.id 

where tpv > 0 and not rfd_events.isdeleted and not rfd_organizations.istest 
      and beginat between dateadd(day, -14, current_date)::date and dateadd(day, -8, current_date)::date
)
select * from cte_pivot_table

pivot(
    sum(tpv) for beginat in ({{ pivot_columns }})
) piv

