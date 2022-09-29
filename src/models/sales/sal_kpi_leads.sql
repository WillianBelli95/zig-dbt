{{
    config(
        materialized="incremental",
        unique_key="dia"
    )
}}

with cte_table as (
    select *
    from {{ ref('sal_rds_deals') }} deals
    where 1=1
    {% if is_incremental() %}
        and created_at >= date_trunc('day', current_date)
    {% endif %}
)
select CAST(created_at AS DATE) as dia,
    count(id) as num_leads,
    date_trunc('week', created_at) as semana,
    getdate() as dms_timestamp

from cte_table
group by 1,3
order by 1

