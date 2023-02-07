{{
    config(
        materialized='incremental',
        unique_key=[]
    )
}}

------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Identifica os eventos que devem ser retornados
-- Monta uma tabela temporaria de evento para melhorar a performance das consultas
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
with cte_Cliente as (
	select
		c.sntCodigoEmpresa,
		c.intCodigoCliente,
		c.vchNomeFantasia,
		c.tnyTipoAdquirencia,
		c.vchCNPJAdquirenteEC
	from	Cliente c (nolock)
	where	1=1
		and exists (
					select	1
					from	Transacao t (nolock)
					where	t.sntCodigoEmpresa = c.sntCodigoEmpresa
						and t.intCodigoCliente = c.intCodigoCliente
						{% if is_incremental %}
						and convert(datetime,t.sdtDataHora) >= @dtmInicio
						and convert(datetime,t.sdtDataHora) <= @dtmFim
						{% endif %}
						and t.tnyStatus in (2,8)
					)
	
	union distinct
	
	select	c.sntCodigoEmpresa, c.intCodigoCliente, c.vchNomeFantasia, c.tnyTipoAdquirencia, c.vchCNPJAdquirenteEC
	from	Cliente c (nolock)
	where	1=1
		and exists (
					select	1
					from	MovimentoBaladeiroEvento mbe (nolock)
					where	 mbe.intCodigoCliente = c.intCodigoCliente
						{% if is_incremental %}
						and convert(datetime,mbe.sdtDataHora) >= @dtmInicio
						and convert(datetime,mbe.sdtDataHora) <= @dtmFim
						{% endif %}
						and mbe.tnyStatus in (2,8,14)
						and mbe.bitEstornoValorVencimento = 0
						and mbe.bitCreditoAnoAnterior = 0
					)
	
	union distinct 
	
	select	c.sntCodigoEmpresa, c.intCodigoCliente, c.vchNomeFantasia, c.tnyTipoAdquirencia, c.vchCNPJAdquirenteEC
	from	Cliente c (nolock)
	where	1=1
		and exists (
					select	1
					from	PagamentoAdquirente pa(nolock)
					where	 pa.intCodigocLiente = c.intCodigoCliente
						{% if is_incremental %}
						and convert(datetime,pa.sdtDataHora) >= @dtmInicio
						and convert(datetime,pa.sdtDataHora) <= @dtmFim
						{% endif %}
						and pa.tnyStatus = 2
					)
)
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CRIA UMA TABELA AUXILIAR COM OS DADOS DA TABELA TRANSACAO
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
, cte_Transacao as (
	select
			t.*,
			(case
				when extract(hour from sdtDataHora) < 8 then sdtDataHora - interval '1 days'
				else sdtDataHora
			end)::date as dtmReferencia
	from	Transacao t (nolock) join #Cliente c (nolock)
				on t.sntCodigoEmpresa = c.sntCodigoEmpresa
				and t.intCodigoCliente = c.intCodigoCliente
	where	1=1
		{% if is_incremental %}
		and convert(datetime,t.sdtDataHora) >= @dtmInicio
		and convert(datetime,t.sdtDataHora)<= @dtmFim
		{% endif %}
		and t.tnyStatus in (2,8)
)
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CONSULTA PRINCIPAL
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
select
		dtmReferencia DataReferencia,
		ID,
		TABELA,
		Consulta.Codigo CodigoOperacao, 
		upper(Consulta.Tipo) Tipo,
		Consulta.DataHora DataHoraRealizacao, 
		Consulta.DataHoraCadastro DataHoraCadastro, 
		upper(Consulta.Operacao) Operacao,
		Consulta.CodigoEvento CodigoEvento,
		upper(Consulta.Evento) Evento,
		coalesce(Consulta.ClienteData_ID, 0) CodSessao,
		Consulta.CodigoPonto CodigoPonto, 
		upper(Consulta.NomePonto) NomePonto, 
		upper(Consulta.TipoPonto) TipoPonto,
		Consulta.Operador Operador,   
		Consulta.Terminal Terminal, 
		Consulta.TerminalLogico TerminalLogico,
		Consulta.TerminalFisico TerminalFisico,
		isnull(Consulta.Cartao,'') Cartao,
		upper(Consulta.Situacao) Situacao,
		Consulta.Documento Documento,
		isnull(upper(Consulta.Nome), '') Nome, 
		Consulta.Nascimento Nascimento,
		isnull(Consulta.Email,'') Email,
		isnull(Consulta.Telefone, '') Telefone, 
		isnull(upper(Consulta.UF),'') UF,        
		isnull(upper(Consulta.Cidade), '') Cidade,
		Consulta.DataHoraAdquirente DataHoraAdquirente,
		upper(Consulta.FormaPagamento) FormaPagamento,
		Consulta.Valor,
		upper(Consulta.Adquirente) Adquirente,
		Consulta.NSU NSU,
		Consulta.CodigoAutorizacao CodigoAutorizacao,
		Consulta.TransacaoAdquirente TransacaoAdquirente,
		Consulta.PaymentID PaymentID,
		upper(Consulta.BandeiraCartao) BandeiraCartao,
		Consulta.UltimosDigitosCartao UltimosDigitosCartao,
		Consulta.vchCNPJAdquirenteEC CNPJAdquirenteEC,
		Consulta.vchCodigoAtivacaoECPagSeguro CodigoAtivacaoECPagSeguro,
		Consulta.AdquirenteZigNet AdquirenteZigNet,
		Consulta.ExibeRelatorioConferenciaAdquirencia,
		isnull(Consulta.ModalidadePagamento,'') ModalidadePagamento,
		Consulta.QtdParcelas,
		Consulta.ValorBonus
