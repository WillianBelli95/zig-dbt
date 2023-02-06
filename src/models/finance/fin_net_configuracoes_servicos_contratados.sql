{{
	config(
		materialized="view",
        tags=["netpdv", "hourly"],
        enabled=true,
    )
}}

select
    cl.intCodigoCliente CodEvento,
    c.Proposta_ID CodContrato,
    ID,
    c.tnyServico CodServico,
    s.vchDescricao Servico,
    c.Descricao TipoCobrancaServico,
    c.numPercentual ValorReferencia,
    c.numValorIni ValorInicial,
    c.numValorFim ValorFinal
from (
select	PercRemuneracao.Proposta_ID,
			1 tnyServico,
			'Percentual' Descricao,
			PercRemuneracao.numValorIni,
			PercRemuneracao.numValorFim,
			PercRemuneracao.numPercentual,
			1 ID
	from	{{ref('rfd_net_propostaservico_percremuneracao')}} PercRemuneracao

	union all

	select	LocacaoMinPOS.Proposta_ID,
			2 tnyServico,
			'Percentual' Descricao,
			LocacaoMinPOS.intQtdIni,
			LocacaoMinPOS.intQtdFim,
			LocacaoMinPOS.numValorLocacao,
			2 ID
	from	{{ref('rfd_net_propostaservico_locacaominpos')}} LocacaoMinPOS

	union all

	select	LocacaoMinPOSAdquirencia.Proposta_ID,
			3 tnyServico,
			'Percentual' Descricao,
			LocacaoMinPOSAdquirencia.intQtdIni,
			LocacaoMinPOSAdquirencia.intQtdFim,
			LocacaoMinPOSAdquirencia.numValorLocacao,
			3 ID
	from	{{ref('rfd_net_propostaservico_locacaominposadquirencia')}} LocacaoMinPOSAdquirencia

	union all

	select	LocacaoMinPOSMensal.Proposta_ID,
			4 tnyServico,
			'Percentual' Descricao,
			LocacaoMinPOSMensal.intQtdIni,
			LocacaoMinPOSMensal.intQtdFim,
			LocacaoMinPOSMensal.numValorLocacao,
			4 ID
	from	{{ref('rfd_net_propostaservico_locacaominposmensal')}} LocacaoMinPOSMensal

	union all

	select	LocacaoMinPOSAdquirenciaMensal.Proposta_ID,
			5 tnyServico,
			'Percentual' Descricao,
			LocacaoMinPOSAdquirenciaMensal.intQtdIni,
			LocacaoMinPOSAdquirenciaMensal.intQtdFim,
			LocacaoMinPOSAdquirenciaMensal.numValorLocacao,
			5 ID
	from	{{ref('rfd_net_propostaservico_locacaominposadquirenciamensal')}} LocacaoMinPOSAdquirenciaMensal

	union all

	select	SaldoResidual.Proposta_ID,
			6 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			SaldoResidual.numPercSaldoResidual,
			6 ID
	from	{{ref('rfd_net_propostaservico_saldoresidual')}} SaldoResidual

	union all

	select	SaldoResidual.Proposta_ID,
			6 tnyServico,
			'Qtd Dias Carencia' Descricao,
			null,
			null,
			SaldoResidual.intQtdDiasCarencia,
			7 ID
	from	{{ref('rfd_net_propostaservico_saldoresidual')}} SaldoResidual

	union all

	/*{#select	Ingresso.Proposta_ID,
			7 tnyServico,
			'Valor' Descricao,
			null,
			null,
			Ingresso.numValorIngresso,
			8 ID
	from	{{ref('rfd_net_propostaservico_ingresso')}} Ingresso

	union all#}*/

	select	SetupEquipamentos.Proposta_ID,
			8 tnyServico,
			'Valor Setup Celular' Descricao,
			null,
			null,
			SetupEquipamentos.numValorSetupCelular,
			9 ID
	from	{{ref('rfd_net_propostaservico_setupequipamentos')}} SetupEquipamentos

	union all

	select	SetupEquipamentos.Proposta_ID,
			8 tnyServico,
			'Valor Setup SmartPOS' Descricao,
			null,
			null,
			SetupEquipamentos.numValorSetupPOS,
			10 ID
	from	{{ref('rfd_net_propostaservico_setupequipamentos')}} SetupEquipamentos

	union all

	select	SetupEquipamentos.Proposta_ID,
			8 tnyServico,
			'Valor Infra' Descricao,
			null,
			null,
			SetupEquipamentos.numValorInfra,
			11 ID
	from	{{ref('rfd_net_propostaservico_setupequipamentos')}} SetupEquipamentos

	union all

	select	CartaoMifare.Proposta_ID,
			9 tnyServico,
			'Qtd NetPDV Comodato' + '(' + isnull(tm.vchDescricao,'') + ')' Descricao,
			null,
			null,
			CartaoMifare.intQtdNetPDVComodato,
			12 ID
	from	{{ref('rfd_net_propostaservico_cartaomifare')}} CartaoMifare join {{ref('rfd_net_tipomifare')}} tm
				on CartaoMifare.tnyTipo = tm.tnyTipoMifare

	union all

	select	CartaoMifare.Proposta_ID,
			9 tnyServico,
			'Valor Unitario NetPDV Comodato' + ' (' + isnull(tm.vchDescricao,'') + ')' Descricao,
			null,
			null,
			CartaoMifare.numValorUnitarioNetPDVComodato,
			13 ID
	from	{{ref('rfd_net_propostaservico_cartaomifare')}} CartaoMifare join {{ref('rfd_net_tipomifare')}} tm
				on CartaoMifare.tnyTipo = tm.tnyTipoMifare

	union all

	select	PulseiraMifare.Proposta_ID,
			10 tnyServico,
			'Qtd' + ' - ' + isnull(tps.vchDescricao,'') + ' - ' + isnull(mcs.vchDescricao,'') Descricao,
			null,
			null,
			PulseiraMifare.intQtd,
			14 ID
	from	{{ref('rfd_net_propostaservico_pulseiramifare')}} PulseiraMifare join {{ref('rfd_net_tipopulseiraservico')}} tps
				on PulseiraMifare.tnyTipoPulseiraServico = tps.tnyTipoPulseiraServico
			join {{ref('rfd_net_modelocomercialservico')}} mcs
				on mcs.tnyModeloComercialServico = PulseiraMifare.tnyModeloComercialServico

	union all

	select	PulseiraMifare.Proposta_ID,
			10 tnyServico,
			'Valor' + ' - ' + isnull(tps.vchDescricao,'') + ' - ' + isnull(mcs.vchDescricao,'') Descricao,
			null,
			null,
			PulseiraMifare.numValorUnitario,
			15 ID
	from	{{ref('rfd_net_propostaservico_pulseiramifare')}} PulseiraMifare join {{ref('rfd_net_tipopulseiraservico')}} tps
				on PulseiraMifare.tnyTipoPulseiraServico = tps.tnyTipoPulseiraServico
			join {{ref('rfd_net_modelocomercialservico')}} mcs
				on mcs.tnyModeloComercialServico = PulseiraMifare.tnyModeloComercialServico

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Valor Supervisor' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then null else EquipeTecnica.numValorSupervisor end,
			16 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Valor Head' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then null else EquipeTecnica.numValorHead end,
			17 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Valor Tecnico Diaria' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then null else EquipeTecnica.numValorTecnicoDiaria end,
			18 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Valor Tecnico Semanal' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then null else EquipeTecnica.numValorTecnicoSemanal end,
			19 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Valor Tecnico Mensal' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then null else EquipeTecnica.numValorTecnicoMensal end,
			20 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	select	EquipeTecnica.Proposta_ID,
			11 tnyServico,
			'Percentual Equipe Tecnica' Descricao,
			null,
			null,
			case when bitCobrancaPercentual = 1 then EquipeTecnica.numPercTaxaEquipeTecnica else null end,
			21 ID
	from	{{ref('rfd_net_propostaservico_equipetecnica')}} EquipeTecnica

	union all

	/*{#select	Bobinas.Proposta_ID,
			12 tnyServico,
			'Valor Unutario - Bobina Padrao' Descricao,
			null,
			null,
			numValorUnitarioBobinaPadrao,
			22 ID
	from	{{ref('rfd_net_propostaservico_bobinas')}} Bobinas

	union all

	select	Bobinas.Proposta_ID,
			12 tnyServico,
			'Valor Unutario - Bobina Especial' Descricao,
			null,
			null,
			numValorUnitarioBobinaEspecial,
			23 ID
	from	{{ref('rfd_net_propostaservico_bobinas')}} Bobinas

	union all#}*/

	select	RecargaAntecipada.Proposta_ID,
			13 tnyServico,
			'Taxa Administracao' Descricao,
			null,
			null,
			numTaxaAdministracao,
			24 ID
	from	{{ref('rfd_net_propostaservico_recargaantecipada')}} RecargaAntecipada

	union all

	select	RecargaAntecipada.Proposta_ID,
			13 tnyServico,
			'Taxa Reembolso' Descricao,
			null,
			null,
			numTaxaReembolso,
			25 ID
	from	{{ref('rfd_net_propostaservico_recargaantecipada')}} RecargaAntecipada

	union all

	select	RecargaAntecipada.Proposta_ID,
			13 tnyServico,
			'Valor Site' Descricao,
			null,
			null,
			numValorSite,
			26 ID
	from	{{ref('rfd_net_propostaservico_recargaantecipada')}} RecargaAntecipada

	union all

	select	RecargaAntecipada.Proposta_ID,
			13 tnyServico,
			'Gateway Pagamento' Descricao,
			null,
			null,
			numGatewayPagamento,
			27 ID
	from	{{ref('rfd_net_propostaservico_recargaantecipada')}} RecargaAntecipada

	union all

	select	RecargaAntecipada.Proposta_ID,
			13 tnyServico,
			'Valor Antifraude' Descricao,
			null,
			null,
			numValorAntifraude,
			28 ID
	from	{{ref('rfd_net_propostaservico_recargaantecipada')}} RecargaAntecipada

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Taxa Credito' Descricao,
			null,
			null,
			numPercTaxaCredito,
			29 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Taxa Debito' Descricao,
			null,
			null,
			numPercTaxaDebito,
			30 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Taxa Parcelamento' Descricao,
			null,
			null,
			numPercTaxaParcelado,
			31 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Taxa Antecipacao' Descricao,
			null,
			null,
			numPercTaxaAntecipacao,
			32 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Taxa Transacao' Descricao,
			null,
			null,
			numPercTaxaTransacao,
			33 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Adquirencia.Proposta_ID,
			14 tnyServico,
			'Qtd Dias Num Logico' Descricao,
			null,
			null,
			intQtdDiasNumLogico,
			34 ID
	from	{{ref('rfd_net_propostaservico_adquirencia')}} Adquirencia

	union all

	select	Ativacao.Proposta_ID,
			15 tnyServico,
			'Valor Unitario Ativacao' Descricao,
			null,
			null,
			numValorUnitarioAtivacao,
			35 ID
	from	{{ref('rfd_net_propostaservico_ativacao')}} Ativacao

	union all

	select	CartaoMifarePersonalizado.Proposta_ID,
			16 tnyServico,
			'Qtd NetPDV Comodado (' + isnull(tm.vchDescricao,'') + ')' Descricao,
			null,
			null,
			intQtdNetPDVComodato,
			36 ID
	from	{{ref('rfd_net_propostaservico_cartaomifarepersonalizado')}} CartaoMifarePersonalizado join {{ref('rfd_net_tipomifare')}} tm
				on CartaoMifarePersonalizado.tnyTipo = tm.tnyTipoMifare

	union all

	select	CartaoMifarePersonalizado.Proposta_ID,
			16 tnyServico,
			'Valor Unitario NetPDV Comodado (' + isnull(tm.vchDescricao,'') + ')' Descricao,
			null,
			null,
			numValorUnitarioNetPDVComodato,
			37 ID
	from	{{ref('rfd_net_propostaservico_cartaomifarepersonalizado')}} CartaoMifarePersonalizado join {{ref('rfd_net_tipomifare')}} tm
				on CartaoMifarePersonalizado.tnyTipo = tm.tnyTipoMifare

	union all

	select	PulseiraMifareBorracha.Proposta_ID,
			17 tnyServico,
			'Qtd NetPDV Comodado' Descricao,
			null,
			null,
			intQtdNetPDVComodato,
			38 ID
	from	{{ref('rfd_net_propostaservico_pulseiramifareborracha')}} PulseiraMifareBorracha

	union all

	select	PulseiraMifareBorracha.Proposta_ID,
			17 tnyServico,
			'Valor Unitario NetPDV Comodado' Descricao,
			null,
			null,
			numValorUnitarioNetPDVComodato,
			39 ID
	from	{{ref('rfd_net_propostaservico_pulseiramifareborracha')}} PulseiraMifareBorracha

	union all

	select	AlimentacaoEquipe.Proposta_ID,
			18 tnyServico,
			'Valor Supervisor' Descricao,
			null,
			null,
			numValorSupervisor,
			40 ID
	from	{{ref('rfd_net_propostaservico_alimentacaoequipe')}} AlimentacaoEquipe

	union all

	select	AlimentacaoEquipe.Proposta_ID,
			18 tnyServico,
			'Valor Consultor' Descricao,
			null,
			null,
			numValorConsultor,
			41 ID
	from	{{ref('rfd_net_propostaservico_alimentacaoequipe')}} AlimentacaoEquipe

	union all

	select	AlimentacaoEquipe.Proposta_ID,
			18 tnyServico,
			'Valor Head' Descricao,
			null,
			null,
			numValorHead,
			42 ID
	from	{{ref('rfd_net_propostaservico_alimentacaoequipe')}} AlimentacaoEquipe

	union all

	select	DespesasExtras.Proposta_ID,
			19 tnyServico,
			vchDescricao Descricao,
			null,
			null,
			null,
			43 ID
	from	{{ref('rfd_net_propostaservico_despesasextras')}} DespesasExtras

	union all

	select	PlataformaReembolso.Proposta_ID,
			20 tnyServico,
			'Taxa Reembolso - Data Limite: ' + isnull(convert(varchar,sdtLimiteSolicitacao),'') Descricao,
			null,
			null,
			numValorTaxaReembolso,
			44 ID
	from	{{ref('rfd_net_propostaservico_plataformareembolso')}} PlataformaReembolso

	union all

	select	PlataformaReembolso.Proposta_ID,
			20 tnyServico,
			'Valor Setup Reembolso - Data Limite: ' + isnull(convert(varchar,sdtLimiteSolicitacao),'') Descricao,
			null,
			null,
			numValorSetupReembolso,
			45 ID
	from	{{ref('rfd_net_propostaservico_plataformareembolso')}} PlataformaReembolso

	union all

	select	LicencaCelular.Proposta_ID,
			21 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValorLocacao,
			46 ID
	from	{{ref('rfd_net_propostaservico_licencacelular')}} LicencaCelular

	union all

	select	ControleAcesso.Proposta_ID,
			22 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValor,
			47 ID
	from	{{ref('rfd_net_propostaservico_controleacesso')}} ControleAcesso

	union all

	select	ImpressaoCozinha.Proposta_ID,
			23 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValor,
			48 ID
	from	{{ref('rfd_net_propostaservico_impressaocozinha')}} ImpressaoCozinha

	union all

	select	EnriquecimentoDados.Proposta_ID,
			24 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValor,
			49 ID
	from	{{ref('rfd_net_propostaservico_enriquecimentodados')}} EnriquecimentoDados

	union all

	select	EmissaoNotaFiscal.Proposta_ID,
			25 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValor,
			50 ID
	from	{{ref('rfd_net_propostaservico_emissaonotafiscal')}} EmissaoNotaFiscal

	union all

	select	BIAvancado.Proposta_ID,
			26 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValor,
			51 ID
	from	{{ref('rfd_net_propostaservico_biavancado')}} BIAvancado

	union all

	select	Fulfillment.Proposta_ID,
			27 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValorUnitario,
			52 ID
	from	{{ref('rfd_net_propostaservico_fulfillment')}} Fulfillment

	union all

	/*{#select	PirulitoMovel.Proposta_ID,
			28 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValorUnitario,
			53 ID
	from	{{ref('rfd_net_propostaservico_pirulitomovel')}} PirulitoMovel

	union all#}*/

	select	PowerBank.Proposta_ID,
			29 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValorUnitario,
			54 ID
	from	{{ref('rfd_net_propostaservico_powerbank')}} PowerBank

	union all

	select	Hospedagem.Proposta_ID,
			30 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			55 ID
	from	{{ref('rfd_net_propostaservico_hospedagem')}} Hospedagem join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = Hospedagem.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = Hospedagem.tnyResponsavelServico

	union all

	/*{#select	Passagem.Proposta_ID,
			31 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			56 ID
	from	{{ref('rfd_net_propostaservico_passagem')}} Passagem join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = Passagem.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = Passagem.tnyResponsavelServico

	union all

	select	AlimentacaoSetup.Proposta_ID,
			32 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			57 ID
	from	{{ref('rfd_net_propostaservico_alimentacaosetup')}} AlimentacaoSetup join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = AlimentacaoSetup.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = AlimentacaoSetup.tnyResponsavelServico

	union all#}*/

	select	LogisticaEquipamento.Proposta_ID,
			33 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			58 ID
	from	{{ref('rfd_net_propostaservico_logisticaequipamento')}} LogisticaEquipamento join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = LogisticaEquipamento.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = LogisticaEquipamento.tnyResponsavelServico

	union all

	/*{#select	DiariaSetup.Proposta_ID,
			34 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			59 ID
	from	{{ref('rfd_net_propostaservico_diariasetup')}} DiariaSetup join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = DiariaSetup.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = DiariaSetup.tnyResponsavelServico

	union all

	select	DiariaViagem.Proposta_ID,
			35 tnyServico,
			'Pagante: ' + isnull(ps.vchDescricao,'') + ' - Responsavel: ' + isnull(rs.vchDescricao,'') Descricao,
			null,
			null,
			null,
			60 ID
	from	{{ref('rfd_net_propostaservico_diariaviagem')}} DiariaViagem join {{ref('rfd_net_paganteservico')}} ps
				on ps.tnyPaganteServico = DiariaViagem.tnyPaganteServico
			join {{ref('rfd_net_responsavelservico')}} rs
				on rs.tnyResponsavelServico = DiariaViagem.tnyResponsavelServico

	union all#}*/

	select	ParticipacaoTransacaoNadaPay.Proposta_ID,
			36 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercentual,
			61 ID
	from	{{ref('rfd_net_propostaservico_participacaotransacaonadapay')}} ParticipacaoTransacaoNadaPay

	union all

	select	TerminalImpressaoNadaPay.Proposta_ID,
			37 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValor,
			62 ID
	from	{{ref('rfd_net_propostaservico_terminalimpressaonadapay')}} TerminalImpressaoNadaPay

	union all

	select	TerminalQueimaNadaPay.Proposta_ID,
			38 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValor,
			63 ID
	from	{{ref('rfd_net_propostaservico_terminalqueimanadapay')}} TerminalQueimaNadaPay

	union all

	select	AntecipacaoRecebiveisNadaPay.Proposta_ID,
			39 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercentual,
			64 ID
	from	{{ref('rfd_net_propostaservico_antecipacaorecebiveisnadapay')}} AntecipacaoRecebiveisNadaPay

	union all

	select	LicencaSoftwareNadaPay.Proposta_ID,
			40 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValor,
			65 ID
	from	{{ref('rfd_net_propostaservico_licencasoftwarenadapay')}} LicencaSoftwareNadaPay

	union all

	select	TaxaAdministracao.Proposta_ID,
			41 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercTaxaAdm,
			66 ID
	from	{{ref('rfd_net_propostaservico_taxaadministracao')}} TaxaAdministracao

	union all

	select	PercRemuneracaoAdquirencia.Proposta_ID,
			42 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercentual,
			67 ID
	from	{{ref('rfd_net_propostaservico_percremuneracaoadquirencia')}} PercRemuneracaoAdquirencia

	union all

	/*{#select	ReservaNadaPay_LicencaUso.Proposta_ID,
			43 tnyServico,
			'Quantidade' Descricao,
			null,
			null,
			intQuantidade,
			68 ID
	from	{{ref('rfd_net_propostaservico_reservanadapay_licencauso')}} ReservaNadaPay_LicencaUso

	union all

	select	ReservaNadaPay_LicencaUso.Proposta_ID,
			43 tnyServico,
			'Valor Unitario' Descricao,
			null,
			null,
			numValorUnitario,
			69 ID
	from	{{ref('rfd_net_propostaservico_reservanadapay_licencauso')}} ReservaNadaPay_LicencaUso

	union all

	select	PercRemuneracao.Proposta_ID,
			43 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercentual,
			70 ID
	from	{{ref('rfd_net_propostaservico_reservanadapay_percremuneracao')}} PercRemuneracao

	union all

	select	DeliveryNadaPay_LicencaUso.Proposta_ID,
			44 tnyServico,
			'Quantidade' Descricao,
			null,
			null,
			intQuantidade,
			71 ID
	from	{{ref('rfd_net_propostaservico_deliverynadapay_licencauso')}} DeliveryNadaPay_LicencaUso

	union all

	select	DeliveryNadaPay_LicencaUso.Proposta_ID,
			44 tnyServico,
			'Valor Unitario' Descricao,
			null,
			null,
			numValorUnitario,
			72 ID
	from	{{ref('rfd_net_propostaservico_deliverynadapay_licencauso')}} DeliveryNadaPay_LicencaUso

	union all

	select	DeliveryNadaPay_PercRemuneracao.Proposta_ID,
			44 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercentual,
			73 ID
	from	{{ref('rfd_net_propostaservico_deliverynadapay_percremuneracao')}} DeliveryNadaPay_PercRemuneracao

	union all#}*/

	select	DeliveryNadaPay_PercRemuneracao.Proposta_ID,
			45 tnyServico,
			(case when bitPercentual = 1 then 'Percentual' else 'Valor por Transacao' end) Descricao,
			null,
			null,
			(case when bitPercentual = 1 then numValorPercentual else numValorTransacao end),
			74 ID
	from	{{ref('rfd_net_propostaservico_pixonline')}} DeliveryNadaPay_PercRemuneracao

	union all

	select	PixEquipamento.Proposta_ID,
			46 tnyServico,
			(case when bitPercentual = 1 then 'Percentual' else 'Valor por Transacao' end) Descricao,
			null,
			null,
			(case when bitPercentual = 1 then numValorPercentual else numValorTransacao end),
			75 ID
	from	{{ref('rfd_net_propostaservico_pixequipamento')}} PixEquipamento

	/* --------------------------------------------------------- */
	/* NOVOS SERVICOS */
	/* --------------------------------------------------------- */

	union all

	select	TaxaUnica.Proposta_ID,
			47 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercTaxa,
			76 ID
	from	{{ref('rfd_net_propostaservico_taxaunica')}} TaxaUnica

	union all

	select	TaxaSegmentada.Proposta_ID,
			48 tnyServico,
			'Taxa Credito' Descricao,
			null,
			null,
			numPercTaxaCredito,
			77 ID
	from	{{ref('rfd_net_propostaservico_taxasegmentada')}} TaxaSegmentada

	union all

	select	TaxaSegmentada.Proposta_ID,
			48 tnyServico,
			'Taxa Débito' Descricao,
			null,
			null,
			numPercTaxaDebito,
			78 ID
	from	{{ref('rfd_net_propostaservico_taxasegmentada')}} TaxaSegmentada

	union all

	select	TaxaSegmentada.Proposta_ID,
			48 tnyServico,
			'Taxa PIX' Descricao,
			null,
			null,
			numPercTaxaPIX,
			79 ID
	from	{{ref('rfd_net_propostaservico_taxasegmentada')}} TaxaSegmentada

	union all

	select	TaxaSegmentadaSistema.Proposta_ID,
			48 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercTaxa,
			80 ID
	from	{{ref('rfd_net_propostaservico_taxasegmentadasistema')}} TaxaSegmentadaSistema

	union all

	select	LicencaSoftware.Proposta_ID,
			49 tnyServico,
			'Valor (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			intQtdIni,
			intQtdFim,
			numValorMaquina,
			81 ID
	from	{{ref('rfd_net_propostaservico_licencasoftware')}} LicencaSoftware join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on LicencaSoftware.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	TaxaSistema.Proposta_ID,
			50 tnyServico,
			'Percentual' Descricao,
			numValorIni,
			numValorFim,
			numPercTaxa,
			82 ID
	from	{{ref('rfd_net_propostaservico_taxasistema')}} TaxaSistema

	union all

	select	TagsAtivadas.Proposta_ID,
			51 tnyServico,
			'Valor Tag Ativada' Descricao,
			null,
			null,
			numValorTag,
			83 ID
	from	{{ref('rfd_net_propostaservico_tagsativadas')}} TagsAtivadas

	union all

	select	TagsAtivadas.Proposta_ID,
			51 tnyServico,
			'Valor Tag Ativada (Produção)' Descricao,
			null,
			null,
			numValorTagProducao,
			84 ID
	from	{{ref('rfd_net_propostaservico_tagsativadas')}} TagsAtivadas

	union all

	/*{#select	MinimoGarantido.Proposta_ID,
			52 tnyServico,
			'Valor' + (case MinimoGarantido.tnyTipoCobranca when 2 then ' (Por Máquina)' else '' end) Descricao,
			null,
			null,
			numValor,
			85 ID
	from	{{ref('rfd_net_propostaservico_minimogarantido')}} MinimoGarantido

	union all#}*/

	select	CAP.Proposta_ID,
			53 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValor,
			86 ID
	from	{{ref('rfd_net_propostaservico_cap')}} CAP

	union all

	select	Antecipacao.Proposta_ID,
			54 tnyServico,
			'Totalmente Antecipada: ' + (case when Antecipacao.bitAntecipada = 1 then 'Sim' else 'Não' end) Descricao,
			null,
			null,
			null,
			87 ID
	from	{{ref('rfd_net_propostaservico_antecipacao')}} Antecipacao

	union all

	select	Antecipacao.Proposta_ID,
			54 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercTaxa,
			88 ID
	from	{{ref('rfd_net_propostaservico_antecipacao')}} Antecipacao

	union all

	select	Spread.Proposta_ID,
			55 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercTaxa,
			89 ID
	from	{{ref('rfd_net_propostaservico_spread')}} Spread

	union all

	select	AluguelMaquina.Proposta_ID,
			56 tnyServico,
			'Valor por Máquina (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			intQtdIni,
			intQtdFim,
			numValorMaquina,
			90 ID
	from	{{ref('rfd_net_propostaservico_aluguelmaquina')}} AluguelMaquina join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on AluguelMaquina.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	App.Proposta_ID,
			57 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercTaxa,
			91 ID
	from	{{ref('rfd_net_propostaservico_app')}} App

	union all

	select	QRAutoatendimento.Proposta_ID,
			58 tnyServico,
			'Percentual' Descricao,
			null,
			null,
			numPercTaxa,
			92 ID
	from	{{ref('rfd_net_propostaservico_qrautoatendimento')}} QRAutoatendimento

	union all

	/*{#select	Totem.Proposta_ID,
			59 tnyServico,
			'Taxa Crédito (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			null,
			null,
			numPercTaxaCredito,
			93 ID
	from	{{ref('rfd_net_propostaservico_totem')}} Totem join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on Totem.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	Totem.Proposta_ID,
			59 tnyServico,
			'Taxa Débito (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			null,
			null,
			numPercTaxaDebito,
			94 ID
	from	{{ref('rfd_net_propostaservico_totem')}} Totem join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on Totem.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	Totem.Proposta_ID,
			59 tnyServico,
			'Taxa PIX (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			null,
			null,
			numPercTaxaPIX,
			95 ID
	from	{{ref('rfd_net_propostaservico_totem')}} Totem join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on Totem.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	Totem.Proposta_ID,
			59 tnyServico,
			'Valor Aluguel (Cobrança ' + rtrim(periodicidade.vchDescricao) + ')' Descricao,
			null,
			null,
			numValorAluguel,
			96 ID
	from	{{ref('rfd_net_propostaservico_totem')}} Totem join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on Totem.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all#}*/

	select	ConfiguracaoRecargaAntecipada.Proposta_ID,
			60 tnyServico,
			'Valor Setup' Descricao,
			null,
			null,
			numValorSetup,
			97 ID
	from	{{ref('rfd_net_propostaservico_configuracaorecargaantecipada')}} ConfiguracaoRecargaAntecipada

	union all

	select	ConfiguracaoRecargaAntecipada.Proposta_ID,
			60 tnyServico,
			'Taxa Crédito' Descricao,
			null,
			null,
			numPercTaxaCredito,
			98 ID
	from	{{ref('rfd_net_propostaservico_configuracaorecargaantecipada')}} ConfiguracaoRecargaAntecipada

	union all

	select	ConfiguracaoRecargaAntecipada.Proposta_ID,
			60 tnyServico,
			'Taxa AME' Descricao,
			null,
			null,
			numPercTaxaAME,
			99 ID
	from	{{ref('rfd_net_propostaservico_configuracaorecargaantecipada')}} ConfiguracaoRecargaAntecipada

	union all

	select	ConfiguracaoRecargaAntecipada.Proposta_ID,
			60 tnyServico,
			'Taxa PIX' Descricao,
			null,
			null,
			numPercTaxaPIX,
			100 ID
	from	{{ref('rfd_net_propostaservico_configuracaorecargaantecipada')}} ConfiguracaoRecargaAntecipada

	union all

	select	ConfiguracaoRecargaAntecipada.Proposta_ID,
			60 tnyServico,
			'Valor Transação' Descricao,
			null,
			null,
			numValorTransacao,
			101 ID
	from	{{ref('rfd_net_propostaservico_configuracaorecargaantecipada')}} ConfiguracaoRecargaAntecipada

	union all

	select	Residuo.Proposta_ID,
			61 tnyServico,
			'Taxa sobre Resíduo' Descricao,
			null,
			null,
			numPercTaxa,
			102 ID
	from	{{ref('rfd_net_propostaservico_residuo')}} Residuo

	union all

	select	Residuo.Proposta_ID,
			61 tnyServico,
			'Validade Recarga (Dias)' Descricao,
			null,
			null,
			intQtdDiasValidadeRecarga,
			103 ID
	from	{{ref('rfd_net_propostaservico_residuo')}} Residuo

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Setup Plataforma Reembolso' Descricao,
			null,
			null,
			numValorSetup,
			104 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Online - ' + 'Automático: ' + (case when bitAutomaticoOnline = 1 then 'Sim' else 'Não' end) Descricao,
			null,
			null,
			null,
			105 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Online - ' + 'Data Limite: ' + isnull(to_char(sdtLimiteReembolsoOnline, 'DD/MM/YYYY'),'') Descricao,
			null,
			null,
			null,
			106 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Online - ' + 'Custo: ' + custo.vchDescricao Descricao,
			null,
			null,
			null,
			107 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso join {{ref('rfd_net_custoreembolso')}} custo
				on Reembolso.tnyCustoReembolsoOnline = custo.tnyCustoReembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Online - Taxa:' Descricao,
			null,
			null,
			numPercTaxaOnline,
			108 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Físico - ' + 'Data Limite: ' + isnull(to_char(sdtLimiteReembolsoFisico, 'DD/MM/YYYY'),'') Descricao,
			null,
			null,
			null,
			109 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Físico - ' + 'Responsável: ' + responsavel.vchDescricao Descricao,
			null,
			null,
			null,
			110 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso join {{ref('rfd_net_responsabilidadeservico')}} responsavel
				on Reembolso.tnyResponsavelReembolsoFisico = responsavel.tnyResponsavel

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Físico - ' + 'Custo: ' + custo.vchDescricao Descricao,
			null,
			null,
			null,
			111 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso join {{ref('rfd_net_custoreembolso')}} custo
				on Reembolso.tnyCustoReembolsoFisico = custo.tnyCustoReembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Físico - Taxa TED/DOC:' Descricao,
			null,
			null,
			numPercTaxaTedDoc,
			112 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	Reembolso.Proposta_ID,
			62 tnyServico,
			'Reembolso Físico - Taxa PIX:' Descricao,
			null,
			null,
			numPercTaxaPIX,
			113 ID
	from	{{ref('rfd_net_propostaservico_reembolso')}} Reembolso

	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: Valor (Pré-Pago)' Descricao,
			null,
			null,
			numValorTagPrePago,
			114 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag

	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: Valor Devolução (Pré-Pago)' Descricao,
			null,
			null,
			numValorDevolucaoPrePago,
			115 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag

	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: ' + custo_responsabilidade.vchDescricao Descricao,
			null,
			null,
			null,
			116 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag join {{ref('rfd_net_custoresponsabilidadeservico')}} custo_responsabilidade
				on ComodatoTag.tnyCustoResponsavelDevolucaoPrepago = custo_responsabilidade.tnyCustoResponsavel

	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: Qtd Tags Previstas (Pré-Pago)' Descricao,
			null,
			null,
			intQtdTagsPrevistaPrepago,
			117 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag
	
	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: Qtd Tags Previstas (Pós-Pago)' Descricao,
			null,
			null,
			intQtdTagsPrevistaPospago,
			118 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag 

	union all

	select	ComodatoTag.Proposta_ID,
			63 tnyServico,
			'Tag Comodato: Valor Tag Perdida (Pós-Pago)' Descricao,
			null,
			null,
			numValorTagPerdidoPosPago,
			119 ID
	from	{{ref('rfd_net_propostaservico_comodatotag')}} ComodatoTag

	union all

	/*{#select	VendaTag.Proposta_ID,
			64 tnyServico,
			'Quantidade Tag Vendida (' + (case when tnyTipTag = 1 then 'Padrão' when tnyTipTag = 2 then 'Personalizado' else '' end) + ')' Descricao,
			null,
			null,
			intQtdTag,
			120 ID
	from	{{ref('rfd_net_propostaservico_vendatag')}} VendaTag

	union all

	select	VendaTag.Proposta_ID,
			64 tnyServico,
			'Valor Tag Vendida (' + (case when tnyTipTag = 1 then 'Padrão' when tnyTipTag = 2 then 'Personalizado' else '' end) + ')' Descricao,
			null,
			null,
			numValorTag,
			121 ID
	from	{{ref('rfd_net_propostaservico_vendatag')}} VendaTag

	union all#}*/

	select	Setup.Proposta_ID,
			65 tnyServico,
			'Valor Setup' Descricao,
			null,
			null,
			numValor,
			122 ID
	from	{{ref('rfd_net_propostaservico_setup')}} Setup

	union all

	select	Operadores.Proposta_ID,
			66 tnyServico,
			'Diaria Setup (' + tipo.vchDescricao + ') - Responsavel: ' + responsavel.vchDescricao Descricao,
			null,
			null,
			numValorDiariaSetup,
			123 ID
	from	{{ref('rfd_net_propostaservico_operadores')}} Operadores join {{ref('rfd_net_tipofuncaoequipetecnica')}} tipo
				on Operadores.tnyTipoFuncaoEquipeTecnica = tipo.tnyTipoFuncaoEquipeTecnica
			join {{ref('rfd_net_responsabilidadeservico')}} responsavel
				on responsavel.tnyResponsavel = Operadores.tnyResponsavelDiariaSetup

	union all

	select	Operadores.Proposta_ID,
			66 tnyServico,
			'Diaria Operacao (' + tipo.vchDescricao + ') - Responsavel: ' + responsavel.vchDescricao Descricao,
			null,
			null,
			numValorDiariaOperacao,
			124 ID
	from	{{ref('rfd_net_propostaservico_operadores')}} Operadores join {{ref('rfd_net_tipofuncaoequipetecnica')}} tipo
				on Operadores.tnyTipoFuncaoEquipeTecnica = tipo.tnyTipoFuncaoEquipeTecnica
			join {{ref('rfd_net_responsabilidadeservico')}} responsavel
				on responsavel.tnyResponsavel = Operadores.tnyResponsavelDiariaOperacao

	union all

	select	Wifi.Proposta_ID,
			67 tnyServico,
			'Valor Wifi' Descricao,
			null,
			null,
			numValor,
			125 ID
	from	{{ref('rfd_net_propostaservico_wifi')}} Wifi

	union all

	select	Despesas.Proposta_ID,
			68 tnyServico,
			servicos.vchDescricao + ' (' + custo_responsabilidade.vchDescricao + ')' Descricao,
			null,
			null,
			null,
			126 ID
	from	{{ref('rfd_net_propostaservico_despesas')}} Despesas join {{ref('rfd_net_despesasoutrosservicos')}} servicos
				on Despesas.tnyDespesa = servicos.tnyDespesa
			join {{ref('rfd_net_custoresponsabilidadeservico')}} custo_responsabilidade
				on custo_responsabilidade.tnyCustoResponsavel = Despesas.tnyCustoResponsavel

	union all

	select	BIAvancado.Proposta_ID,
			69 tnyServico,
			'Valor BI' + isnull(' (' + periodicidade.vchDescricao +')','')  Descricao,
			null,
			null,
			numValor,
			127 ID
	from	{{ref('rfd_net_propostaservico_biavancado')}} BIAvancado left join {{ref('rfd_net_periodicidadecobrancaservico')}} periodicidade
				on BIAvancado.tnyPeriodicidadeCobranca = periodicidade.tnyPeriodicidadeCobranca

	union all

	select	EnriquecimentoBase.Proposta_ID,
			70 tnyServico,
			'Valor por CPF' Descricao,
			null,
			null,
			numValorCPF,
			128 ID
	from	{{ref('rfd_net_propostaservico_enriquecimentobase')}} EnriquecimentoBase

	union all

	select	EnvioSMS.Proposta_ID,
			71 tnyServico,
			'Valor por SMS' Descricao,
			null,
			null,
			numValorSMS,
			129 ID
	from	{{ref('rfd_net_propostaservico_enviosms')}} EnvioSMS

	union all

	select	OutrosEquipamentos.Proposta_ID,
			72 tnyServico,
			equip.vchDescricao Descricao,
			null,
			null,
			numValorEquipamento,
			130 ID
	from	{{ref('rfd_net_propostaservico_outrosequipamentos')}} OutrosEquipamentos join {{ref('rfd_net_equipamentoadicional')}} equip
				on OutrosEquipamentos.tnyEquipamentoAdicional = equip.tnyEquipamentoAdicional

	union all

	/*{#select	Ingresso.Proposta_ID,
			73 tnyServico,
			'Taxa (Faturamento Venda de Ingresso)' Descricao,
			null,
			null,
			numPercTaxa,
			131 ID
	from	{{ref('rfd_net_propostaservico_ingresso')}} Ingresso

	union all#}*/

	select	ReservaMesa.Proposta_ID,
			74 tnyServico,
			'Taxa (Faturamento Reserva Mesa)' Descricao,
			null,
			null,
			numPercTaxa,
			132 ID
	from	{{ref('rfd_net_propostaservico_reservamesa')}} ReservaMesa

	union all

	select	EmissaoNotaFiscal.Proposta_ID,
			75 tnyServico,
			'Valor' Descricao,
			intQtdIni,
			intQtdFim,
			numValor,
			133 ID
	from	{{ref('rfd_net_propostaservico_emissaonotafiscal')}} EmissaoNotaFiscal

	union all

	/*{#select	Bobinas.Proposta_ID,
			76 tnyServico,
			'Valor' Descricao,
			null,
			null,
			numValorUnitario,
			134 ID
	from	{{ref('rfd_net_propostaservico_bobinas')}} Bobinas

	union all#}*/

	select	Delivery.Proposta_ID,
			77 tnyServico,
			'Taxa' Descricao,
			null,
			null,
			numPercTaxa,
			135 ID
	from	{{ref('rfd_net_propostaservico_delivery')}} Delivery

	union all

	select	RetencaoFornecedores.Proposta_ID,
			78 tnyServico,
			'Taxa (' + vchNome + ' - ' + vchDocumento + ')' Descricao,
			null,
			null,
			numPercTaxa,
			136 ID
	from	{{ref('rfd_net_propostaservico_retencaofornecedores')}} RetencaoFornecedores

	union all

	select	RetencaoFornecedores.Proposta_ID,
			78 tnyServico,
			'Valor Estimado (' + vchNome + ' - ' + vchDocumento + ')' Descricao,
			null,
			null,
			numValorEstimado,
			137 ID
	from	{{ref('rfd_net_propostaservico_retencaofornecedores')}} RetencaoFornecedores

	union all

	select	Operadores.Proposta_ID,
			66 tnyServico,
			'Cobrança de Diária Extra: ' + (case when bitCobrancaDiariaExtra = 1 then 'Sim' else 'Não' end) Descricao,
			null,
			null,
			null,
			138 ID
	from	{{ref('rfd_net_propostaservico_operadores')}} Operadores
) C join {{ref('rfd_net_cliente')}} cl
		on c.Proposta_ID = cl.Proposta_ID
	join {{ref('rfd_net_servico')}} s
		on c.tnyServico = s.tnyServico
