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
        and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
        and partition_1 = right('00' || date_part(month, current_date)::text, 2)
        and (
                right('00' || partition_2 = date_part(day, current_date)::text, 2)
                or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
            )
)

select {{ normalize_null_values('sntcodigooperadora','int') }} as sntcodigooperadora
    , {{ normalize_null_values('sntcodigoproduto','int') }} as sntcodigoproduto
    , vchnomereduzido
    , vchnomeexpandido
    , vchmensagemhabilitacao
    , {{ normalize_null_values('intvalidade','int') }} as intvalidade
    , case bitprecovariavel when 'True' then true else false end as bitprecovariavel
    , {{ normalize_null_values('numprecoface','float') }} as numprecoface
    , {{ normalize_null_values('numvalorbonus','float') }} as numvalorbonus
    , case bitativo when 'True' then true else false end as bitativo
    , {{ normalize_null_values('tnydiasestoqueideal','int') }} as tnydiasestoqueideal
    , {{ normalize_null_values('tipoproduto_id','int') }} as tipoproduto_id
    , {{ normalize_null_values('sntordemexibicao','float') }} as sntordemexibicao
    , {{ normalize_null_values('vchcodigoprodutofornecedor', '')}} as vchcodigoprodutofornecedor
    , {{ normalize_null_values('numvalormin','float') }} as numvalormin
    , {{ normalize_null_values('numvalormax','float') }} as numvalormax
    , case bitonline when 'True' then true else false end as bitonline
    , {{ normalize_null_values('vchlegendacodigo', '') }} as vchlegendacodigo
    , {{ normalize_null_values('tnydiaspontoressuprimento','int') }} as tnydiaspontoressuprimento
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
    , {{ normalize_null_values('sntcodigoprodutousuario','int') }} as sntcodigoprodutousuario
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
    and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
    and partition_1 = right('00' || date_part(month, current_date)::text, 2)
    and (
            right('00' || partition_2 = date_part(day, current_date)::text, 2)
            or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
        )
    and py_timestamp = (select py_timestamp from cte_file)