{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

{%- set text_columns = [
    'registration_number',
    'cpf',
    'main_phone_number',
    'qrcode',
    'gender',
    'race',
    'marital_status',
    'instruction_level',
    'mothers_name',
    'fathers_name',
    'alternative_phone_number',
    'alternative_email',
    'birth_city',
    'birth_state',
    'birth_country',
    'foreign_arrival_date',
    'foreign_visa_type',
    'disabilities_observation',
    'observation',
    'address',
    'foreign_address',
    'face_id',
    'configuration_id',
    'whats_app_number'
] -%}

{%- set boolean_columns = [
    'is_clt',
    'is_retired',
    'has_time_cards',
    'is_foreign',
    'foreign_is_married_brazilian',
    'foreign_has_brazilian_children',
    'is_physical_disabled',
    'is_blind',
    'is_deaf',
    'is_mental_disabled',
    'is_poor_intellectual',
    'is_rehabilitated',
    'use_qrcode',
    'use_face_detection',
    'daylight_saving_time',
    'geolocation_enabled',
    'active',
    'is_team_leader'
] -%}

with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_ptm_employees')}}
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
)
select id
    , (timestamp 'epoch' + (created_at::int) * interval '1 second') as created_at
    , (timestamp 'epoch' + (updated_at::int) * interval '1 second') as updated_at
    , "login"
    , "name"
    , first_name
    , last_name
    , email
    , replace(replace({{ normalize_null_values('nis', '') }}, '.', ''), '-', '') as nis
    , time_card_source
    , case
        when admission_date = 'null' then null
        else (substring(admission_date, 7, 4) || '-' || substring(admission_date, 4, 2) || '-' || substring(admission_date, 1, 2))::date
    end as admission_date
    , case
        when initial_date = 'null' then null
        else (substring(initial_date, 7, 4) || '-' || substring(initial_date, 4, 2) || '-' || substring(initial_date, 1, 2))::date
    end as initial_date
    , {{ normalize_null_values('last_synchronization', 'datetime') }} as last_synchronization
    {% for b_col in boolean_columns -%}
        , case {{ b_col }} when 'True' then true else false end as {{ b_col }}
    {% endfor -%}
    {% for t_col in text_columns -%}
        , {{ normalize_null_values( t_col, '') }} as {{ t_col }}
    {% endfor -%}
	, py_timestamp
from cte_table
where rnk = 1
