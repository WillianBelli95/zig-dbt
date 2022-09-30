{{
	config(
		materialized="table",
        tags=['daily']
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
        and partition_0 = right('0000' || date_part(year, current_date)::text, 4)
        and partition_1 = right('00' || date_part(month, current_date)::text, 2)
        and (
                right('00' || partition_2 = date_part(day, current_date)::text, 2)
                or right('00' || partition_2 = date_part(day, current_date - interval '1 days')::text, 2)
            )
)
select *
from cte_table
where rnk = 1
