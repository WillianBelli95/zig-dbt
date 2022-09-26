{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum', 'lnd_py_produto')}}
    where 1=1
        and partition_0 = date_part(year, current_date)
        and partition_1 = date_part(month, current_date)
        and partition_2 = date_part(day, current_date)
)

select sntcodigooperadora::int as sntcodigooperadora
    , sntcodigoproduto::int as sntcodigoproduto
    , vchnomereduzido
    , vchnomeexpandido
    , vchmensagemhabilitacao
    , intvalidade::int as intvalidade
    , case bitprecovariavel when 'True' then true else false end as bitprecovariavel
    , numprecoface::float as numprecoface
    , numvalorbonus::float as numvalorbonus
    , case bitativo when 'True' then true else false end as bitativo
    , tnydiasestoqueideal::int as tnydiasestoqueideal
    , tipoproduto_id::int as tipoproduto_id
    , sntordemexibicao::float as sntordemexibicao
    , {{ normalize_null_values('vchcodigoprodutofornecedor', '')}} as vchcodigoprodutofornecedor
    , numvalormin::float as numvalormin
    , numvalormax::float as numvalormax
    , case bitonline when 'True' then true else false end as bitonline
    , {{ normalize_null_values('vchlegendacodigo', '') }} as vchlegendacodigo
    , tnydiaspontoressuprimento::int as tnydiaspontoressuprimento
    , case bitregional when 'True' then true else false end as bitregional
    , case bitnaorequertelefone when 'True' then true else false end as bitnaorequertelefone
    , {{ normalize_null_values('vchchavese', '') }} as vchchavese
    , {{ normalize_null_values('numpercbonus', 'float') }} as numpercbonus
    , {{ normalize_null_values('vchean', '') }} as vchean
    , {{ normalize_null_values('intqtddigitosproxy', 'int') }} as intqtddigitosproxy
    , {{ normalize_null_values('intqtddigitoscartao', 'int') }} as intqtddigitoscartao
    , {{ normalize_null_values('numtaxaativacao', 'float') }} as numtaxaativacao
    , {{ normalize_null_values('inttipocartao', 'int') }} as inttipocartao
    , case bitativacaoacesso when 'True' then true else false end as bitativacaoacesso
    , {{ normalize_null_values('numtarifa', 'float') }} as numtarifa
    , case bittarifainclusa when 'True' then true else false end as bittarifainclusa
    , {{ normalize_null_values('tnytipofluxo', 'int') }} as tnytipofluxo
    , case bitativogwcel when 'True' then true else false end as bitativogwcel
    , case bitdebito when 'True' then true else false end as bitdebito
    , {{ normalize_null_values('vchbin', '') }} as vchbin
    , case bitcartaocredito when 'True' then true else false end as bitcartaocredito
    , sntcodigoprodutousuario::int as sntcodigoprodutousuario
    , {{ normalize_null_values('vchmensagemproduto', '') }} as vchmensagemproduto
    , {{ normalize_null_values('numvalorcompra', 'float') }} as numvalorcompra
    , {{ normalize_null_values('intunidade', 'int') }} as intunidade
    , case bitsomenteestoque when 'True' then true else false end as bitsomenteestoque
    , {{ normalize_null_values('intcategoriaproduto', 'int') }} as intcategoriaproduto
    , {{ normalize_null_values('vchcor', '') }} as vchcor
    , case bitalcoolico when 'True' then true else false end as bitalcoolico
    , {{ normalize_null_values('sdtdatadisponivel', 'datetime') }} as sdtdatadisponivel
    , {{ normalize_null_values('fabricante_id', 'int') }} as fabricante_id
    , {{ normalize_null_values('vchcodigoprodutoparceiro', '') }} as vchcodigoprodutoparceiro
    , py_timestamp
from {{source('spectrum', 'lnd_py_produto')}}
where 1=1
    and partition_0 = date_part(year, current_date)
    and partition_1 = date_part(month, current_date)
    and partition_2 = date_part(day, current_date)
    and py_timestamp = (select py_timestamp from cte_file)