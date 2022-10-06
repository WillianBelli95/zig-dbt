{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum', 'lnd_py_concessionaria')}}
    where 1=1
        and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
        and partition_1 = right('00' || date_part(month, current_date)::text, 2)
        and (
                partition_2 = right('00' || date_part(day, current_date)::text, 2)
                or partition_2 = right('00' || date_part(day, current_date - interval '1 days')::text, 2)
            )
)

select
    {{ normalize_null_values('concessionaria_id', 'int') }} as concessionaria_id
    , {{ normalize_null_values('vchnome', '') }} as vchnome
    , {{ normalize_null_values('vchcodigoconcessionaria', '') }} as vchcodigoconcessionaria
    , {{ normalize_null_values('tipoconcessionaria_id', 'int') }} as tipoconcessionaria_id
    , {{ normalize_null_values('tnyfluxo', 'int') }} as tnyfluxo
    , {{ normalize_null_values('empresapainel_id', 'int') }} as empresapainel_id
    , {{ normalize_null_values('grupoconcessionaria_id', 'int') }} as grupoconcessionaria_id
    , {{ normalize_null_values('integradora_id', 'int') }} as integradora_id
    , {{ normalize_null_values('tnytracks', 'int') }} as tnytracks
    , {{ normalize_null_values('imagem_id', 'float') }} as imagem_id
    , {{ normalize_null_values('tnytipoexibicaoprodutos', 'int') }} as tnytipoexibicaoprodutos
    , {{ normalize_null_values('tnytipofonteimpressao', 'int') }} as tnytipofonteimpressao
    , case bitimprimecomprovante when 'True' then true else false end as bitimprimecomprovante
    , case bitingresso when 'True' then true else false end as bitingresso
    , case bitativo when 'True' then true else false end as bitativo
    , {{ normalize_null_values('pais_id', 'int') }} as pais_id
    , {{ normalize_null_values('tnytipoexibicaocardapio', 'int') }} as tnytipoexibicaocardapio
    , {{ normalize_null_values('tnyaplicativotipooperacaoponto', 'int') }} as tnyaplicativotipooperacaoponto
    , case bitcardapiodevolucaoproduto when 'True' then true else false end as bitcardapiodevolucaoproduto
    , case bitcardapiobonus when 'True' then true else false end as bitcardapiobonus
    , py_timestamp
from {{source('spectrum', 'lnd_py_concessionaria')}}
where 1=1
    and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
    and partition_1 = right('00' || date_part(month, current_date)::text, 2)
    and (
            partition_2 = right('00' || date_part(day, current_date)::text, 2)
            or partition_2 = right('00' || date_part(day, current_date - interval '1 days')::text, 2)
        )
    and py_timestamp = (select py_timestamp from cte_file)