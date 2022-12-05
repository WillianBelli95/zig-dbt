{{
	config(
		materialized="incremental",
		unique_key="movimentoambulante_id"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by movimentoambulante_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_movimento_ambulante')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select movimentoambulante_id::int as movimentoambulante_id
    , intcodigocliente::int as intcodigocliente
    , vchcodigoponto
    , vchloginoperador
    , vchserialterminal
    , intcodigocontrole::int as intcodigocontrole
    , {{ normalize_null_values('sdtdata', 'datetime') }} end as sdtdata
    , {{ normalize_null_values('sdtdatahora', 'datetime') }} end as sdtdatahora
    , tnystatus::int as tnystatus
    , numvalor::float as numvalor
    , tnytipomovimentoambulante::int as tnytipomovimentoambulante
    , vchrg
    , {{ normalize_null_values('idbag', 'int') }} end as idbag
    , {{ normalize_null_values('sdtdatahoraconfirmacao', 'datetime') }} end as sdtdatahoraconfirmacao
    , dtmcadastro::datetime as dtmcadastro
    , case bitconsignado when 'True' then true else false end as bitconsignado
    , vchdescricaotipomovimento
    , tnyordemexibicao::int as tnyordemexibicao
    , py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
