{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum', 'lnd_py_categoriaproduto')}}
    where 1=1
        and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
        and partition_1 = right('00' || date_part(month, current_date)::text, 2)
        and (
                right('00' || partition_2 = date_part(day, current_date)::text, 2)
                or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
            )
)

select {{ normalize_null_values('intcodigocategoria', 'int') }} as intcodigocategoria
    , {{ normalize_null_values('vchdescricao', '') }} as vchdescricao
    , py_timestamp
from {{source('spectrum', 'lnd_py_categoriaproduto')}}
where 1=1
    and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
    and partition_1 = right('00' || date_part(month, current_date)::text, 2)
    and (
            right('00' || partition_2 = date_part(day, current_date)::text, 2)
            or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
        )
    and py_timestamp = (select py_timestamp from cte_file)