{{
	config(
		materialized="incremental",
		unique_key=["codsessao", "codevento"],
        tags=["netpdv", "hourly"]
	)
}}

select
  ClienteData_ID as codsessao
  , intCodigoCliente as codevento
  , vchDescricao as descricao
  , dtmInicio
  , dtmFim
  , dms_timestamp::datetime as dms_timestamp
from
    {{ref('rfd_net_clientedata')}} (nolock)
where
    1=1
    {% if is_incremental() %}
    and dms_timestamp >= (select max(dms_timestamp) from {{ this }})
    {% endif %}