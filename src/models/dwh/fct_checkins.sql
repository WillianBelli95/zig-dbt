{{
    config(
        enabled=false,
        materialized='table'
    )
}}

with cte_checkins as (
    select users.sk_pbi_users, users.userid
        , client_struct.sk_pbi_organizations, client_struct.organizationid
        , client_struct.sk_pbi_places, client_struct.placeid
        , client_struct.sk_pbi_events, client_struct.eventid
        , client_struct.beginat
        , checkins.firstinteraction - interval '3 hours' as checkinat
        , client_struct.ishouse
        , row_number() over(partition by checkins.userid, client_struct.placeid order by checkins.firstinteraction asc) as rnk
        , checkins.id
        , row_number() over(order by checkins.id asc) as sk_pbi_checkins
    from {{ref('rfd_checkins')}} checkins
    join {{ref('dim_users')}} users on users.userid = checkins.userid
    join {{ref('cte_client_struct')}} client_struct using(eventid)
)
select id, sk_pbi_checkins
    , userid, sk_pbi_users
    , organizationid, sk_pbi_organizations
    , placeid, sk_pbi_places
    , eventid, sk_pbi_events
    , beginat
    , checkinat
    , ishouse
    , case rnk when 1 then true else false end as isfirstcheckin
from cte_checkins
