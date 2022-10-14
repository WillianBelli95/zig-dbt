select *
from {{ source('spectrum', 'lnd_gcp_places_geolocation') }}