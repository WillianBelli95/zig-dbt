{{
	config(
		materialized="view",
        enabled=true
	)
}}

with cte_table as (
    select
        c.intCodigoCliente,
		c.vchNomeFantasia,
		c.Proposta_ID,
		fe.dtmFechamento,
		sfe.vchDescricao StatusFechamento,
		fe.FechamentoEvento_ID,
		cd.ClienteData_ID CodSessao
    from {{ ref('rfd_net_fechamentoevento') }} fe
    join {{ ref('rfd_net_statusfechamentoevento') }} sfe
        on fe.tnyStatusFechamentoEvento = sfe.tnyStatusFechamentoEvento
    join {{ ref('rfd_net_cliente') }} c
        on c.intCodigoCliente = fe.intCodigoCliente
    join {{ ref('rfd_net_clientedata') }} cd
        on fe.ClienteData_ID = cd.ClienteData_ID
    where
        fe.tnyStatusFechamentoEvento in (2,3)
)
select	fe.intCodigoCliente CodEvento, 
		fe.Proposta_ID CodContrato, 
		fe.CodSessao, 
		(case when date_part(hour, fe.dtmFechamento) < 8 then fe.dtmFechamento - interval '1 days' else fe.dtmFechamento end)::date DataReferencia, 
		fe.StatusFechamento, 
		fe.dtmFechamento DataFechamento, 
		upper(despesas.Despesa) Despesa, 
		despesas.FornecidoCliente, 
		Despesas.Pago, 
		sum(Despesas.Quantidade) as Quantidade, 
		despesas.numValorUnitario ValorUnitario, 
		despesas.numValorTotal ValorTotal,
		upper(despesas.Categoria) Categoria
