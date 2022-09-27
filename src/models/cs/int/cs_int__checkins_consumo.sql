{{
    config(
        materialized="incremental",
        unique_key="dbt_id",
        tags=["daily"]
    )
}}

with cte_checkins as (
    select
        md5(rfd_checkins.id || rfd_users.id) as dbt_id
		,rfd_checkins.id as checkin_id
		,rfd_users.id as user_id 
        ,rfd_users.name as user_name
        ,cpf
        ,phone
        ,(rfd_events.beginat - interval '3 hours')::date as beginat
        ,(rfd_checkins.firstinteraction - interval '3 hours') as firstinteraction
        ,(rfd_checkins.checkouttime - interval '3 hours') as checkouttime
        ,rfd_checkins.eventid as eventid
        ,rfd_checkins.placeid as place_id
        ,rfd_places.organizationid as organizationid
        ,rfd_places.name as place_name
    from
        {{ref('rfd_checkins')}} as rfd_checkins
    join
        {{ref('rfd_events')}} as rfd_events on rfd_checkins.eventid = rfd_events.id
    join
        {{ref('rfd_users')}} as rfd_users on rfd_checkins.userid = rfd_users.id 
    join
        {{ref('rfd_places')}} as rfd_places on rfd_places.id = rfd_checkins.placeid
    where 1=1
    {% if is_incremental() -%}
        and rfd_events.beginat >= current_date - interval '1 days'
    {% endif %}
)
, cte_consumption as (
    select
        rfd_buyer_payments.eventid,
        rfd_buyer_payments.userid,
        (sum(rfd_buyer_payments.value)::float)/100 as total_value					
    from
        {{ref('rfd_buyer_payments')}}
    join
        cte_checkins on cte_checkins.eventid = rfd_buyer_payments.eventid
    where
        not rfd_buyer_payments.isrefunded
        and rfd_buyer_payments.paid
    group by
        1,2
)
select
    dbt_id
    ,place_name
    ,cte_checkins.place_id
    ,cte_checkins.organizationid
    ,cte_checkins.user_id
    ,cte_checkins.checkin_id
    ,cte_checkins.user_name
    ,cte_checkins.cpf
    ,cte_checkins.phone
    ,cte_checkins.beginat
    ,firstinteraction
    ,checkouttime
    ,coalesce(cte_consumption.total_value, 0) as total_value
from
    cte_checkins
left join
    cte_consumption on cte_checkins.eventid = cte_consumption.eventid and cte_checkins.user_id = cte_consumption.userid
order by
    beginat desc 