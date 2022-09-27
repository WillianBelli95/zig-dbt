{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum', 'lnd_py_operadorcliente')}}
    where 1=1
        /*and partition_0 = date_part(year, current_date)
        and partition_1 = date_part(month, current_date)
        and partition_2 = date_part(day, current_date)*/
)

select
    {{ normalize_null_values('vchloginoperador', '') }} as vchloginoperador
    , {{ normalize_null_values('sntcodigoempresa', 'int') }} as sntcodigoempresa
    , {{ normalize_null_values('intcodigocliente', 'int') }} as intcodigocliente
    , {{ normalize_null_values('vchcodigoponto', '') }} as vchcodigoponto
    , {{ normalize_null_values('vchsenha', '') }} as vchsenha
    , case bitativo when 'True' then true else false end as bitativo
    , {{ normalize_null_values('vchnome', '') }} as vchnome
    , {{ normalize_null_values('chrcpf', '') }} as chrcpf
    , {{ normalize_null_values('tnyperfil', 'int') }} as tnyperfil
    , py_timestamp
from {{source('spectrum', 'lnd_py_operadorcliente')}}
where 1=1
    /*and partition_0 = date_part(year, current_date)
    and partition_1 = date_part(month, current_date)
    and partition_2 = date_part(day, current_date)*/
    and py_timestamp = (select py_timestamp from cte_file)