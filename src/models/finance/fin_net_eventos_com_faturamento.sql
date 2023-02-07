{{
	config(
		materialized="view",
		tags=["hourly"],
        enabled=true
	)
}}

with cte_Transacao as (
    select
            t.sntCodigoEmpresa,
            t.intCodigoCliente,
            t.ClienteData_ID,
            (case
                when extract(hour from t.sdtDataHora) < 8 then t.sdtDataHora - interval '1 days'
                else t.sdtDataHora
            end)::date as data_referencia
    from	{{ref('rfd_net_transacao')}} t
    where 1=1
        /*and convert(datetime,t.sdtDataHora) >= @dtmInicio
        and convert(datetime,t.sdtDataHora) <= @dtmFim*/
        and t.sntCodigoProduto not in (314) -- retira a reinicializacao de cartao
    group by
        1,2,3,4
)
, cte_MovimentoAmbulante as (
    select	
            ma.intCodigoCliente,
            (case
                when extract(hour from ma.sdtDataHora) < 8 then ma.sdtDataHora - interval '1 days'
                else ma.sdtDataHora
            end)::date as data_referencia
    from	{{ref('rfd_net_movimentoambulante')}} ma
    /*where	convert(datetime,ma.sdtDataHora) >= @dtmInicio
        and convert(datetime,ma.sdtDataHora) <= @dtmFim*/
    group by
        1,2
)
-- LISTA DE EVENTOS QUE TIVERAM TRANSAÇÃO NA DATA DE REFERÊNCIA DE ONTEM 8 DA MANHA ATÉ HOJE 07:59
select
    c.intCodigoCliente CodEvento,
    c.vchNomeFantasia Evento,
    p.Proposta_ID CodContrato,
    --@dtmReferencia DataReferencia,
	cd.ClienteData_ID CodSessao,
    cd.vchDescricao Sessao, 
    case
        when fe.FechamentoEvento_ID is null then 'Aberto'
        else s.vchDescricao
    end SituacaoFechamento,
	fe.dtmFechamento DataFechamentoEvento
from {{ref('rfd_net_cliente')}} c
	 left join {{ref('rfd_net_proposta')}} p
		on c.Proposta_ID = p.Proposta_ID
	 left join {{ref('rfd_net_clientedata')}} CD
		on c.sntCodigoEmpresa = cd.sntCodigoEmpresa
		and c.intCodigoCliente = cd.intCodigoCliente
	 left join {{ref('rfd_net_fechamentoevento')}} fe
		on fe.ClienteData_ID = cd.ClienteData_ID
	 left join {{ref('rfd_net_statusfechamentoevento')}} s
		on s.tnyStatusFechamentoEvento = fe.tnyStatusFechamentoEvento
where  exists (
			select	1
			from	cte_Transacao t
			where	t.sntCodigoEmpresa = c.sntCodigoEmpresa
				and t.intCodigoCliente = c.intCodigoCliente
				and t.ClienteData_ID = cd.ClienteData_ID
		)
	or exists (
			select	1
			from	cte_MovimentoAmbulante ma
			where	ma.intCodigoCliente = c.intCodigoCliente
		)
group by
    1,2,3,4,5,6,7