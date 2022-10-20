{{
    config(
        enabled=true
    )
}}

select *
from {{ source('spectrum', 'lnd_gcp_users_geolocation') }}