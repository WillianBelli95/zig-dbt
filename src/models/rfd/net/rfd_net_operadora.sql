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
        and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
        and partition_1 = right('00' || date_part(month, current_date)::text, 2)
        and (
                right('00' || partition_2 = date_part(day, current_date)::text, 2)
                or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
            )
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
    and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
    and partition_1 = right('00' || date_part(month, current_date)::text, 2)
    and (
            right('00' || partition_2 = date_part(day, current_date)::text, 2)
            or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
        )
    and py_timestamp = (select py_timestamp from cte_file)