from	cte_table fe
join 
(
	select	FechamentoEvento_ID,
			FechamentoEvento_ID ID,
			'Alimentacao da equipe' Despesa,
			(case bitFornecidoCliente when 1 then 'Sim' else 'Nao' end) FornecidoCliente,
			intQuantidade Quantidade,
			(case bitPago when 1 then 'Sim' else 'Nao' end) Pago,
			null numValorUnitario,
			null numValorTotal,
			'Alimentacao da equipe' Categoria
	from	{{ ref('rfd_net_fechamentoeventoalimentacaoequipe') }}

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoCartoesNaoDevolvidos_ID ID,
			'Qtd de cartoes nao devolvidos (' + t.vchDescricao + ')' Despesa,
			'-' FornecidoCliente,
			intQtdCartoesNaoDevolvidos,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Cartões' Categoria 
	from	{{ ref('rfd_net_fechamentoeventocartoesnaodevolvidos') }} f
            join    {{ ref('rfd_net_tipopulseiracartao') }} t (nolock)
                on f.tnyTipoPulseiraCartao = t.tnyTipoPulseiraCartao

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoCartoesNaoDevolvidos_ID,
			'Qtd de cartoes dispobibilizados (' + t.vchDescricao + ')' Despesa,
			'-' FornecidoCliente,
			intQtdCartoesDisponibilizados,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Cartões' Categoria 
	from	{{ ref('rfd_net_fechamentoeventocartoesnaodevolvidos') }} f
            join    {{ ref('rfd_net_tipopulseiracartao') }} t (nolock)
                on f.tnyTipoPulseiraCartao = t.tnyTipoPulseiraCartao

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoCartoesNaoDevolvidos_ID ID,
			'Qtd de cartoes trocados por agua (' + t.vchDescricao + ')' Despesa,
			'-' FornecidoCliente,
			intQtdCartoesTrocadosAgua,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Cartões' Categoria 
	from	{{ ref('rfd_net_fechamentoeventocartoesnaodevolvidos') }} f
            join    {{ ref('rfd_net_tipopulseiracartao') }} t (nolock)
                on f.tnyTipoPulseiraCartao = t.tnyTipoPulseiraCartao

	union all 

	select	FechamentoEvento_ID,
			FechamentoEventoDespesaLogistica_ID ID,
			'Despesa Logistica - ' + vchDescricao Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			'-' Pago,
			numValorUnitario,
			numValorTotal,
			'Despesa Logistica' Categoria
	from	{{ ref('rfd_net_fechamentoeventodespesalogistica') }}

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipamentoAvaria_ID ID,
			'Avaria - ' + t.vchDescricao + ' (' + ta.vchDescricao + ')' Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			'-' Pago,
			ta.numValorUnitario,
			null numValorTotal,
			'Avaria' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipamentoavaria') }} f
            join    {{ ref('rfd_net_tipoequipamento') }} t (nolock)
                on f.intTipoEquipamento = t.intTipoEquipamento
            join    {{ ref('rfd_net_tipoavaria') }} ta (nolock)
                on ta.TipoAvaria_ID = f.TipoAvaria_ID

	union all 

	select	FechamentoEvento_ID,
			FechamentoEventoEquipamentoNaoDevolvido_ID ID,
			'Equipamento nao devolvido - ' + t.vchDescricao Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipamento nao devolvido' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipamentonaodevolvido') }} f
            join    {{ ref('rfd_net_tipoequipamento') }} t (nolock)
                on f.intTipoEquipamento = t.intTipoEquipamento

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipamentoSubstituido_ID ID,
			'Equipamento Substituido - ' + t.vchDescricao + ' (' + td.vchDescricao + ')' Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipamento Substituido' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipamentosubstituidodefeito') }} f
            join    {{ ref('rfd_net_tipoequipamento') }} t (nolock)
				on f.intTipoEquipamento = t.intTipoEquipamento
			join    {{ ref('rfd_net_tipodefeito') }} td (nolock)
				on td.TipoDefeito_ID = f.TipoDefeito_ID

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipeTecnica_ID ID,
			'Equipe Tecnica - ' + fet.vchDescricao + ' (Diárias Operação)' Despesa,
			'-' FornecidoCliente,
			intQtdDiarias,
			(case bitPago when 1 then 'Sim' else 'Nao' end) Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipe Tecnica' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipetecnica') }} f
            join    {{ ref('rfd_net_funcaoequipetecnica') }} fet (nolock)
				on f.FuncaoEquipe_ID = fet.FuncaoEquipe_ID

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipeTecnica_ID ID,
			'Equipe Tecnica - ' + fet.vchDescricao + ' (Diárias Setup)' Despesa,
			'-' FornecidoCliente,
			intQtdDiariasSetup,
			(case bitPago when 1 then 'Sim' else 'Nao' end) Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipe Tecnica' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipetecnica') }} f
            join    {{ ref('rfd_net_funcaoequipetecnica') }} fet (nolock)
				on f.FuncaoEquipe_ID = fet.FuncaoEquipe_ID

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipeTecnica_ID ID,
			'Equipe Tecnica - Diárias Extra: ' + isnull(tp.vchDescricao,'Não se aplica') Despesa,
			'-' FornecidoCliente,
			intQtdDiariasExtras,
			'Não'Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipe Tecnica' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipetecnica') }} f
            left join   {{ ref('rfd_net_tipopagamentodiariasextras') }} tp (nolock)
				on f.tnyTipoPagamentoDiariasExtras = tp.tnyTipoPagamentoDiariasExtras

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipeTecnica_ID ID,
			'Equipe Tecnica - ' + fet.vchDescricao + ': Carga Horária' Despesa,
			'-' FornecidoCliente,
			(sntQtdHoras::text || '00' || right(sntQtdMinutos::text, 2))::int,
			(case bitPago when 1 then 'Sim' else 'Nao' end) Pago,
			null numValorUnitario,
			null numValorTotal,
			'Equipe Tecnica' Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipetecnica') }} f
            join {{ ref('rfd_net_funcaoequipetecnica') }} fet (nolock)
				on f.FuncaoEquipe_ID = fet.FuncaoEquipe_ID

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoDespesas_ID ID,
			vchDescricaoDespesa Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			(case bitPago when 1 then 'Sim' else 'Nao' end) Pago,
			numValorUnitario,
			numValorTotal,
			isnull(cd.vchDescricao,'') Categoria
	from	{{ ref('rfd_net_fechamentoeventooutrasdespesas') }} as FechamentoEventoOutrasDespesas
            left join {{ ref('rfd_net_categoriadespesa') }} cd (nolock)
				on FechamentoEventoOutrasDespesas.tnyCategoria = cd.tnyCategoria

	union all

	select	FechamentoEvento_ID,
			FechamentoEventoEquipamentoAdicionalUtilizado_ID ID,
			'Equipamento adicional utilizado - ' + e.vchDescricao Despesa,
			'-' FornecidoCliente,
			intQuantidade,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			isnull(e.vchDescricao,'') Categoria
	from	{{ ref('rfd_net_fechamentoeventoequipamentoadicionalutilizado') }} f
            left join {{ ref('rfd_net_equipamentoadicional') }} e (nolock)
				on f.tnyEquipamentoAdicional = e.tnyEquipamentoAdicional

	union all

	select	FechamentoEvento_ID,
			FechamentoEvento_ID ID,
			'Bobinas fornecidas' Despesa,
			'-' FornecidoCliente,
			intQtdBobinas,
			'-' Pago,
			null numValorUnitario,
			null numValorTotal,
			'Bobinas' Categoria
	from	{{ ref('rfd_net_fechamentoeventobobina') }}
)  as Despesas
	on fe.FechamentoEvento_ID = Despesas.FechamentoEvento_ID
group by
        fe.intCodigoCliente, 
		fe.Proposta_ID, 
		fe.CodSessao, 
		fe.StatusFechamento, 
		fe.dtmFechamento, 
		despesas.Despesa, 
		despesas.FornecidoCliente, 
		Despesas.Pago, 
		despesas.numValorUnitario, 
		despesas.numValorTotal,
		despesas.Categoria,
		despesas.ID
