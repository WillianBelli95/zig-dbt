{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key=["CodigoEvento", "CodSessao", "Pessoa_ID"],
        tags=["netpdv", "hourly"]
	)
}}

{% set table_id = "md5(codigoevento || codsessao || pessoa_id)" %}

select
    intCodigoCliente as CodigoEvento,
    ClienteData_ID as CodSessao,
    Pessoa_ID,
    max(dms_timestamp)::datetime as dms_timestamp
from {{ref('rfd_net_transacao')}}
where
    1=1
    and Pessoa_ID is not null
    {% if is_incremental() %}
    and dms_timestamp >= (select max(dms_timestamp) from {{ this }})
    {% endif %}
group by
    1, 2, 3