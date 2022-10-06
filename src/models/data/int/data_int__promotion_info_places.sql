{{
    config(
        materialized="incremental",
        unique_key="dbt_id"
    )
}}

select
    rfd_promotion_infos.id as promotioninfoid,
    replace(replace(split_part(rfd_promotion_infos.placeids, ',', (data_int__zero_to_n.num + 1)::int), '{', ''), '}', '') as placeid,
    dms_timestamp::datetime as dms_timestamp,
    md5(promotioninfoid || placeid) as dbt_id
from
    {{ ref('rfd_promotion_infos') }},
    (select num from {{ ref('data_int__zero_to_n') }}  where num < 150) as data_int__zero_to_n
where
    data_int__zero_to_n.num < get_array_length(split_to_array(replace(replace(rfd_promotion_infos.placeids, '{', ''), '}', ''), ','))
    {% if is_incremental() %}
    and rfd_promotion_infos.dms_timestamp::datetime >= (select max(dms_timestamp) from {{ this }})
    {% endif %}