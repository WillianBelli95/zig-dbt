{{
    config(
        materialized="incremental",
        unique_key='semana'
    )
}}

with cte_table as (
    select *
    from {{ ref('sal_rds_deals') }} deals
    where 1=1
    {% if is_incremental() %}
        and created_at >= date_trunc('week', current_date)
    {% endif %}
)
select date_trunc('week', created_at) as semana,
    count(id) as num_leads,
    getdate() as dms_timestamp
from cte_table
group by 1
