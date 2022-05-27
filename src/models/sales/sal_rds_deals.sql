{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

{% set schema_name = 'spectrum' %}
{% set table_name = 'lnd_rds_deals' %}
{%- set custom_values_array_count = [1, 2, 3, 4, 5] -%}
{% set custom_values_array_keys = [
    ['625eff8c74fc44001739c325', 'previsao', 'text'],
    ['625eb60b489725000cb6d965', 'tipo_negocio', 'text'],
    ['62604d2a8821ab000d70242f', 'uf', 'text'],
    ['62680d5eff7c1d0016472866', 'publico_por_dia', 'int'],
    ['627186bdf01c60001c8d6cf0', 'tipo_lead', 'text'],
    ['62726c67c29a9d00145c8cfe', 'tipo_solucao', 'text']
] -%}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) rnk
    from {{source(schema_name, table_name)}} deals
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select id
    , "name"
    , amount_montly::float as amount_montly
    , amount_unique::float as amount_unique
    , created_at::datetime as created_at
    , updated_at::datetime as updated_at
    , json_extract_path_text( organization, 'id', true) as organization_id
    , json_extract_path_text( organization, 'name', true) as organization_name
    --, json_extract_path_text( organization, 'organization_segments', 'id', true) as organization_segments_id
    --, json_extract_path_text( organization, 'organization_segments', 'name', true) as organization_segments_name
    , json_extract_path_text( "user", 'id', true) as user_id
    , json_extract_path_text( "user", 'name', true) as user_name
    , json_extract_path_text( "user", 'nickname', true) as user_nickname
    , json_extract_path_text( deal_stage, 'id', true) as deal_stage_id
    , json_extract_path_text( deal_stage, 'name', true) as deal_stage_name
    , json_extract_path_text( deal_stage, 'nickname', true) as deal_stage_nickname
    , json_extract_path_text( deal_source, 'id', true) as deal_source_id
    , json_extract_path_text( deal_source, 'name', true) as deal_source_name
    , json_extract_path_text( campaign, 'id', true) as campaign_id
    , json_extract_path_text( campaign, 'name', true) as campaign_name
    , json_extract_path_text( deal_lost_reason, 'id', true) as deal_lost_reason_id
    , json_extract_path_text( deal_lost_reason, 'name', true) as deal_lost_reason_name
    {% for col in custom_values_array_keys -%}
    , case
        {% for count in custom_values_array_count -%}
        when json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'custom_field_id', true) = '{{ col[0] }}'
            then json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'value', true)::{{ col[2] }}
        {% endfor -%}
        else null
    end as {{ col[1] }}
    {% endfor -%}
    , dms_timestamp
from cte_table
where rnk = 1