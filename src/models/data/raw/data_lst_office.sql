{{
    config(
        enabled=true
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_lst_office') }}
    where 1=1
        {{ incremental_partition_where() }}
        and py_timestamp is not null
)
select
    id::int as id,
    {{ normalize_null_values('contenttypeid', '') }} as contenttypeid,
    {{ normalize_null_values('modified', 'datetime') }} as modified,
    {{ normalize_null_values('created', 'datetime') }} as created,
    {{ normalize_null_values('authorid', 'int') }} as authorid,
    {{ normalize_null_values('editorid', 'int') }} as editorid,
    {{ normalize_null_values('guid', '' )}} as guid,
    {{ normalize_null_values('zigoffice', '') }} as zigoffice,
    {{ normalize_null_values('zigofficelocation', '') }} as zigofficelocation,
    {{ normalize_null_values('pa_x00ed_s', '') }} as pa_x00ed_s,
    {{ normalize_null_values('regional', '') }} as regional,
    py_timestamp
from cte_table
where rnk = 1
