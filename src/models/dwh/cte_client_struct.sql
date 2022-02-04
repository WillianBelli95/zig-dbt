{{
    config(
        materialized='incremental',
        unique_key="eventid",
        enabled=false
    )
}}

{% if get_exec_hour() == 6 %}

    select organizations.sk_pbi_organizations
        , organizations."name" as organization_name
        , organizations.organizationid
        , places.sk_pbi_places
        , places."name" as place_name
        , places.placeid
        , places.ishouse
        , events.sk_pbi_events
        , events.beginat
        , events.eventid
    from {{ref('dim_organizations')}} as organizations
    join {{ref('dim_places')}} as places on organizations.organizationid = places.organizationid
    join {{ref('dim_events')}} as events on places.placeid = events.placeid
    --where organizations.organizationid = 'dc5f96ba-7483-46f0-83ae-7c93df559300'

{% else %}

    select *
    from {{ this }}

{% endif %}