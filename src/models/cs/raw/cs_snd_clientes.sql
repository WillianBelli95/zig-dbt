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
    , {{ normalize_null_values('"group"', '')}} as "group"
    , name_contract
    , "name"
    , {{ normalize_null_values('cnpj', '')}} as cnpj
    , "status"
    , "state"
    , city
    , {{ normalize_null_values('size', '')}} as "size"
    , {{ normalize_null_values('stage', '')}} as stage
    , {{ normalize_null_values('dt_stage', 'date')}} as dt_stage
    , {{ normalize_null_values('dt_register', 'date')}} as dt_register
    , {{ normalize_null_values('industry', '')}} as industry
    , {{ normalize_null_values('salesperson', '')}} as salesperson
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
    , {{ normalize_null_values('sponsor', '')}} as sponsor
    , {{ normalize_null_values('sponsor_phone', '')}} as sponsor_phone
    , {{ normalize_null_values('sponsor_email', '')}} as sponsor_email
    , {{ normalize_null_values('dt_cancel', 'date')}} as dt_cancel
    , {{ normalize_null_values('cancel_tag', '')}} as cancel_tag
    , {{ normalize_null_values('cancel_description', '')}} as cancel_description
    , badge
    , created_at
    , updated_at
    , custom_fields
from cte_table
where rnk = 1