{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum', 'lnd_py_operadora')}}
    where 1=1
        /*and partition_0 = date_part(year, current_date)
        and partition_1 = date_part(month, current_date)
        and partition_2 = date_part(day, current_date)*/
)

select
    {{ normalize_null_values('sntcodigooperadora', 'int') }} as sntcodigooperadora
    , {{ normalize_null_values('vchnome', '') }} as vchnome
    , bitativo
    , {{ normalize_null_values('sdtdataatualizacao', 'datetime') }} as sdtdataatualizacao
    , {{ normalize_null_values('vchmascaralote', '') }} as vchmascaralote
    , {{ normalize_null_values('vchmascaraserie', '') }} as vchmascaraserie
    , {{ normalize_null_values('concessionaria_id', 'int') }} as concessionaria_id
    , {{ normalize_null_values('fornecedorcredito_id', 'float') }} as fornecedorcredito_id
    , case bitpermitevendamb when 'True' then true else false end as bitpermitevendamb
    , {{ normalize_null_values('intqtddigitos', 'int') }} as intqtddigitos
    , {{ normalize_null_values('vchcodigofilial', '') }} as vchcodigofilial
    , {{ normalize_null_values('intqtddigitosdv', 'int') }} as intqtddigitosdv
    , {{ normalize_null_values('vchcodigoemissora', '') }} as vchcodigoemissora
    , {{ normalize_null_values('tnyordemexibicao', 'int') }} as tnyordemexibicao
    , py_timestamp
from {{source('spectrum', 'lnd_py_operadora')}}
where 1=1
    /*and partition_0 = date_part(year, current_date)
    and partition_1 = date_part(month, current_date)
    and partition_2 = date_part(day, current_date)*/
    and py_timestamp = (select py_timestamp from cte_file)