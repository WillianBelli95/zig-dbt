{{
	config(
		materialized="incremental",
        unique_key="id",
        tags=["daily"]
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by updated_at desc) as rnk
    from {{source('spectrum','lnd_snd_clientes')}}
    where 1=1
    {%- if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
    {%- endif %}
)
select id
    , id_legacy
    , "group"
    , name_contract
    , "name"
    , cnpj
    , "status"
    , "state"
    , city
    , "size"
    , stage
    , dt_stage
    , dt_register
    , industry
    , salesperson
    , json_extract_path_text(cs, 'id', true) as cs_id
    , json_extract_path_text(cs, 'name', true) as cs_name
    , json_extract_path_text(cs, 'username', true) as cs_username
    , json_extract_path_text(cs, 'email', true) as cs_email
    , json_extract_path_text(cs, 'registered_on', true) as cs_registered_on
    , json_extract_path_text(csm, 'id', true) as csm_id
    , json_extract_path_text(csm, 'name', true) as csm_name
    , json_extract_path_text(csm, 'username', true) as csm_username
    , json_extract_path_text(csm, 'email', true) as csm_email
    , json_extract_path_text(csm, 'registered_on', true) as csm_registered_on
    , sponsor
    , sponsor_phone
    , sponsor_email
    , dt_cancel
    , cancel_tag
    , cancel_description
    , badge
    , created_at
    , updated_at
    , custom_fields
from cte_table
where rnk = 1