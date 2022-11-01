{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

{%- set text_columns = [
    'last_name',
    'mother_name',
    'father_name',
    'alternative_email',
    'phone',
    'cellphone',
    'registration',
    'gender',
    'natural_from_state_uf',
    'natural_from_city_name',
    'marital_status_id'
] -%}

{% set docs_columns = [
    'cpf',
    'rg',
    'pis'
] %}

with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_con_colaborador_full_info')}}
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
    , "name" || ' ' || "last_name" as full_name
    , "name"
    , email
    {% for col in text_columns -%}
    , {{ normalize_null_values(col, '') }} as {{ col }}
    {% endfor -%}
    , {{ normalize_null_values('case when length(birth_date) < 10 then null else birth_date end', 'date') }} as birth_date
    , {{ normalize_null_values('hiring_date', 'date') }} as hiring_date
    , fn.aes_encrypt(salary, 'pplConEmployeeInfoSalary123456@#') as salary
    , case first_job when 'True' then true else false end as first_job
    {% for col in docs_columns -%}
    , regexp_replace(json_extract_path_text(documents, '{{ col }}'), '([^0-9])', '', 1, 'ip') as {{ col }}
    {% endfor -%}
    , json_extract_path_text(department, 'id', true) as department_id
    , json_extract_path_text(department, 'name', true) as department_name
    , json_extract_path_text(job, 'id', true) as job_id
    , json_extract_path_text(job, 'name', true) as job_name
    , {{ normalize_null_values("json_extract_path_text(dismissal, 'date', true)", 'date') }} as dismissal_date
    , {{ normalize_null_values("json_extract_path_text(cost_center, 'id', true)", '') }} as cost_center_id
    , {{ normalize_null_values("json_extract_path_text(cost_center, 'name', true)", '') }} as cost_center_name
    , {{ normalize_null_values("json_extract_path_text(relationship, 'name', true)", '') }} as relationship_name
	, py_timestamp
from cte_table
where rnk = 1