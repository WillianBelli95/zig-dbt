{{
	config(
		materialized="incremental"
	)
}}

select *
from {{source('spectrum','lnd_net_conferencia_adquirencia')}}
{% if is_incremental() %}
    where (partition_0 + '-' + partition_1 + '-' + partition_2)::date > (
        select max((partition_0 + '-' + partition_1 + '-' + partition_2)::date) from {{ this }}
        )
{% endif %}
