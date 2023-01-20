{% macro fin_net_contratos__sql() %}

{%- set partition_order = 'dms_timestamp' -%}
{%- set partition_alias = 'c.' -%}

select	isnull(p1.Proprietario_ID,p2.Proprietario_ID) CodCliente, 
		isnull(p1.vchNomeFantasia,p2.vchNomeFantasia) Cliente, 
		isnull(p1.vchDocumento,p2.vchDocumento) DocumentoCliente, 
		isnull(p1.vchRepresentanteComercial,p2.vchRepresentanteComercial) RepresentanteLegal, 
		isnull(p1.vchEmailComercial,p2.vchEmailComercial) EmailRepresentanteLegal, 
		isnull(p1.vchTelefoneComercial,p2.vchTelefoneComercial) TelefoneRepresentanteLegal,
		isnull(p1.vchContatoComercial,p2.vchContatoComercial) RepresentanteComercial,
		isnull(p1.vchEmailContatoComercial,p2.vchEmailContatoComercial) EmailRepresentanteComercial,
		isnull(p1.vchTelefoneContatoComercial,p2.vchTelefoneContatoComercial) TelefoneRepresentanteComercial,
		isnull(p1.vchRepresentanteFinanceiro,p2.vchRepresentanteFinanceiro) RepresentanteFinanceiro, 
		isnull(p1.vchEmailFinanceiro,p2.vchEmailFinanceiro) EmailRepresentanteFinanceiro, 
		isnull(p1.vchTelefoneFinanceiro,p2.vchTelefoneFinanceiro) TelefoneRepresentanteFinanceiro, 
		isnull(p1.vchContatoOperacional,p2.vchContatoOperacional) RepresentanteOperacional, 
		isnull(p1.vchEmailContatoOperacional,p2.vchEmailContatoOperacional) EmailRepresentanteOperacional,
		isnull(p1.vchTelefoneContatoOperacional,p2.vchTelefoneContatoOperacional) TelefoneRepresentanteOperacional,
		pr.Proposta_ID CodContrato, 
		sp.tnySituacaoProposta CodSituacaoContrato, 
		sp.vchDescricao SituacaoContrato, 
		pr.sdtInicioContrato InicioContrato, 
		pr.sdtTerminoContrato TerminoContrato, 
		c.intCodigoCliente CodEvento, 
		c.vchNomeFantasia Evento, 
		te.vchDescricao TipoEvento, 
		c.chrSiglaUFEvento UFEvento, 
		c.vchMunicipio MunicipioEvento, 
		pa.vchNomePais PaisEvento, 
		m.vchDescricao Modelo, 
		ta.vchDescricao TipoAdquirencia, 
		(
			select
                listagg(rtrim(toe.vchDescricao), ' + ')
            from
                {{ref('rfd_net_clientetipooperacaoevento')}} ctoe
            join
                {{ref('rfd_net_tipooperacaoevento')}} toe
            on
                ctoe.tnyTipoOperacaoEvento = toe.tnyTipoOperacaoEvento
            where
                1=1
                and ctoe.sntCodigoEmpresa = c.sntCodigoEmpresa
                and ctoe.intCodigoCliente = c.intCodigoCliente
        ) as TipoOperacaoEvento,
		( case
			when pr.bitReembolsoEvento = 0 and pr.bitReembolsoOnline = 0 and pr.bitReembolsoPayPal = 0 and pr.bitReembolsoFormulario = 0 then 'Não'
			else 'Sim'
		end ) EventoFazReembolso,
		( case
			when pr.bitReembolsoEvento = 1 then 'Sim'
			else 'Não'
		end ) ReembolsoEvento,
		( case
			when pr.bitReembolsoOnline = 1 then 'Sim'
			else 'Não'
		end ) ReembolsoOnline,
		( case
			when pr.bitReembolsoPayPal = 1 then 'Sim'
			else 'Não'
		end ) ReembolsoPayPal,
		( case
			when pr.bitReembolsoFormulario = 1 then 'Sim'
			else 'Não'
		end ) ReembolsoFormulario,
		f.vchNome Finder, isnull(pr.vchObservacao,'') Observacoes, 
		isnull(pr.vchInfoAdicionaisOperacao,'') InformacoesOperacionais, 
		isnull(pr.vchInfoAdicionaisFinanceiro,'') InformacoesFinanceiro,
		isnull(b.vchNomeReduzido,'') Banco,
		b.intCodigoBanco CodBanco,
		isnull(tcb.vchDescricao,'') TipoConta,
		isnull(db.vchAgencia,'') Agencia,
		isnull(db.vchConta,'') Conta,
		isnull(db.vchDigito,'') Digito,
		isnull(db.vchDocumento,'') DocumentoConta,
		isnull(db.vchRazaoSocial,'') RazaoSocialConta,
		isnull(db.vchChavePix,'') ChavePIX,
		(case db.bitRepasseAutomatico when 1 then 'Sim' when 0 then 'Não' else 'Não informado' end) RepasseAutomatico,
		(case when sp.tnySituacaoProposta in (2,3) then 'ANTIGO' when sp.tnySituacaoProposta in (10,11) then 'NOVO' else '' end) ModuloContrato,
		isnull(tfe.vchDescricao,'Não informado') PeriodicidadeFaturamento,
		isnull(pl.vchDescricao,'NetPDV') Produto,
		pr.dtmCriacao DataCriacaoProposta,
		pr.dtmUltimaAlteracao DataUltimaAlteracaoProposta,
		(case
			when sp.tnySituacaoProposta = 11 then 
				(	select	ppc.dtmParecer
					from	{{ref('rfd_net_parecerpropostacontrato')}} ppc
					where	ppc.Proposta_ID = pr.Proposta_ID
						and ppc.tnySituacaoProposta = 11
						and not exists (
								select	1
								from	{{ref('rfd_net_parecerpropostacontrato')}} ppc_posterior
								where	ppc_posterior.Proposta_ID = ppc.Proposta_ID
									and ppc_posterior.dtmParecer > ppc.dtmParecer
							)
				) 
				when sp.tnySituacaoProposta = 3 then 
				(	select	(case when pc.dtmParecerComercial > pc.dtmParecerFinanceiro then pc.dtmParecerComercial else pc.dtmParecerFinanceiro end )
					from	{{ref('rfd_net_parecercontrato')}} pc
					where	pc.Proposta_ID = pr.Proposta_ID
						and pc.tnyStatusAprovacaoComercial = 2
						and pc.tnyStatusAprovacaoFinanceiro = 2
						and not exists (
								select	1
								from	{{ref('rfd_net_parecercontrato')}} pc_posterior
								where	pc_posterior.Proposta_ID = pc.Proposta_ID
									and (case when pc_posterior.dtmParecerComercial > pc_posterior.dtmParecerFinanceiro then pc_posterior.dtmParecerComercial else pc_posterior.dtmParecerFinanceiro end )> (case when pc.dtmParecerComercial > pc.dtmParecerFinanceiro then pc.dtmParecerComercial else pc.dtmParecerFinanceiro end )
							)
				) 
		end) DataContratoAssinadoBackoffice,
		po.vchDescricao Polo,
		pa.vchCodigoMoeda as CodMoeda,
		pa.chrSigla as SiglaPais,
		pa.Pais_id,
        c.dms_timestamp
