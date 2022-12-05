{{
    config(
        enabled=true
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_lst_users') }}
    where 1=1
        {{ incremental_partition_where() }}
        and py_timestamp is not null
)
select
    id::int as id,
    {{ normalize_null_values('title', '') }} as "user_name",
    {{ normalize_null_values('email', '') }} as user_email,
    {{ normalize_null_values('principaltype', '') }} as principaltype,
    {{ normalize_null_values('userprincipalname', '') }} as userprincipalname
from cte_table
where rnk = 1
