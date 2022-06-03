{{
	config(
		materialized="incremental",
		unique_key="dbt_id"
	)
}}

{% set dbt_id = "md5(id || json_extract_path_text( deal_stage, 'id', true))" %}
{% set schema_name = 'spectrum' %}
{% set table_name = 'lnd_rds_deals' %}

with cte_table as (
    select *
        , {{ dbt_id }} as dbt_id
        , row_number() over(partition by {{ dbt_id }} order by dms_timestamp desc) rnk
    from {{ ref('sal_rds_deals_raw') }} deals
    where 1=1
    {% if is_incremental() -%}
        and dms_timestamp::datetime >= (select max(dms_timestamp::datetime) from {{ this }})
    {% endif -%}
)
select {{ dbt_id }} as dbt_id
    , id as dealid
    , "name"
    , created_at::datetime as created_at
    , updated_at::datetime as updated_at
    , json_extract_path_text( deal_stage, 'id', true) as deal_stage_id
    , json_extract_path_text( deal_stage, 'name', true) as deal_stage_name
    , json_extract_path_text( deal_stage, 'nickname', true) as deal_stage_nickname
    , json_extract_path_text( "user", 'id', true) as user_id
    , json_extract_path_text( "user", 'name', true) as user_name
    , dms_timestamp
from cte_table
where rnk = 1