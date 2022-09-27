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
        /*and partition_0 = date_part(year, current_date)
        and partition_1 = date_part(month, current_date)
        and partition_2 = date_part(day, current_date)*/
)

select {{ normalize_null_values('intcodigocategoria', 'int') }} as intcodigocategoria
    , {{ normalize_null_values('vchdescricao', '') }} as vchdescricao
    , py_timestamp
from {{source('spectrum', 'lnd_py_categoriaproduto')}}
where 1=1
    /*and partition_0 = date_part(year, current_date)
    and partition_1 = date_part(month, current_date)
    and partition_2 = date_part(day, current_date)*/
    and py_timestamp = (select py_timestamp from cte_file)