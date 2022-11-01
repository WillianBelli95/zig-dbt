{% set custom_values_array_count = [0, 1, 2, 3, 4, 5] -%}
{% set custom_values_array_keys = [
    ['625eff8c74fc44001739c325', 'previsao', 'text'],
    ['625eb60b489725000cb6d965', 'tipo_negocio', 'text'],
    ['62604d2a8821ab000d70242f', 'uf', 'text'],
    ['62680d5eff7c1d0016472866', 'publico_por_dia', 'text'],
    ['627186bdf01c60001c8d6cf0', 'tipo_lead', 'text'],
    ['62726c67c29a9d00145c8cfe', 'tipo_solucao', 'text']
] -%}

with cte_table as (
    select *
        , rank() over(order by dms_timestamp desc) as rnk_1
        {% for col in custom_values_array_keys -%}
        , case
            {% for count in custom_values_array_count -%}
            when json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'custom_field_id', true) = '{{ col[0] }}'
                then json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'value', true)
            {% endfor -%}
            else null
        end as {{ col[1] }}
        {% endfor -%}
    from {{ ref('sal_rds_deals_raw') }} deals
)
, cte_table_2 as (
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
        , {{ normalize_null_values(col[1], col[2]) }} as {{ col[1] }}
        {% endfor -%}
        , case
                when json_extract_path_text( deal_source, 'name', true) in  ('Redes Sociais','Tráfego Direto','Busca Orgânica | Bing','Indicação Cliente','Busca Orgânica | Google','Referência | rdstation.com.br','Referência | netpdv.com.br','Referência | serpro.gov.br','Referência | linktr.ee','Referência | zigpay.com.br','Busca Orgânica | Yahoo','Social | Instagram','Busca Paga | Google','Busca Orgânica | DuckDuckGo','Referência | zig.fun','Busca Orgânica | DuckDuckGo','Referência | linktr.ee','Busca Paga | Google','Contato pelo Site','Referência | linktr.ee','Busca Orgânica | Bing','Referência | rdstation.com.br','Google e Outros Buscadores') then 'Reativo'
                    else 'Proativo'
                        end as tipold
        ,case
                when json_extract_path_text( "user", 'id', true) in ('628cd5307619f90017805788', '62bc98d8ccb493001853e718', '62bf2e8da841e3002419519b') then 'MX'
                    else 'BR'
                    end as pais
        ,  json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'emails',true),0),'email',true)  as email
        ,  json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'phones',true),0),'phone',true)  as phone
        , dms_timestamp
    from cte_table
    where rnk_1 = 1
)
select *
    ,case
        when user_id in ('632b2e4b504695000c68ba4c','632b370711649f00188ae5fa','632b27769e6520000d5cda56') then 'Inside Sales'
        when user_id in ('62693d263af76b0028a2641f') then 'Inside Sales - Eventos'
        else 'Sales'
    end as areacomercial
from cte_table_2

/*
with cte_table as (
    select *
        , rank() over(order by dms_timestamp desc) as rnk_1
        {% for col in custom_values_array_keys -%}
        , case
            {% for count in custom_values_array_count -%}
            when json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'custom_field_id', true) = '{{ col[0] }}'
                then json_extract_path_text(json_extract_array_element_text( deal_custom_fields, {{ count }} ), 'value', true)
            {% endfor -%}
            else null
        end as {{ col[1] }}
        {% endfor -%}
    from {{ ref('sal_rds_deals_raw') }} deals
)
,
cte_table_2 as (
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
    , {{ normalize_null_values(col[1], col[2]) }} as {{ col[1] }}
    {% endfor -%}
    , case
<<<<<<< HEAD
            when json_extract_path_text( deal_source, 'name', true) in  ('Redes Sociais','Tráfego Direto','Busca Orgânica | Bing','Indicação Cliente','Busca Orgânica | Google','Referência | rdstation.com.br','Referência | netpdv.com.br','Referência | serpro.gov.br','Referência | linktr.ee','Referência | zigpay.com.br','Busca Orgânica | Yahoo','Social | Instagram','Busca Paga | Google','Busca Orgânica | DuckDuckGo','Referência | zig.fun','Busca Orgânica | DuckDuckGo','Referência | linktr.ee','Busca Paga | Google','Contato pelo Site','Referência | linktr.ee','Busca Orgânica | Bing','Referência | rdstation.com.br','Google e Outros Buscadores') then 'Reativo'
        	    else 'Proativo'
                    end as tipold
    ,case
            when json_extract_path_text( "user", 'id', true) in ('628cd5307619f90017805788', '62bc98d8ccb493001853e718', '62bf2e8da841e3002419519b') then 'MX'
                else 'BR'
                end as pais
    
    ,  json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'emails',true),0),'email',true)  as email
    ,  json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_extract_array_element_text(contacts, 0),'phones',true),0),'phone',true)  as phone   
=======
        when json_extract_path_text( deal_source, 'name', true) in  ('Referência | zigpay.com.br','Referência | netpdv.com.br','Tráfego Direto','Referência | serpro.gov.br','Desconhecido','Feiras e Eventos','Redes Sociais','Busca Orgânica | Google') then 'Reativo'
        else 'Proativo'
    end as tipold
    ,case
        when json_extract_path_text( "user", 'id', true) in ('628cd5307619f90017805788', '62bc98d8ccb493001853e718', '62bf2e8da841e3002419519b') then 'MX'
        else 'BR'
    end as pais
>>>>>>> 1251f61b7f798dbfcb2f0ad36d3ae5b4606e6ad2
    , dms_timestamp
from cte_table
<<<<<<< HEAD
where rnk = 1
)

select *
        ,case when user_id in ('632b2e4b504695000c68ba4c','632b370711649f00188ae5fa','632b27769e6520000d5cda56') then 'Inside Sales'
              when user_id in ('62693d263af76b0028a2641f') then 'Inside Sales - Eventos'
        else 'Sales' end as areacomercial
from cte_table_2
=======
where rnk_1 = 1
*/
>>>>>>> 1251f61b7f798dbfcb2f0ad36d3ae5b4606e6ad2