from {{ref('rfd_net_cliente')}} c
left join {{ref('rfd_net_proposta')}} pr
    on c.Proposta_Id = pr.Proposta_ID
join {{ref('rfd_net_proprietario')}} p1
    on pr.Proprietario_ID = p1.Proprietario_ID
join {{ref('rfd_net_proprietario')}} p2
    on c.Proprietario_ID = p2.Proprietario_ID
join {{ref('rfd_net_pais')}} pa
    on c.Pais_id = pa.Pais_id
join {{ref('rfd_net_finder')}} f
    on c.Finder_ID = f.Finder_ID
join {{ref('rfd_net_modeloevento')}} m
    on c.tnyModeloEvento = m.tnyModeloEvento
join {{ref('rfd_net_situacaoproposta')}} sp
    on pr.tnySituacaoProposta = sp.tnySituacaoProposta
join {{ref('rfd_net_tipoevento')}} te
    on c.tnyTipoEvento = te.tnyTipoEvento
left join {{ref('rfd_net_tipoadquirencia')}} ta
    on ta.tnyTipoAdquirencia = c.tnyTipoAdquirencia
left join {{ref('rfd_net_dadosbancarios')}} db
    on db.Proposta_ID = c.Proposta_ID
left join {{ref('rfd_net_banco')}} b
    on b.intCodigoBanco = db.intCodigoBanco
left join {{ref('rfd_net_tipocontabancaria')}} tcb
    on tcb.tnyTipoContaBancaria = db.tnyTipoContaBancaria
left join {{ref('rfd_net_tipofaturamentoevento')}} tfe
    on tfe.tnyTipoFaturamentoEvento = pr.tnyTipoFaturamentoEvento
left join {{ref('rfd_net_plataforma')}} pl
    on pl.tnyPlataforma = pr.tnyPlataforma
left join {{ref('rfd_net_polo')}} po
    on po.tnyPolo = pr.tnyPolo
where sp.tnySituacaoProposta in (2,3,9,10,11) -- somente contratos aprovados ou assinados
{{
	lambda_filter(
		column_name=partition_order,
		column_table_alias=partition_alias
	)
}}

{% endmacro%}