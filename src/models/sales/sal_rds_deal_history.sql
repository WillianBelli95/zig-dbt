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
    from {{source(schema_name, table_name)}} deals
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
),

cte_table_2 as (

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
     , json_extract_path_text( deal_source, 'id', true) as deal_source_id
    , json_extract_path_text( deal_source, 'name', true) as deal_source_name
    , case
            when json_extract_path_text( deal_source, 'name', true) in  ('Redes Sociais','Tráfego Direto','Busca Orgânica | Bing','Indicação Cliente','Busca Orgânica | Google','Referência | rdstation.com.br','Referência | netpdv.com.br','Referência | serpro.gov.br','Referência | linktr.ee','Referência | zigpay.com.br','Busca Orgânica | Yahoo','Social | Instagram','Busca Paga | Google','Busca Orgânica | DuckDuckGo','Referência | zig.fun','Busca Orgânica | DuckDuckGo','Referência | linktr.ee','Busca Paga | Google','Contato pelo Site','Referência | linktr.ee','Busca Orgânica | Bing','Referência | rdstation.com.br','Google e Outros Buscadores') then 'Reativo'
        	    else 'Proativo'
                    end as tipold
    ,case
            when json_extract_path_text( "user", 'id', true) in ('628cd5307619f90017805788', '62bc98d8ccb493001853e718', '62bf2e8da841e3002419519b') then 'MX'
                else 'BR'
                end as pais
    , json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'emails',true),0),'email',true)  as email
    , json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'phones',true),0),'phone',true)  as phone
    , dms_timestamp
from cte_table
where rnk = 1
)

select *

    
    ,case when user_id in ('632b2e4b504695000c68ba4c','632b370711649f00188ae5fa','632b27769e6520000d5cda56') then 'Inside Sales'
              when user_id in ('62693d263af76b0028a2641f') then 'Inside Sales - Eventos'
        else 'Sales' end as areacomercial
from cte_table_2