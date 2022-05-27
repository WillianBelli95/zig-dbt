{{
	config(
		materialized="incremental",
		unique_key="dms_id"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by dms_id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_backoffice_chargeback')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select dms_id
    , codigoevento::float::int as codigoevento
    , codigousuario::float::int as codigousuario
    , nomeevento
    , nomeusuario
    , documentousuario
    , emailusuario
    , usuarioativo
    , origemoperacao
    , statusoperacao::float::int as statusoperacao
    , situacaooperacao
    , paymentid
    , merchant
    , valoroperacao::float as valoroperacao
    , valorutilizado::float as valorutilizado
    , cartaopulseira
    , codigostatuscartaopulseira::float::int as codigostatuscartaopulseira
    , descricaostatuscartaopulseira
    , codigodisputa
    , statusdisputa
    , valordisputado::float as valordisputado
    , valorganho::float as valorganho
    , motivo
    , datacriacaodisputa::datetime as datacriacaodisputa
    , prazodisputa::datetime as prazodisputa
    , cartaoutilizado
    , nomecartao
    , bandeiracartao
    , statususuario
    , codigocartaopulseira::float::int as codigocartaopulseira
    , codigooperacao::float::int as codigooperacao
    , operacaoingressoreservanadapay
    , exiteingressoreservanãoutilizadonadapay
    , utilizoualgumareservaingressonadapay
    , dms_timestamp
from cte_table
where rnk = 1
