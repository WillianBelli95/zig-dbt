{{
	config(
		materialized="incremental",
		unique_key="dms_id"
	)
}}

{%- set dms_id = 'md5(id || salary)' -%}

with cte_table as (
    select id
        , {{ dms_id }} as dms_id
        , json_extract_path_text(documents, 'pis') as pis
        , json_extract_path_text(documents, 'cpf') as cpf
        , fn.aes_encrypt(salary, 'pplConEmployeeInfoSalary123456@#') as salary
        , py_timestamp::date as "date"
        , py_timestamp
        , row_number() over(partition by {{ dms_id }} order by py_timestamp asc) as rnk
    from {{source('spectrum','lnd_con_colaborador_full_info')}}
    where 1=1
    {%- if is_incremental() %}
        {%- if get_start_run_hour() == 0 %}
        and ((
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
        ))
        {%- else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {%- endif %}
    {%- endif %}
)
select id
    , dms_id
    , pis
    , cpf
    , salary
    , case
        when lag("date", 1) over(partition by id order by py_timestamp asc) is null then '2010-01-01'::date
        else "date"
    end as from_date
    , lead("date", 1) over(partition by id order by py_timestamp asc) - interval '1 days' as to_date
from cte_table
where rnk = 1