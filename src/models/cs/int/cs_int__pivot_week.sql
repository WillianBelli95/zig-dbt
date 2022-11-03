{{
    config(
        enabled=true
    )
}}

{% set listagg_query %}
    select '\'' || listagg(distinct "date", '\',\'') within group (order by "date" asc) || '\''
    from {{ ref('calendario') }}
    where 1=1
        and "date" >= current_date - interval '7 days'
        and "date" < current_date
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

where tpv > 0 and not rfd_events.isdeleted and not rfd_organizations.istest and not rfd_financial_closings.isdeleted and not rfd_places.isdeleted
   
)


, cte_anterior as ( 
select place_id
      ,beginat
	  ,organizations_id
	  ,Estabelecimento
	  ,sum(tpv) as tpv 
from cte_tpv 	
where beginat between dateadd(day, -14, current_date)::date and dateadd(day, -8, current_date)::date
group by 1,2,3,4
)

, cte_last_week as (select place_id
      ,(beginat + interval '7 days')::date as beginat 
	  ,organizations_id
	  ,Estabelecimento
	  ,tpv 



from cte_anterior

)

, cte_pivot_table as (select cte_tpv.place_id
      ,cte_tpv.organizations_id
      ,cte_tpv.Estabelecimento
      ,cte_tpv.beginat
      ,sum(cte_tpv.tpv) as tpv_this_week
      ,sum(cte_last_week.tpv) as tpv_last_week
      ,(sum(cte_tpv.tpv)/sum(cte_last_week.tpv))-1::float as variation 

from cte_tpv
join cte_last_week on cte_last_week.place_id = cte_tpv.place_id
                and cte_last_week.organizations_id = cte_tpv.organizations_id

group by 1,2,3,4
)



select * from cte_pivot_table

pivot(
    sum(tpv) for beginat in ({{ pivot_columns }})
) piv

