{{
	config(
		materialized="table",
        tags=["daily", "netpdv"]
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_py_historicoenvio' %}

with cte_table as (
    select
        sdtdata::datetime::date as sdtdata
        , {{ normalize_null_values('vchobservacao', '') }} as vchobservacao
        , tnystatusenvio::int as tnystatusenvio
        , vchcodigounico
        , {{ normalize_null_values('vchnomearquivo', '') }} as vchnomearquivo
        , intcodigocliente::int as intcodigocliente
        , sdtdatahoraenvio::datetime as sdtdatahoraenvio
        , sntcodigoempresa::int sntcodigoempresa
        , historicoenvio_id::int historicoenvio_id
        , tnysistemaintegracao::int tnysistemaintegracao
        , {{ normalize_null_values('historicoenvio_pai_id', 'int') }} as historicoenvio_pai_id
        , py_timestamp
        , rank() over(partition by "py_timestamp") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select *
from cte_table
where rnk = 1