from        
(        
  
-- 1- TRANSACOES DE FICHA E CASHLESS - SEM MULTIPLOS PAGAMENTOS
select	t.Transacao_Id Codigo,
		case                
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (302) then 'FICHA'              
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (300, 301, 308, 309) then 'CASHLESS'
			else ''
		end collate Latin1_General_CI_AI Tipo,
		(case 
			when pa.tnyTipoOperacao = 2 then pa.sdtDataHora
			else t.sdtDataHora
		end) DataHora, 
		t.dtmDataHoraCadastro DataHoraCadastro, 
		pr.vchNomeExpandido collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto,
		(p.vchNomePonto collate Latin1_General_CI_AI) NomePonto, 
		isnull(tpv.vchDescricao,'Operacional') collate Latin1_General_CI_AI TipoPonto,
		t.vchloginoperador collate Latin1_General_CI_AI Operador,   
		(t.vchserialterminal collate Latin1_General_CI_AI) Terminal, 
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		case  
			when t.vchNumeroPulseira is not null then t.vchNumeroPulseira  
			else cast(cast(pre.chrNumeroPlastico as bigint) as varchar(16))   
		end collate Latin1_General_CI_AI Cartao,
		stt.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(pes.vchDocumento, '') collate Latin1_General_CI_AI Documento,
		isnull(pes.vchNome, bal.vchNome) collate Latin1_General_CI_AI Nome, 
		isnull(pes.sdtNascimento,bal.sdtNascimento) Nascimento,   
		isnull(pes.vchEmail1,bal.vchEmail) collate Latin1_General_CI_AI Email, 
		isnull(pes.vchTelefone,bal.vchTelefone) collate Latin1_General_CI_AI Telefone, 
		isnull(pes.chrSiglaUF,bal.chrSiglaUF) collate Latin1_General_CI_AI UF,   
		isnull(pes.vchCidade,bal.vchCidade) collate Latin1_General_CI_AI Cidade,
		isnull(pa.sdtDataHoraAdquirente,
			( case 
				when ts.vchDataHoraAdquirencia is not null and isdate(ts.vchDataHoraAdquirencia) = 1 then convert(smalldatetime,ts.vchDataHoraAdquirencia)
				else null
			end )
		) DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(	
			isnull(
				(case 
					when t.sntCodigoProduto in (308,309) and pa.tnyTipoOperacao = 2 then t.numPrecoFace
					when pa.tnyTipoOperacao = 2 then t.numPrecoFace * (-1)
					when pa.tnyTipoOperacao = 1 then t.numPrecoFace
					else t.numPrecoFace
				end)
			,ts.numValorTransacao)
		,0) Valor, 
		isnull(a2.vchDescricao,a1.vchDescricao) collate Latin1_General_CI_AI Adquirente,
		isnull(isnull(pa.vchNSUTerminal,isnull(ts.vchNSUSitef,ts.vchNSULocal)),'') collate Latin1_General_CI_AI NSU,
		isnull(isnull(pa.vchAuthorizationCode,ts.vchCodigoAutorizacao),'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,t.vchTransacaoAdquirente),pa.vchPaymentCode) collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentID,'') collate Latin1_General_CI_AI PaymentID,
		isnull(isnull(pa.vchBandeira,ts.vchBandeiraCartao),'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(isnull(pa.vchUltimosDigitos,ts.vchUltimosDigitosCartao),'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		isnull(tos.vchDescricao,'') collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		t.ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		isnull(pa.PagamentoAdquirente_ID, ts.TransacaoSitef_ID) ID,
		(case
			when pa.PagamentoAdquirente_ID is not null then 'PA' 
			when ts.TransacaoSitef_ID is not null then 'TS'
			else ''
		end) TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		t.dtmReferencia

from	cte_Transacao t (nolock)
		join PontoVenda p (nolock)          
			 on t.sntCodigoEmpresa = p.sntCodigoEmpresa        
			 and t.intCodigoCliente = p.intCodigoCliente            
			 and t.vchCodigoPonto = p.vchCodigoPonto    
		join Cliente c (nolock)
			on t.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and t.intCodigoCliente = c.intCodigoCliente 
		join TerminalPos tpos (nolock)  
			on t.vchSerialTerminal = tpos.vchSerialTerminal  
		join Produto pr (nolock)           
			 on t.sntCodigoOperadora = pr.sntCodigoOperadora            
			 and t.sntCodigoProduto = pr.sntCodigoProduto                        
		left Join FormaPagamento fp (nolock)        
			on t.tnyFormaPagamento = fp.tnyFormaPagamento 
		left join         
			(	select distinct ts.intCodigoCliente, vchLoginOperador, vchSerialTerminal, intCodigoControle, tnyTipoOperacaoSitef, numValorTransacao, 
					sdtData, sdtDataHora, vchGrupoModalidadeSitef, vchSubgrupoModalidadeSitef, vchNsuSitef, vchNsuHostAutorizador, vchUltimosDigitosCartao,
					vchCodigoAutorizacao, Sitef_ID, intAdquirente, vchBandeiraCartao, vchTipoCartaoAdquirente, vchNumeroSerialAPOS, vchNumeroLogicoAPOS,
					vchDataHoraAdquirencia, vchNSULocal, TransacaoSitef_ID
				from TransacaoSitef ts (nolock) join #Cliente c (nolock)
						on ts.intCodigoCliente = c.intCodigoCliente
				where ts.sdtDataHora >= @dtmInicio        
					and ts.sdtDataHora <= @dtmFim
			) ts        
			on t.vchSerialTerminal collate Latin1_General_CI_AI = ts.vchserialterminal collate Latin1_General_CI_AI  
			and t.intCodigoControle = ts.intCodigoControle
			and t.intCodigoCliente = ts.intCodigoCliente
		left join tipooperacaositef tos (nolock)        
			on ts.tnytipooperacaositef = tos.tnytipooperacaositef        
		left join grupomodalidadesitef gm (nolock)        
			on ts.vchgrupomodalidadesitef = gm.vchgrupomodalidadesitef        
			and ts.intAdquirente = gm.intAdquirente        
		left join Pessoa pes (nolock)        
			on t.Pessoa_ID = pes.Pessoa_ID        
		left join Baladeiro bal (nolock)        
			on pes.vchDocumento = bal.vchDocumento        
		left join StatusTransacao stt (nolock)        
			on t.tnyStatus = stt.tnyStatus
		left join ProdutoEstoque pre (nolock)        
			on t.vchCodigoHello = pre.vchCodigoHello    
		left join TipoPontoVenda tpv
			on t.tnyTipoAtivacaoCartao = tpv.tnyTipoPontoVenda
		left join Adquirente a1 (nolock)
			on ts.intAdquirente = a1.intAdquirente
		left join PagamentoAdquirente pa (nolock)
			on pa.intCodigoControle = t.intCodigoControle 
			and pa.vchSerialTerminal collate Latin1_General_CI_AI = t.vchSerialTerminal collate Latin1_General_CI_AI
			and pa.intCodigoCliente = t.intCodigoCliente
			and pa.tnyStatus = 2
			and pa.tnyTipoOperacao in (1,2)
		left join Adquirente a2 (nolock)
			on pa.intAdquirente = a2.intAdquirente
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente

where	t.tnyFormaPagamento <> 33
	and not exists ( select 1 from TransacaoAplicativo ta (nolock) where t.Transacao_Id = ta.Transacao_ID )
	and ( 
			exists ( select 1 from TransacaoSitef tsf (nolock) where t.vchSerialTerminal collate Latin1_General_CI_AI = tsf.vchserialterminal collate Latin1_General_CI_AI and t.intCodigoControle = tsf.intCodigoControle )
			or
			exists ( select 1 from PagamentoAdquirente pad (nolock) where t.vchSerialTerminal collate Latin1_General_CI_AI = pa.vchserialterminal collate Latin1_General_CI_AI and t.intCodigoControle = pa.intCodigoControle )
		)

union all 

-- 2- TRANSACOES DE FICHA E CASHLESS - COM MULTIPLOS PAGAMENTOS - TABELA TRANSACAO SITEF
select	t.Transacao_Id Codigo,
		case                
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (302) then 'FICHA'              
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (300, 301, 308, 309) then 'CASHLESS'
			else ''
		end collate Latin1_General_CI_AI Tipo,
		t.sdtDataHora DataHora, 
		t.dtmDataHoraCadastro DataHoraCadastro, 
		pr.vchNomeExpandido collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto,
		(p.vchNomePonto collate Latin1_General_CI_AI) NomePonto, 
		isnull(tpv.vchDescricao,'Operacional') collate Latin1_General_CI_AI TipoPonto,
		t.vchloginoperador collate Latin1_General_CI_AI Operador,   
		(t.vchserialterminal collate Latin1_General_CI_AI) Terminal, 
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		case  
			when t.vchNumeroPulseira is not null then t.vchNumeroPulseira  
			else cast(cast(pre.chrNumeroPlastico as bigint) as varchar(16))   
		end collate Latin1_General_CI_AI Cartao,
		stt.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(pes.vchDocumento, '') collate Latin1_General_CI_AI Documento,
		isnull(pes.vchNome, bal.vchNome) collate Latin1_General_CI_AI Nome, 
		isnull(pes.sdtNascimento,bal.sdtNascimento) Nascimento,   
		isnull(pes.vchEmail1,bal.vchEmail) collate Latin1_General_CI_AI Email, 
		isnull(pes.vchTelefone,bal.vchTelefone) collate Latin1_General_CI_AI Telefone, 
		isnull(pes.chrSiglaUF,bal.chrSiglaUF) collate Latin1_General_CI_AI UF,   
		isnull(pes.vchCidade,bal.vchCidade) collate Latin1_General_CI_AI Cidade,
		( case 
			when ts.vchDataHoraAdquirencia is not null and isdate(ts.vchDataHoraAdquirencia) = 1 then convert(smalldatetime,ts.vchDataHoraAdquirencia)
			else null
		end ) DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(tfp.numValor,0) Valor,
		isnull(a1.vchDescricao,'') Adquirente,
		isnull(ts.vchNSUSitef,ts.vchNSULocal) collate Latin1_General_CI_AI NSU,
		isnull(ts.vchCodigoAutorizacao,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(t.vchTransacaoAdquirente,'') collate Latin1_General_CI_AI TransacaoAdquirente,  
		'' collate Latin1_General_CI_AI PaymentID,
		isnull(ts.vchBandeiraCartao,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(ts.vchUltimosDigitosCartao,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		isnull(tos.vchDescricao,'') collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		t.ClienteData_ID,
		null vchCNPJAdquirenteEC,
		null vchCodigoAtivacaoECPagSeguro,
		'Não Informado' AdquirenteZigNet,
		ts.TransacaoSitef_ID ID,
		'TS' TABELA,
		(1) ExibeRelatorioConferenciaAdquirencia,
		'' ModalidadePagamento,
		1 QtdParcelas,
		null ValorBonus,
		t.dtmReferencia

from	cte_Transacao t (nolock)
		join PontoVenda p (nolock)          
			 on t.sntCodigoEmpresa = p.sntCodigoEmpresa        
			 and t.intCodigoCliente = p.intCodigoCliente            
			 and t.vchCodigoPonto = p.vchCodigoPonto    
		join Cliente c (nolock)
			on t.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and t.intCodigoCliente = c.intCodigoCliente 
		join TerminalPos tpos (nolock)  
			on t.vchSerialTerminal = tpos.vchSerialTerminal  
		join Produto pr (nolock)           
			 on t.sntCodigoOperadora = pr.sntCodigoOperadora            
			 and t.sntCodigoProduto = pr.sntCodigoProduto                        
		left join TransacaoFormaPagamento tfp (nolock)
			on tfp.Transacao_ID = t.Transacao_ID
		left Join FormaPagamento fp (nolock)        
			on tfp.tnyFormaPagamento = fp.tnyFormaPagamento  
		join         
			(	select distinct ts.intCodigoCliente, vchLoginOperador, vchSerialTerminal, intCodigoControle, tnyTipoOperacaoSitef, numValorTransacao, 
					sdtData, sdtDataHora, vchGrupoModalidadeSitef, vchSubgrupoModalidadeSitef, vchNsuSitef, vchNsuHostAutorizador, vchUltimosDigitosCartao,       
					vchCodigoAutorizacao, Sitef_ID, intAdquirente, vchBandeiraCartao, vchTipoCartaoAdquirente, vchNumeroSerialAPOS, vchNumeroLogicoAPOS,
					vchDataHoraAdquirencia, vchNSULocal, TransacaoSitef_ID
				from TransacaoSitef ts (nolock) join #Cliente c (nolock)
						on ts.intCodigoCliente = c.intCodigoCliente
				where ts.sdtDataHora >= @dtmInicio        
					and ts.sdtDataHora <= @dtmFim
			) ts        
			on tfp.vchSerialTerminal collate Latin1_General_CI_AI = ts.vchserialterminal collate Latin1_General_CI_AI  
			and tfp.intCodigoControle = ts.intCodigoControle
			and tfp.numValor = ts.numValorTransacao
			and tfp.dtmDataHora = ts.sdtDataHora      
		left join tipooperacaositef tos (nolock)        
			on ts.tnytipooperacaositef = tos.tnytipooperacaositef        
		left join grupomodalidadesitef gm (nolock)        
			on ts.vchgrupomodalidadesitef = gm.vchgrupomodalidadesitef        
			and ts.intAdquirente = gm.intAdquirente        
		left join Pessoa pes (nolock)        
			on t.Pessoa_ID = pes.Pessoa_ID        
		left join Baladeiro bal (nolock)        
			on pes.vchDocumento = bal.vchDocumento        
		left join StatusTransacao stt (nolock)        
			on t.tnyStatus = stt.tnyStatus
		left join ProdutoEstoque pre (nolock)        
			on t.vchCodigoHello = pre.vchCodigoHello    
		left join TipoPontoVenda tpv
			on t.tnyTipoAtivacaoCartao = tpv.tnyTipoPontoVenda
		left join Adquirente a1 (nolock)
			on ts.intAdquirente = a1.intAdquirente

where	t.tnyFormaPagamento = 33 -- MULTIPLOS PAGAMENTOS
	and not exists ( select 1 from TransacaoAplicativo ta (nolock) where t.Transacao_Id = ta.Transacao_ID )

union all  

-- 3- TRANSACOES DE FICHA E CASHLESS - COM MULTIPLOS PAGAMENTOS - TABELA PAGAMENTO ADQUIRENTE
select	t.Transacao_Id Codigo,
		case                
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (302) then 'FICHA'              
			when t.sntCodigoOperadora = 141 and t.sntCodigoProduto in (300, 301, 308, 309) then 'CASHLESS'
			else ''
		end collate Latin1_General_CI_AI Tipo,
		(case 
			when pa.tnyTipoOperacao = 2 then pa.sdtDataHora
			else t.sdtDataHora
		end) DataHora, 
		t.dtmDataHoraCadastro DataHoraCadastro, 
		pr.vchNomeExpandido collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto,
		(p.vchNomePonto collate Latin1_General_CI_AI) NomePonto, 
		isnull(tpv.vchDescricao,'Operacional') collate Latin1_General_CI_AI TipoPonto,
		t.vchloginoperador collate Latin1_General_CI_AI Operador,   
		(t.vchserialterminal collate Latin1_General_CI_AI) Terminal, 
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		case  
			when t.vchNumeroPulseira is not null then t.vchNumeroPulseira  
			else cast(cast(pre.chrNumeroPlastico as bigint) as varchar(16))   
		end collate Latin1_General_CI_AI Cartao,
		stt.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(pes.vchDocumento, '') collate Latin1_General_CI_AI Documento,
		isnull(pes.vchNome, bal.vchNome) collate Latin1_General_CI_AI Nome, 
		isnull(pes.sdtNascimento,bal.sdtNascimento) Nascimento,   
		isnull(pes.vchEmail1,bal.vchEmail) collate Latin1_General_CI_AI Email, 
		isnull(pes.vchTelefone,bal.vchTelefone) collate Latin1_General_CI_AI Telefone, 
		isnull(pes.chrSiglaUF,bal.chrSiglaUF) collate Latin1_General_CI_AI UF,   
		isnull(pes.vchCidade,bal.vchCidade) collate Latin1_General_CI_AI Cidade,
		( pa.sdtDataHoraAdquirente ) DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(	
			(case 
				when t.sntCodigoProduto in (308,309) and pa.tnyTipoOperacao = 2 then t.numPrecoFace
				when pa.tnyTipoOperacao = 2 then pa.numValor * (-1)
				when pa.tnyTipoOperacao = 1 then pa.numValor
				else 0
			end)
		,0) Valor,
		isnull(a2.vchDescricao,'') Adquirente,
		isnull(pa.vchNSUTerminal,'') collate Latin1_General_CI_AI NSU,
		isnull(pa.vchAuthorizationCode,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,t.vchTransacaoAdquirente),pa.vchPaymentCode) collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentID,'') collate Latin1_General_CI_AI PaymentID,
		isnull(pa.vchBandeira,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(pa.vchUltimosDigitos,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		t.ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		t.dtmReferencia

from	PagamentoAdquirente pa (nolock)
		join cte_Transacao t (nolock) 
			on pa.intCodigoControle = t.intCodigoControle 
			and pa.vchSerialTerminal collate Latin1_General_CI_AI = t.vchSerialTerminal collate Latin1_General_CI_AI
			and pa.intCodigoCliente = t.intCodigoCliente
		join PontoVenda p (nolock)          
			 on t.sntCodigoEmpresa = p.sntCodigoEmpresa        
			 and t.intCodigoCliente = p.intCodigoCliente            
			 and t.vchCodigoPonto = p.vchCodigoPonto    
		join Cliente c (nolock)
			on t.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and t.intCodigoCliente = c.intCodigoCliente 
		join TerminalPos tpos (nolock)  
			on t.vchSerialTerminal = tpos.vchSerialTerminal  
		join Produto pr (nolock)           
			 on t.sntCodigoOperadora = pr.sntCodigoOperadora            
			 and t.sntCodigoProduto = pr.sntCodigoProduto                        
		left Join FormaPagamento fp (nolock)        
			on pa.tnyFormaPagamento = fp.tnyFormaPagamento       
		left join Pessoa pes (nolock)        
			on t.Pessoa_ID = pes.Pessoa_ID        
		left join Baladeiro bal (nolock)        
			on pes.vchDocumento = bal.vchDocumento        
		left join StatusTransacao stt (nolock)        
			on t.tnyStatus = stt.tnyStatus
		left join ProdutoEstoque pre (nolock)        
			on t.vchCodigoHello = pre.vchCodigoHello    
		left join TipoPontoVenda tpv
			on t.tnyTipoAtivacaoCartao = tpv.tnyTipoPontoVenda
		left join Adquirente a2 (nolock)
			on pa.intAdquirente = a2.intAdquirente
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente

where	t.tnyFormaPagamento = 33 -- MULTIPLOS PAGAMENTOS
	and pa.tnyStatus = 2
	and pa.tnyTipoOperacao in (1,2)
	and not exists ( select 1 from TransacaoAplicativo ta (nolock) where t.Transacao_Id = ta.Transacao_ID )

union all  
  
-- 4- TRANSACOES NADAPAY - SEM MULTIPLOS PAGAMENTOS
select	t.Transacao_Id Codigo,
		'NADAPAY' collate Latin1_General_CI_AI Tipo,
		(case 
			when pa.tnyTipoOperacao = 2 then pa.sdtDataHora
			else t.sdtDataHora
		end) DataHora, 
		t.dtmDataHoraCadastro DataHoraCadastro, 
		'Compra NadaPay' Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto,
		(p.vchNomePonto collate Latin1_General_CI_AI) NomePonto, 
		isnull(tpv.vchDescricao,'Operacional') collate Latin1_General_CI_AI TipoPonto,
		'' collate Latin1_General_CI_AI Operador,  
		'' collate Latin1_General_CI_AI Terminal,   
		'' collate Latin1_General_CI_AI TerminalLogico, 
		'' collate Latin1_General_CI_AI TerminalFisico, 
		'' collate Latin1_General_CI_AI Cartao,
		stt.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(pes.vchDocumento, '') collate Latin1_General_CI_AI Documento,
		isnull(pes.vchNome, bal.vchNome) collate Latin1_General_CI_AI Nome, 
		isnull(pes.sdtNascimento,bal.sdtNascimento) Nascimento,   
		isnull(pes.vchEmail1,bal.vchEmail) collate Latin1_General_CI_AI Email, 
		isnull(pes.vchTelefone,bal.vchTelefone) collate Latin1_General_CI_AI Telefone, 
		isnull(pes.chrSiglaUF,bal.chrSiglaUF) collate Latin1_General_CI_AI UF,   
		isnull(pes.vchCidade,bal.vchCidade) collate Latin1_General_CI_AI Cidade,
		isnull(pa.sdtDataHoraAdquirente,ta.dtmRealizacaoAdquirente) DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(	
			(case 
				when t.sntCodigoProduto in (308,309) and pa.tnyTipoOperacao = 2 then t.numPrecoFace
				when pa.tnyTipoOperacao = 2 then t.numPrecoFace * (-1)
				when pa.tnyTipoOperacao = 1 then t.numPrecoFace
				else 0
			end)
		,0) Valor,
		isnull(a2.vchDescricao,a1.vchDescricao) Adquirente,
		isnull(isnull(pa.vchNSUTerminal,ta.vchNSUTerminal),'') collate Latin1_General_CI_AI NSU,
		isnull(isnull(pa.vchAuthorizationCode,ta.vchAuthorizationCode),'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,ta.vchTransacaoAdquirente),pa.vchPaymentCode) collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentID,ta.vchPaymentId) collate Latin1_General_CI_AI PaymentID,
		isnull(isnull(pa.vchBandeira,mp.vchBandeiraCartao),'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(isnull(pa.vchUltimosDigitos,mp.vchUltimosDigitosCartao),'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		t.ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		t.dtmReferencia

from	cte_Transacao t (nolock) join PontoVenda p (nolock)          
			 on t.sntCodigoEmpresa = p.sntCodigoEmpresa        
			 and t.intCodigoCliente = p.intCodigoCliente            
			 and t.vchCodigoPonto = p.vchCodigoPonto    
		join Cliente c (nolock)
			on t.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and t.intCodigoCliente = c.intCodigoCliente 
		join TransacaoAplicativo ta (nolock)
			on t.Transacao_Id = ta.Transacao_ID
		left join Adquirente a1 (nolock)
			on ta.intAdquirente = a1.intAdquirente
		Join FormaPagamento fp (nolock)        
			on t.tnyFormaPagamento = fp.tnyFormaPagamento
		join PagamentoAdquirente pa (nolock)
			on pa.Transacao_Id = ta.Transacao_ID
			and pa.tnyFormaPagamento = t.tnyFormaPagamento
			and pa.tnyStatus = 2
			and pa.tnyTipoOperacao in (1,2)
		join Adquirente a2 (nolock)
			on pa.intAdquirente = a2.intAdquirente
		left join Pessoa pes (nolock)        
			on t.Pessoa_ID = pes.Pessoa_ID        
		left join Baladeiro bal (nolock)        
			on pes.vchDocumento = bal.vchDocumento        
		left join StatusTransacao stt (nolock)        
			on t.tnyStatus = stt.tnyStatus
		left join TipoPontoVenda tpv
			on t.tnyTipoAtivacaoCartao = tpv.tnyTipoPontoVenda
		left join MetodoPagamentoBaladeiro mp (nolock)
			on ta.MetodoPagamento_ID = mp.MetodoPagamento_ID
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente

where	t.tnyFormaPagamento <> 33

union all  
  
-- 5- TRANSACOES NADAPAY - COM MULTIPLOS PAGAMENTOS
select	t.Transacao_Id Codigo,
		'NADAPAY' collate Latin1_General_CI_AI Tipo,
		(case 
			when pa.tnyTipoOperacao = 2 then pa.sdtDataHora
			else t.sdtDataHora
		end) DataHora, 
		t.dtmDataHoraCadastro DataHoraCadastro, 
		'Compra NadaPay' Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto,
		(p.vchNomePonto collate Latin1_General_CI_AI) NomePonto, 
		isnull(tpv.vchDescricao,'Operacional') collate Latin1_General_CI_AI TipoPonto,
		'' collate Latin1_General_CI_AI Operador,  
		'' collate Latin1_General_CI_AI Terminal, 
		'' collate Latin1_General_CI_AI TerminalLogico, 
		'' collate Latin1_General_CI_AI TerminalFisico,   
		'' collate Latin1_General_CI_AI Cartao,
		stt.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(pes.vchDocumento, '') collate Latin1_General_CI_AI Documento,
		isnull(pes.vchNome, bal.vchNome) collate Latin1_General_CI_AI Nome, 
		isnull(pes.sdtNascimento,bal.sdtNascimento) Nascimento,   
		isnull(pes.vchEmail1,bal.vchEmail) collate Latin1_General_CI_AI Email, 
		isnull(pes.vchTelefone,bal.vchTelefone) collate Latin1_General_CI_AI Telefone, 
		isnull(pes.chrSiglaUF,bal.chrSiglaUF) collate Latin1_General_CI_AI UF,   
		isnull(pes.vchCidade,bal.vchCidade) collate Latin1_General_CI_AI Cidade,
		isnull(pa.sdtDataHoraAdquirente,ta.dtmRealizacaoAdquirente) DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(	
			(case 
				when t.sntCodigoProduto in (308,309) and pa.tnyTipoOperacao = 2 then t.numPrecoFace
				when pa.tnyTipoOperacao = 2 then pa.numValor * (-1)
				when pa.tnyTipoOperacao = 1 then pa.numValor
				else 0
			end)
		,0) Valor,
		isnull(a2.vchDescricao,a1.vchDescricao) Adquirente,
		isnull(isnull(pa.vchNSUTerminal,ta.vchNSUTerminal),'') collate Latin1_General_CI_AI NSU,
		isnull(isnull(pa.vchAuthorizationCode,ta.vchAuthorizationCode),'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,ta.vchTransacaoAdquirente),pa.vchPaymentCode) collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentID,ta.vchPaymentId) collate Latin1_General_CI_AI PaymentID,
		isnull(isnull(pa.vchBandeira,mp.vchBandeiraCartao),'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(isnull(pa.vchUltimosDigitos,mp.vchUltimosDigitosCartao),'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		t.ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		t.dtmReferencia

from	PagamentoAdquirente pa (nolock)
		join cte_Transacao t (nolock) 
			on pa.intCodigoControle = t.intCodigoControle 
			and pa.vchSerialTerminal collate Latin1_General_CI_AI = t.vchSerialTerminal collate Latin1_General_CI_AI
			and pa.intCodigoCliente = t.intCodigoCliente
		join PontoVenda p (nolock)          
			 on t.sntCodigoEmpresa = p.sntCodigoEmpresa        
			 and t.intCodigoCliente = p.intCodigoCliente            
			 and t.vchCodigoPonto = p.vchCodigoPonto    
		join Cliente c (nolock)
			on t.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and t.intCodigoCliente = c.intCodigoCliente 
		join TransacaoAplicativo ta (nolock)
			on t.Transacao_Id = ta.Transacao_ID
		left join Adquirente a1 (nolock)
			on ta.intAdquirente = a1.intAdquirente
		left Join FormaPagamento fp (nolock)        
			on pa.tnyFormaPagamento = fp.tnyFormaPagamento
		left join Adquirente a2 (nolock)
			on pa.intAdquirente = a2.intAdquirente
		left join Pessoa pes (nolock)        
			on t.Pessoa_ID = pes.Pessoa_ID        
		left join Baladeiro bal (nolock)        
			on pes.vchDocumento = bal.vchDocumento        
		left join StatusTransacao stt (nolock)        
			on t.tnyStatus = stt.tnyStatus
		left join TipoPontoVenda tpv
			on t.tnyTipoAtivacaoCartao = tpv.tnyTipoPontoVenda
		left join MetodoPagamentoBaladeiro mp (nolock)
			on ta.MetodoPagamento_ID = mp.MetodoPagamento_ID
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente

where	t.tnyFormaPagamento = 33 -- MULTIPLOS PAGAMENTOS
	and pa.tnyStatus = 2
	and pa.tnyTipoOperacao in (1,2)

union all

-- 6- PAGAMENTOS POS-PAGO
select	pc.PagamentoConta_ID Codigo,
		'POS-PAGO' collate Latin1_General_CI_AI Tipo,
		pc.dtmPagamento DataHora, 
		pc.dtmRegistro DataHoraCadastro, 
		'Pagamento de Conta Pós-Pago' collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		cl.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		(p.vchCodigoPonto collate Latin1_General_CI_AI) CodigoPonto, 
		p.vchNomePonto collate Latin1_General_CI_AI,
		'Operacional' collate Latin1_General_CI_AI TipoPontoVenda,
		pc.vchLoginOperador collate Latin1_General_CI_AI,   
		(pc.vchSerialTerminal collate Latin1_General_CI_AI) Terminal, 
		isnull(pa.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,
		isnull(pa.vchNumeroFisicoAPOS,'') collate Latin1_General_CI_AI TerminalFisico,    
		c.vchNumeroChip collate Latin1_General_CI_AI Cartao,
		'Efetivada' collate Latin1_General_CI_AI Situacao,
		isnull(c.vchDocumento,'') collate Latin1_General_CI_AI Documento,
		'' collate Latin1_General_CI_AI Nome,
		(null) Nascimento,
		'' collate Latin1_General_CI_AI Email,
		'' collate Latin1_General_CI_AI Telefone,  
	    '' collate Latin1_General_CI_AI UF,  
	    '' collate Latin1_General_CI_AI Cidade, 
		pa.sdtDataHoraAdquirente DataHoraAdquirente,
		fp.vchDescricao collate Latin1_General_CI_AI FormaPagamento,
		isnull(	
			(case 
				when pa.tnyTipoOperacao = 2 then pc.numValor * (-1)
				when pa.tnyTipoOperacao = 1 then pc.numValor
				else 0
			end)
		,0) Valor,
		isnull(a.vchDescricao,'') Adquirente,
		isnull(pa.vchNSUTerminal,'') collate Latin1_General_CI_AI NSU,
		isnull(pa.vchAuthorizationCode,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,pa.vchPaymentCode),'') collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentID,'') collate Latin1_General_CI_AI PaymentID,
		isnull(pa.vchBandeira,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(pa.vchUltimosDigitos,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI OperacaoSitef,  
		'' collate Latin1_General_CI_AI Observacao,
		(select top 1 cd.ClienteData_ID from ClienteData cd (nolock) where cd.intCodigoCliente = cl.intCodigoCliente and pc.dtmPagamento >= cd.dtmInicio and pc.dtmPagamento <= cd.dtmFim ) ClienteData_ID,
		null vchCNPJAdquirenteEC,
		null vchCodigoAtivacaoECPagSeguro,
		'Não Informado' AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		(case
			when extract(hour from pc.dtmPagamento) < 8 then pc.dtmPagamento - interval '1 days'
			else pc.dtmPagamento
		end)::date as dtmReferencia

from	PagamentoConta pc (nolock) join Conta c (nolock)
			on pc.Conta_ID = c.Conta_ID
		join cte_Cliente cl (nolock)
			on c.sntCodigoEmpresa = cl.sntCodigoEmpresa
			and c.intCodigoCliente = cl.intCodigoCliente
		join OperadorCliente oc (nolock)
			on c.intCodigoCliente = oc.intCodigoCliente
			and pc.vchLoginOperador collate Latin1_General_CI_AI = oc.vchLoginOperador collate Latin1_General_CI_AI
		join PontoVenda p (nolock)
			on oc.intCodigoCliente = p.intCodigoCliente
			and oc.vchCodigoPonto collate Latin1_General_CI_AI = p.vchCodigoPonto collate Latin1_General_CI_AI
		join FormaPagamento fp (nolock)
			on pc.tnyFormaPagamento = fp.tnyFormaPagamento
		join PagamentoAdquirente pa (nolock)
			on pc.PagamentoAdquirente_ID = pa.PagamentoAdquirente_ID
		left join Adquirente a (nolock)
			on pa.intAdquirente = a.intAdquirente
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente

where	pa.tnyStatus = 2
	and pa.tnyTipoOperacao in (1,2)
	{% if is_incremental %}
	and pc.dtmPagamento >= @dtmInicio
	and pc.dtmPagamento <= @dtmFim 
	{% endif %}

union all

-- 7- TRANSACOES SITEF AVULSAS DA TABELA TRANSACAOSITEF
select	ts.TransacaoSitef_ID Codigo,
		'SITEF AVULSA' collate Latin1_General_CI_AI Tipo,
		ts.sdtDataHora DataHora, 
		null DataHoraCadastro, 
		isnull(tos.vchDescricao,'') collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		'' collate Latin1_General_CI_AI CodigoPonto,
		'' collate Latin1_General_CI_AI NomePonto, 
		'' collate Latin1_General_CI_AI TipoPonto,
		ts.vchloginoperador collate Latin1_General_CI_AI Operador,    
		(ts.vchserialterminal collate Latin1_General_CI_AI) Terminal,
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,   
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		'' collate Latin1_General_CI_AI Cartao,
		'Efetivada' collate Latin1_General_CI_AI Situacao,
		'' collate Latin1_General_CI_AI Documento,
		'' collate Latin1_General_CI_AI Nome, 
		null Nascimento,   
		'' collate Latin1_General_CI_AI Email, 
		'' collate Latin1_General_CI_AI Telefone, 
		'' collate Latin1_General_CI_AI UF,   
		'' collate Latin1_General_CI_AI Cidade,
		( case 
			when ts.vchDataHoraAdquirencia is not null and isdate(ts.vchDataHoraAdquirencia) = 1 then convert(smalldatetime,ts.vchDataHoraAdquirencia)
			else null
		end ) DataHoraAdquirente,
		isnull(gm.vchDescricao,'') collate Latin1_General_CI_AI FormaPagamento,
		( case 
			when ts.tnyTipoOperacaoSitef = 4 then ts.numValorTransacao * (-1)
			else ts.numValorTransacao 
		end ) Valor,   
		isnull(a.vchDescricao,'') Adquirente,
		isnull(ts.vchNSUSitef, '') collate Latin1_General_CI_AI NSU,
		isnull(ts.vchCodigoAutorizacao,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		'' collate Latin1_General_CI_AI TransacaoAdquirente,  
		'' collate Latin1_General_CI_AI PaymentID,
		isnull(ts.vchBandeiraCartao,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(ts.vchUltimosDigitosCartao,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		isnull(gm.vchDescricao, '') TipoOperacaoSitef,
		'' collate Latin1_General_CI_AI Observacao,
		(select top 1 cd.ClienteData_ID from ClienteData cd (nolock) where cd.intCodigoCliente = ts.intCodigoCliente and ts.sdtDataHora >= cd.dtmInicio and ts.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
		null vchCNPJAdquirenteEC,
		null vchCodigoAtivacaoECPagSeguro,
		'Não Informado' AdquirenteZigNet,
		ts.TransacaoSitef_ID ID,
		'TS' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		'' ModalidadePagamento,
		1 QtdParcelas,
		null ValorBonus,
		ts.dtmReferencia

from	(	select distinct ts.intCodigoCliente, vchLoginOperador, vchSerialTerminal, intCodigoControle, tnyTipoOperacaoSitef, numValorTransacao, 
					sdtData, sdtDataHora, vchGrupoModalidadeSitef, vchSubgrupoModalidadeSitef, vchNsuSitef, vchNsuHostAutorizador, vchDataHoraAdquirencia,     
					vchCodigoAutorizacao, Sitef_ID, intAdquirente, vchBandeiraCartao, vchTipoCartaoAdquirente, vchNumeroSerialAPOS, vchNumeroLogicoAPOS,
					sntCodigoEmpresa, TransacaoSitef_ID, vchUltimosDigitosCartao,
					(case 
						when extract(hour from ts.sdtDataHora) < 8 then ts.sdtDataHora - interval '1 days'
						else ts.sdtDataHora
					end)::date as dtmReferencia
				from TransacaoSitef ts (nolock)
				join cte_Cliente c (nolock)
						on ts.intCodigoCliente = c.intCodigoCliente
				where 1=1
					{% if is_incremental %}
					and ts.sdtDataHora >= @dtmInicio        
					and ts.sdtDataHora <= @dtmFim
					{% endif %}
			) ts 
		join Cliente c (nolock)
			on ts.sntCodigoEmpresa = c.sntCodigoEmpresa        
			 and ts.intCodigoCliente = c.intCodigoCliente 
		left join Adquirente a (nolock)
			on ts.intAdquirente = a.intAdquirente
		join TerminalPos tpos (nolock)  
			on ts.vchSerialTerminal collate Latin1_General_CI_AI = tpos.vchSerialTerminal collate Latin1_General_CI_AI	    
		left join tipooperacaositef tos (nolock)        
			on ts.tnytipooperacaositef = tos.tnytipooperacaositef        
		left join grupomodalidadesitef gm (nolock)        
			on ts.vchgrupomodalidadesitef = gm.vchgrupomodalidadesitef        
			and ts.intAdquirente = gm.intAdquirente
		
where	not exists ( select 1 from cte_Transacao t where t.vchSerialTerminal collate Latin1_General_CI_AI = ts.vchserialterminal collate Latin1_General_CI_AI and t.intCodigoControle = ts.intCodigoControle )

union all

-- 8- TRANSACOES SITEF AVULSAS DA TABELA PAGAMENTOADQUIRENTE
select	pa.PagamentoAdquirente_ID Codigo,
		'SITEF AVULSA' collate Latin1_General_CI_AI Tipo,
		pa.sdtDataHora DataHora, 
		null DataHoraCadastro, 
		isnull(t.vchDescricao,'') collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		'' collate Latin1_General_CI_AI CodigoPonto,
		'' collate Latin1_General_CI_AI NomePonto, 
		'' collate Latin1_General_CI_AI TipoPonto,
		'' collate Latin1_General_CI_AI Operador,    
		(pa.vchserialterminal collate Latin1_General_CI_AI) Terminal,
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,   
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		'' collate Latin1_General_CI_AI Cartao,
		'Efetivada' collate Latin1_General_CI_AI Situacao,
		'' collate Latin1_General_CI_AI Documento,
		'' collate Latin1_General_CI_AI Nome, 
		null Nascimento,   
		'' collate Latin1_General_CI_AI Email, 
		'' collate Latin1_General_CI_AI Telefone, 
		'' collate Latin1_General_CI_AI UF,   
		'' collate Latin1_General_CI_AI Cidade,
		pa.sdtDataHoraAdquirente DataHoraAdquirente,
		isnull(fp.vchDescricao,'') collate Latin1_General_CI_AI FormaPagamento,
		( case 
			when pa.tnyTipoOperacao in (2,4) then pa.numValor * (-1)
			else pa.numValor
		end ) Valor,
		isnull(a.vchDescricao,'') Adquirente,
		isnull(pa.vchNSUTerminal, '') collate Latin1_General_CI_AI NSU,
		isnull(pa.vchAuthorizationCode,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,pa.vchPaymentCode),'') collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentId,'') collate Latin1_General_CI_AI PaymentID,
		isnull(pa.vchBandeira,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(pa.vchUltimosDigitos,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI TipoOperacaoSitef,
		'' collate Latin1_General_CI_AI Observacao,
		(select top 1 cd.ClienteData_ID from ClienteData cd (nolock) where cd.intCodigoCliente = pa.intCodigoCliente and pa.sdtDataHora >= cd.dtmInicio and pa.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(
			(case
				when 
					-- estornos avulsos realizados a partir de 06/06/2002 08:00
					pa.tnyTipoOperacao = 4 and pa.sdtDataHora >= '2022-06-06 08:00:00' 
				then
					-- retorna 1 se o registro em pagamento adquirente pai desse estorno
					-- não possui uma transação vinculada, por ex, uma situação em que
					-- a compra foi registrada no adquirente, mas o registro não foi salvo
					-- na tabela transação
					isnull((select	0
					from	PagamentoAdquirente pai (nolock)
					where	pai.PagamentoAdquirente_ID = pa.PagamentoAdquirente_ID_Pai
						and not exists (
								select	1
								from	Transacao t (nolock)
								where	t.intCodigoCliente = pa.intCodigoCliente
									and t.intCodigoControle = pa.intCodigoControle
									and t.vchSerialTerminal collate Latin1_General_CI_AI = pa.vchSerialTerminal collate Latin1_General_CI_AI
							)),0)
				else 1
			end)
		) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		(case
			when extract(hour from pa.sdtDataHora) < 8 then pa.sdtDataHora - interval '1 days'
			else pa.sdtDataHora
		end)::date as dtmReferencia

from	PagamentoAdquirente pa (nolock) join cte_Cliente c (nolock)
			on pa.intCodigoCliente = c.intCodigoCliente 
		left join Adquirente a (nolock)
			on pa.intAdquirente = a.intAdquirente
		left join TerminalPos tpos (nolock)  
			on pa.vchSerialTerminal collate Latin1_General_CI_AI = tpos.vchSerialTerminal collate Latin1_General_CI_AI
		left join TipoOperacaoPagamentoAdquirente t (nolock)
			on t.tnyTipoOperacao = pa.tnyTipoOperacao
		left join FormaPagamento fp (nolock)
			on fp.tnyFormaPagamento = pa.tnyFormaPagamento
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente
		
where	pa.tnyStatus = 2
	{% if is_incremental %}
	and pa.sdtDataHora >= @dtmInicio  
	and pa.sdtDataHora <= @dtmFim
	{% endif %}
	and pa.tnyTipoOperacao in (3,4)

union all

-- 9- OPERACOES NO SITE DE PREACARGA
select	mbe.Movimento_ID Codigo,
		'SITE PRECARGA' collate Latin1_General_CI_AI Tipo,
		mbe.sdtDataHora DataHora, 
		null DataHoraCadastro, 
		(case 
			when mbe.chrTipoMovimento = 'C' then 'CREDITO'
			when mbe.chrTipoMovimento = 'D' THEN 'DEBITO'
			else ''
		end) collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		'' collate Latin1_General_CI_AI CodigoPonto,
		'' collate Latin1_General_CI_AI NomePonto, 
		'' collate Latin1_General_CI_AI TipoPonto,
		'' collate Latin1_General_CI_AI Operador,    
		'' collate Latin1_General_CI_AI Terminal,
		'' collate Latin1_General_CI_AI TerminalLogico,   
		'' collate Latin1_General_CI_AI TerminalFisico,   
		'' collate Latin1_General_CI_AI Cartao,
		st.vchDescricao collate Latin1_General_CI_AI Situacao,
		isnull(b.vchDocumento,'') collate Latin1_General_CI_AI Documento,
		(isnull(b.vchNome,'') + ' ' + isnull(b.vchSobrenome,'')) collate Latin1_General_CI_AI Nome, 
		b.sdtNascimento Nascimento,   
		isnull(b.vchEmail,'') collate Latin1_General_CI_AI Email, 
		isnull(b.vchTelefone,'') collate Latin1_General_CI_AI Telefone, 
		isnull(b.chrSiglaUF,'') collate Latin1_General_CI_AI UF,   
		isnull(b.vchCidade,'') collate Latin1_General_CI_AI Cidade,
		pa.sdtDataHoraAdquirente DataHoraAdquirente,
		isnull(fp.vchDescricao,'') collate Latin1_General_CI_AI FormaPagamento,
		( case 
			when mbe.chrTipoMovimento = 'D' then mbe.numValor * (-1)
			else mbe.numValor
		end ) Valor,
		isnull(a.vchDescricao,'') Adquirente,
		isnull(isnull(pa.vchNSUTerminal,mbe.vchNSUTerminal),'') collate Latin1_General_CI_AI NSU,
		isnull(isnull(pa.vchAuthorizationCode,mbe.vchAuthorizationCode),'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(isnull(pa.vchAcquirerTransactionId,pa.vchPaymentCode),mbe.vchTransacaoAdquirente),'') collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(isnull(pa.vchPaymentId,mbe.vchPaymentId),'') collate Latin1_General_CI_AI PaymentID,
		isnull(isnull(isnull(mpac.vchBandeiraCartao,mpb.vchBandeiraCartao),pa.vchBandeira),'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(isnull(pa.vchUltimosDigitos,mpb.vchUltimosDigitosCartao),'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI TipoOperacaoSitef,
		'' collate Latin1_General_CI_AI Observacao,
		(select top 1 cd.ClienteData_ID from ClienteData cd (nolock) where cd.intCodigoCliente = mbe.intCodigoCliente and mbe.sdtDataHora >= cd.dtmInicio and mbe.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		mbe.numValorBonus ValorBonus,
		(case
			when extract(hour from mbe.sdtDataHora) < 8 then mbe.sdtDataHora - interval '1 days'
			else mbe.sdtDataHora
		end)::date as dtmReferencia
		

from	MovimentoBaladeiroEvento mbe (nolock) left join PagamentoAdquirente pa (nolock) 
			on mbe.PagamentoAdquirente_ID = pa.PagamentoAdquirente_ID
			and pa.tnyStatus = 2
			and pa.tnyTipoOperacao in (1,2)
		left join MetodoPagamentoAdquirenteCredenciais mpac (nolock)
			on pa.MetodoPagamentoAdquirenteCredenciais_ID = mpac.MetodoPagamentoAdquirenteCredenciais_ID
		join cte_Cliente c (nolock)
			on pa.intCodigoCliente = c.intCodigoCliente 
		left join Adquirente a (nolock)
			on pa.intAdquirente = a.intAdquirente
		left join TipoOperacaoPagamentoAdquirente t (nolock)
			on t.tnyTipoOperacao = pa.tnyTipoOperacao
		left join FormaPagamento fp (nolock)
			on fp.tnyFormaPagamento = pa.tnyFormaPagamento
		join Baladeiro b (nolock)
			on b.Baladeiro_ID = mbe.Baladeiro_ID
		left join MetodoPagamentoBaladeiro mpb (nolock)
			on mpb.MetodoPagamento_ID = mbe.MetodoPagamento_ID
		join StatusTransacao st (nolock)
			on st.tnyStatus = mbe.tnyStatus
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente
		
where	mbe.tnyStatus in (2,8,14)
	{% if is_incremental %}
	and mbe.sdtDataHora >= @dtmInicio  
	and mbe.sdtDataHora <= @dtmFim
	{% endif %}
	and mbe.bitEstornoValorVencimento = 0

union all

-- 10- OPERAÇÕES EM PAGAMENTO ADQUIRENTE SEM CORRESPONDENCIA NAS OUTRAS TABELAS.
select	pa.PagamentoAdquirente_ID Codigo,
		'OPERAÇOES NÃO CONCLUÍDAS NO SISTEMA' collate Latin1_General_CI_AI Tipo,
		pa.sdtDataHora DataHora, 
		null DataHoraCadastro, 
		isnull(t.vchDescricao,'') collate Latin1_General_CI_AI Operacao,
		c.intCodigoCliente CodigoEvento,
		c.vchNomeFantasia collate Latin1_General_CI_AI Evento,
		'' collate Latin1_General_CI_AI CodigoPonto,
		'' collate Latin1_General_CI_AI NomePonto, 
		'' collate Latin1_General_CI_AI TipoPonto,
		'' collate Latin1_General_CI_AI Operador,    
		(pa.vchserialterminal collate Latin1_General_CI_AI) Terminal,
		isnull(tpos.vchNumeroLogicoAPOS,'') collate Latin1_General_CI_AI TerminalLogico,   
		isnull(tpos.vchNumeroSerialAPOS,'') collate Latin1_General_CI_AI TerminalFisico,   
		'' collate Latin1_General_CI_AI Cartao,
		'Efetivada' collate Latin1_General_CI_AI Situacao,
		'' collate Latin1_General_CI_AI Documento,
		'' collate Latin1_General_CI_AI Nome, 
		null Nascimento,   
		'' collate Latin1_General_CI_AI Email, 
		'' collate Latin1_General_CI_AI Telefone, 
		'' collate Latin1_General_CI_AI UF,   
		'' collate Latin1_General_CI_AI Cidade,
		pa.sdtDataHoraAdquirente DataHoraAdquirente,
		isnull(fp.vchDescricao,'') collate Latin1_General_CI_AI FormaPagamento,
		( case 
			when pa.tnyTipoOperacao in (2,4) then pa.numValor * (-1)
			else pa.numValor
		end ) Valor,
		isnull(a.vchDescricao,'') Adquirente,
		isnull(pa.vchNSUTerminal, '') collate Latin1_General_CI_AI NSU,
		isnull(pa.vchAuthorizationCode,'') collate Latin1_General_CI_AI CodigoAutorizacao,
		isnull(isnull(pa.vchAcquirerTransactionId,pa.vchPaymentCode),'') collate Latin1_General_CI_AI TransacaoAdquirente,  
		isnull(pa.vchPaymentId,'') collate Latin1_General_CI_AI PaymentID,
		isnull(pa.vchBandeira,'') collate Latin1_General_CI_AI BandeiraCartao,
		isnull(pa.vchUltimosDigitos,'') collate Latin1_General_CI_AI UltimosDigitosCartao,
		'' collate Latin1_General_CI_AI TipoOperacaoSitef,
		'' collate Latin1_General_CI_AI Observacao,
		(select top 1 cd.ClienteData_ID from ClienteData cd (nolock) where cd.intCodigoCliente = pa.intCodigoCliente and pa.sdtDataHora >= cd.dtmInicio and pa.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
		pa.vchCNPJAdquirenteEC,
		pa.vchCodigoAtivacaoECPagSeguro,
		(case 
			when pa.vchCNPJAdquirenteEC is null or c.vchCNPJAdquirenteEC is null then 'Não Informado'
			when pa.vchCNPJAdquirenteEC is not null and c.vchCNPJAdquirenteEC is not null and rtrim(ltrim(pa.vchCNPJAdquirenteEC)) = rtrim(ltrim(c.vchCNPJAdquirenteEC)) then 'Sim'
			else 'Não'
		end) AdquirenteZigNet,
		pa.PagamentoAdquirente_ID ID,
		'PA' TABELA, 
		(1) ExibeRelatorioConferenciaAdquirencia,
		mpa.vchDescricao ModalidadePagamento,
		pa.intQtdParcelas QtdParcelas,
		null ValorBonus,
		(case
			when extract(hour from pa.sdtDataHora) < 8 then pa.sdtDataHora - interval '1 days'
			else pa.sdtDataHora
		end)::date as dtmReferencia

from	PagamentoAdquirente pa (nolock) join #Cliente c (nolock)
			on pa.intCodigoCliente = c.intCodigoCliente 
		left join Adquirente a (nolock)
			on pa.intAdquirente = a.intAdquirente
		left join TerminalPos tpos (nolock)  
			on pa.vchSerialTerminal collate Latin1_General_CI_AI = tpos.vchSerialTerminal collate Latin1_General_CI_AI
		left join TipoOperacaoPagamentoAdquirente t (nolock)
			on t.tnyTipoOperacao = pa.tnyTipoOperacao
		left join FormaPagamento fp (nolock)
			on fp.tnyFormaPagamento = pa.tnyFormaPagamento
		left join ModalidadePagamentoAdquirente mpa (nolock)
			on mpa.intAdquirente = pa.intAdquirente
			and mpa.vchModalidadePagamentoAdquirente = pa.vchModalidadePagamentoAdquirente
		
where	pa.tnyStatus = 2
	{% if is_incremental %}
	and pa.sdtDataHora >= @dtmInicio  
	and pa.sdtDataHora <= @dtmFim
	{% endif %}
	and pa.tnyTipoOperacao in (1,2)
	and not exists ( select 1 from cte_Transacao t where t.intCodigoControle = pa.intCodigoControle and t.vchSerialTerminal collate Latin1_General_CI_AI = pa.vchSerialTerminal collate Latin1_General_CI_AI ) -- Transacoes feitas no terminal
	and not exists ( select 1 from Transacao t (nolock) where t.Transacao_ID = pa.Transacao_Id ) -- Transacoes feitas no NadaPay.. No caso de cancelamento, deve verificar se existe alguma venda em algum momento...
	and not exists ( select 1 from MovimentoBaladeiroEvento mbe (nolock) where mbe.PagamentoAdquirente_ID = pa.PagamentoAdquirente_ID ) -- Transacoes feitas no site de Pre-carga
	and not exists ( select 1 from PagamentoConta pc (nolock) where pc.PagamentoAdquirente_ID = pa.PagamentoAdquirente_ID ) -- Pagamentos feitos no pos-pago
