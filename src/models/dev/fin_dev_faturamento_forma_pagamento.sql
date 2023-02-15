{{
	config(
        materialized='view',
        enabled=false
	)
}}

with cte_ResumoTransacao as (
-----------------------------------------------------------------------
-- Monta dataset principal
-----------------------------------------------------------------------
	select
			t.intCodigoCliente,
			t.Transacao_Id,	
			t.Transacao_pai_Id,
			t.sntCodigoOperadora,
			t.ClienteData_ID,
			t.sdtDataHora,
			t.vchCodigoHello,         
			t.tnyFormaPagamento,
			t.vchSerialTerminal,
			isnull(t.numValorAtivacao,0) numValorAtivacao,
			case  
				when mbe.Movimento_ID is not null then isnull(sum(mbe.numValor),0) - isnull(sum(mbe.numValorBonus),0)
				when p.sntCodigoOperadora = 141 and p.sntCodigoProduto in (302,310) then isNull(sum(tp.numValorTotal),0)        
				when p.sntCodigoOperadora = 141 and p.sntCodigoProduto in (303,315) then isNull(sum(tp.numValorTotal),0) * -1
				else sum((t.numprecoface - ISNULL(t.numValorBonus, 0)))          
			end numPrecoFace, 
			isnull(t.numValorRecarga,0) numValorRecarga,
			p.sntCodigoProduto,
			p.vchNomeExpandido,
			t.vchCodigoPonto,
			isnull(t.tnyTipoAtivacaoCartao, 1) tnyTipoPontoVenda,         
			t2.sntCodigoProduto sntCodigoProdutoPai,
			isnull(t2.numValorAtivacao,0) numValorAtivacaoPai,
			isnull(t2.numPrecoFace,0) numPrecoFacePai,         
			isnull(t2.numValorRecarga,0) numValorRecargaPai,
			ISNULL(t.numValorBonus,0) numValorBonus,
			t.intCodigoControle,
			(case when ta.Transacao_ID is not null then 1 else 0 end) bitNadaPay,
			isnull(isnull(isnull(a1.intAdquirente,a2.intAdquirente),a3.intAdquirente),a4.intAdquirente) intAdquirente,
			isnull(isnull(isnull(isnull(a1.vchDescricao,a2.vchDescricao),a3.vchDescricao),a4.vchDescricao),'') NomeAdquirente,
			te.vchDescricao TipoEquipamento,
			te.bitTotem Totem,
			fpr.tnyFormaPagamento TipoFormaPagamentoRecargaAntecipada,
			fpr.vchDescricao FormaPagamentoRecargaAntecipada,
			mbe.Movimento_ID,
			(case
				when extract(hour from t.sdtDataHora) < 8 then t.sdtDataHora - interval '1 days'
				else t.sdtDataHora
			end)::date as data_referencia
	from	{{ref('rfd_net_transacao')}} t
			join {{ref('rfd_net_produto')}} p            
				on t.sntCodigoOperadora = p.sntCodigoOperadora            
				and t.sntCodigoProduto = p.sntCodigoProduto            
			join {{ref('rfd_net_operadora')}} o        
				on p.sntCodigoOperadora = o.sntCodigoOperadora        
			left join {{ref('rfd_net_transacao')}} t2        
				on t.transacao_pai_id = t2.transacao_ID     
			join {{ref('rfd_net_cliente')}} c 
				on t.sntCodigoEmpresa = t.sntCodigoEmpresa
				and	t.intCodigoCliente = c.intCodigoCliente 
			left join {{ref('rfd_net_transacaoproduto')}} tp        
				on t.Transacao_Id = tp.Transacao_ID        
			left join {{ref('rfd_net_produto')}} p2    
				on tp.sntCodigoOperadora = p2.sntCodigoOperadora        
				and tp.sntCodigoProduto = p2.sntCodigoProduto        
			left join {{ref('rfd_net_operadora')}} o2    
				on p2.sntCodigoOperadora = o2.sntCodigoOperadora
			left join {{ref('rfd_net_transacaoaplicativo')}} ta
				on ta.Transacao_Id = t.Transacao_Id
			left join {{ref('rfd_net_pagamentoadquirente')}} pa
				on pa.intCodigoControle = t.intCodigoControle
				and pa.vchSerialTerminal= t.vchSerialTerminal
				and pa.intCodigoCliente = t.intCodigoCliente
				and pa.sdtDataHora = t.sdtDataHora
				and pa.tnyStatus = 2
			left join {{ref('rfd_net_adquirente')}} a1
				on a1.intAdquirente = pa.intAdquirente
			left join {{ref('rfd_net_transacaositef')}} ts
				on ts.intCodigoControle = t.intCodigoControle
				and ts.vchSerialTerminal = t.vchSerialTerminal
			left join {{ref('rfd_net_adquirente')}} a2
				on a2.intAdquirente = ts.intAdquirente
			left join {{ref('rfd_net_terminalpos')}} pos
				on pos.vchSerialTerminal = t.vchSerialTerminal
			left join {{ref('rfd_net_tipoequipamento')}} te
				on te.intTipoEquipamento = pos.intTipoEquipamento
			left join {{ref('rfd_net_movimentobaladeiroevento')}} mbe
				on mbe.Transacao_ID = t.Transacao_Id
				and mbe.chrTipoMovimento = 'C'
				and mbe.tnyStatus = 2 
				and mbe.bitCreditoAnoAnterior = 0
				and mbe.bitEstornoValorVencimento = 0
			left join {{ref('rfd_net_formapagamentorecarga')}} fpr 
				on mbe.tnyFormaPagamento = fpr.tnyFormaPagamento
			left join {{ref('rfd_net_pagamentoadquirente')}} pa2
				on pa2.PagamentoAdquirente_ID = mbe.PagamentoAdquirente_ID
			left join {{ref('rfd_net_adquirente')}} a3
				on a3.intAdquirente = pa2.intAdquirente
			left join {{ref('rfd_net_pagamentoadquirente')}} pa4
				on pa4.Transacao_Id = t.Transacao_Id
			left join {{ref('rfd_net_adquirente')}} a4
				on a4.intAdquirente = pa4.intAdquirente
	where 1=1
        and t.sntCodigoEmpresa = 1  
		and isnull(t.tnyTipoAtivacaoCartao, 1) in (1,2,3)
		/*and t.sdtDataHora >= current_date 
		and t.sdtDataHora <= @dtmFim*/
		and t.tnyStatus = 2
	group by t.intCodigoCliente, 
			t.Transacao_Id,	
			t.Transacao_pai_Id,
			t.sntCodigoOperadora,
			t.ClienteData_ID,
			t.sdtDataHora,
			t.vchCodigoHello,
			t.tnyFormaPagamento,
			t.vchSerialTerminal,
			isnull(t.numValorAtivacao,0),
			isnull(t.numValorRecarga,0),
			p.sntCodigoOperadora,
			p.sntCodigoProduto,
			p.vchNomeExpandido,
			t.vchCodigoPonto,
			isnull(t.tnyTipoAtivacaoCartao, 1),
			t2.sntCodigoProduto,
			isnull(t2.numValorAtivacao,0),
			isnull(t2.numPrecoFace,0),
			isnull(t2.numValorRecarga,0),
			ISNULL(t.numValorBonus,0),
			t.intCodigoControle,
			ta.Transacao_ID,
			a1.intAdquirente,
			a1.vchDescricao,
			a2.intAdquirente,
			a2.vchDescricao,
			te.vchDescricao,
			mbe.Movimento_ID,
			a3.intAdquirente,
			a3.vchDescricao,
			a4.intAdquirente,
			a4.vchDescricao,
			te.bitTotem,
			fpr.tnyFormaPagamento,
			fpr.vchDescricao,
			mbe.Movimento_ID,
			(case
				when extract(hour from t.sdtDataHora) < 8 then t.sdtDataHora - interval '1 days'
				else t.sdtDataHora
			end)::date
)
, cte_ResumoAmbulante as (
	select	ma.*,
			te.vchDescricao TipoEquipamento,
			te.bitTotem Totem,
			(case
				when extract(hour from ma.sdtDataHora) < 8 then ma.sdtDataHora - interval '1 days'
				else ma.sdtDataHora
			end)::date as data_referencia
	from	{{ref('rfd_net_movimentoambulante')}} ma    
			join {{ref('rfd_net_pontovenda')}} pv    
				on ma.intCodigoCliente = pv.intCodigoCliente    
				and ma.vchCodigoPonto = pv.vchCodigoPonto
			left join {{ref('rfd_net_terminalpos')}} pos
				on pos.vchSerialTerminal = ma.vchSerialTerminal
			left join {{ref('rfd_net_tipoequipamento')}} te
				on te.intTipoEquipamento = pos.intTipoEquipamento
			join {{ref('rfd_net_cliente')}} cl
				on cl.intCodigoCliente = ma.intCodigoCliente
	where 1=1
		/*and cast(ma.sdtDataHora as datetime) >= @dtmInicio      
		and cast(ma.sdtDataHora as datetime) <= @dtmFim      */
		and ma.tnyStatus = 2      
		and ma.tnyTipoMovimentoAmbulante in (1,3,4) -- Venda, Devolução e Cancelamento    
		and pv.tnyModalidade = 13 
		and cl.bitExibeFaturamentoAmbulanteRelatorios = 1
)
-----------------------------------------------------------------------
-- Consulta com o faturamento por forma de pagamento
-- Considera apenas pontos de venda operacionais
----------------------------------------------------------------------- 
, cte_FaturamentoEvento as (
	select
			c.intCodigoCliente CodEvento,
			ClienteData_ID CodSessao,
			coalesce(c.Proposta_ID,0) CodContrato,
			data_referencia DataReferencia,
			tnyFormaPagamento CodFormaPagamento,
			vchDescricao FormaPagamento, 
			NomeAdquirente Adquirente,
			SUM(isnull(Faturamento.Valor,0)) Valor,
		    upper(Origem) Origem,
			TipoEquipamento,
			ConsideraFaturamento,
			bitInconsistencia PossuiInconsistencia,
			data_referencia
	from      
	(         
	select
			vchDescricao vchDescricao,
			case       
			  when f.tnyFormaPagamento = 19 and t.tnyTipoPontoVenda = 1  
				then isnull(t.numPrecoFace,0) -- Consumação      
			  when f.tnyFormaPagamento = 10 or (f.tnyFormaPagamento <> 10 AND t.tnyTipoPontoVenda = 1)   
				then isnull(t.numPrecoFace,0) - (select isnull(SUM(mbe.numValor),0) 
														from {{ref('rfd_net_movimentobaladeiroevento')}} mbe   
														where mbe.Transacao_ID = t.Transacao_Id  
															and mbe.tnyStatus = 2   
															and mbe.chrTipoMovimento = 'C'  
															and ( mbe.bitEstornoValorVencimento = 1  
															or  
															mbe.bitCreditoAnoAnterior = 1  
															))  -- atecipada desconsiderando os créditos referentes à devolução para carteira virtual e aos créditos do ano anterior  
			 end Valor,
			( case
				when t.tnyFormaPagamento = 46 then convert(bit,0)
				else convert(bit,1) 
			end ) ConsideraFaturamento,
			t.intCodigoCliente,
			t.NomeAdquirente,
			t.tnyFormaPagamento,
			(case when t.bitNadaPay = 1 then 'NADAPAY' else (case when t.Totem = 1 then 'TOTEM' else 'TERMINAL'end) end) Origem,
			isnull(' (' + t.TipoEquipamento + ')','') TipoEquipamento,
			t.ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			t.data_referencia
	from	cte_ResumoTransacao t
			join {{ref('rfd_net_formapagamento')}} f            
				on t.tnyFormaPagamento = f.tnyFormaPagamento         
	where	t.tnyFormaPagamento not in (5, 42, 33, 10) 
		and t.tnyTipoPontoVenda in (1, 3)    
	
	union all
	
	select
			isnull(t.FormaPagamentoRecargaAntecipada,'Crédito Antecipado') vchDescricao,
			(isnull(t.numPrecoFace,0) - (select isnull(SUM(mbe.numValor),0) 
										from {{ref('rfd_net_movimentobaladeiroevento')}} mbe   
										where mbe.Transacao_ID = t.Transacao_Id  
											and mbe.tnyStatus = 2   
											and mbe.chrTipoMovimento = 'C'  
											and ( mbe.bitEstornoValorVencimento = 1  
											or  
											mbe.bitCreditoAnoAnterior = 1  
											))  -- atecipada desconsiderando os créditos referentes à devolução para carteira virtual e aos créditos do ano anterior  
			) Valor,
			( case
				when t.tnyFormaPagamento = 46 then convert(bit,0)
				else convert(bit,1) 
			end ) ConsideraFaturamento,
			t.intCodigoCliente,
			t.NomeAdquirente,
			isnull(t.TipoFormaPagamentoRecargaAntecipada,10) tnyFormaPagamento,
			'CRÉDITO ANTECIPADO' Origem,
			isnull(' (' + t.TipoEquipamento + ')','') TipoEquipamento,
			t.ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			t.data_referencia
	from	cte_ResumoTransacao t
			join {{ref('rfd_net_formapagamento')}} f            
				on t.tnyFormaPagamento = f.tnyFormaPagamento         
	where	t.tnyFormaPagamento = 10 -- Crédito Antecipado
		and t.tnyTipoPontoVenda in (1, 3)    
	     
	union all    
	     
	select	'Dinheiro - Ambulante' vchDescricao,    
			isnull((case     
				when ma.tnyTipoMovimentoAmbulante in (3,4) then (ma.numValor * -1)    
				else ma.numValor  
			end),0) Valor,
			convert(bit,1) ConsideraFaturamento,
			ma.intCodigoCliente,
			'' NomeAdquirente,
			1 tnyFormaPagamento,
			(case when ma.Totem = 1 then 'TOTEM' else 'TERMINAL'end) Origem,
			isnull(' (' + ma.TipoEquipamento + ')','') TipoEquipamento,
			(select top 1 cd.ClienteData_ID from {{ref('rfd_net_clientedata')}} cd where cd.intCodigoCliente = ma.intCodigoCliente and cast(ma.sdtDataHora as datetime) >= cd.dtmInicio and cast(ma.sdtDataHora as datetime) <= cd.dtmFim ) ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			ma.data_referencia
	from	cte_ResumoAmbulante ma     
	
	union all -- adiciona a receita financeira os pagamentos realizados de fato no ambiente pós pago, já que na primeira consulta a forma de pagamento 42 foi ignorada
	
	select
			( case 
				when f.tnyFormaPagamento = 46 then f.vchDescricao + ' *'
				else f.vchDescricao
			end ) vchDescricao, 
			isnull(sum(pc.numValor),0) Valor,
			( case 
				when f.tnyFormaPagamento = 46 then convert(bit,0)
				else convert(bit,1)
			end ) ConsideraFaturamento,
			c.intCodigoCliente,
			isnull(a.vchDescricao,'') NomeAdquirente,
			f.tnyFormaPagamento,
			'TERMINAL' Origem,
			isnull(' (' + te.vchDescricao + ')','') TipoEquipamento,
			(select top 1 cd.ClienteData_ID from {{ref('rfd_net_clientedata')}} cd where cd.intCodigoCliente = c.intCodigoCliente and pc.dtmPagamento >= cd.dtmInicio and pc.dtmPagamento <= cd.dtmFim ) ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			(case
				when extract(hour from pc.dtmPagamento) < 8 then pc.dtmPagamento - interval '1 days'
				else pc.dtmPagamento
			end)::date
	from	{{ref('rfd_net_pagamentoconta')}} pc
        join {{ref('rfd_net_conta')}} c
			on pc.Conta_ID = c.Conta_ID
		join {{ref('rfd_net_formapagamento')}} f
			on pc.tnyFormaPagamento = f.tnyFormaPagamento
		left join {{ref('rfd_net_pagamentoadquirente')}} pa
			on pa.PagamentoAdquirente_ID = pc.PagamentoAdquirente_ID
		left join {{ref('rfd_net_adquirente')}} a
			on a.intAdquirente = pa.intAdquirente
		left join {{ref('rfd_net_terminalpos')}} pos
				on pos.vchSerialTerminal = pc.vchSerialTerminal
		left join {{ref('rfd_net_tipoequipamento')}} te
			on te.intTipoEquipamento = pos.intTipoEquipamento
	where 1=1
        /*and pc.dtmPagamento >= @dtmInicio
		and pc.dtmPagamento <= @dtmFim*/
	group by
		/*f.vchDescricao, f.tnyFormaPagamento, c.intCodigoCliente, a.vchDescricao, te.vchDescricao, pc.dtmPagamento,
		(case
            when extract(hour from pc.dtmPagamento) < 8 then pc.dtmPagamento - interval '1 days'
            else pc.dtmPagamento
        end)::date*/
        1,3,4,5,6,7,8,9,10,11
	
	union all -- adiciona o valor pago em gorjeta
	
	select	'Gorjeta ' vchDescricao, 
			isnull(sum(isnull(c.numValorGorjeta,0)),0) Valor,
			convert(bit,0) ConsideraFaturamento,
			c.intCodigoCliente,
			'' NomeAdquirente,
			99 tnyFormaPagamento,
			'TERMINAL' Origem,
			'' TipoEquipamento,
			(select top 1 cd.ClienteData_ID from {{ref('rfd_net_clientedata')}} cd where cd.intCodigoCliente = c.intCodigoCliente and c.dtmAbertura >= cd.dtmInicio and c.dtmAbertura <= cd.dtmFim ) ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			(case
				when extract(hour from c.dtmAbertura) < 8 then c.dtmAbertura - interval '1 days'
				else c.dtmAbertura
			end)::date
	from	{{ref('rfd_net_conta')}} c
	/*where	c.dtmAbertura >= @dtmInicio
		and c.dtmAbertura <= @dtmFim*/
	group by
		/*c.intCodigoCliente,
		(case
				when extract(hour from c.dtmAbertura) < 8 then c.dtmAbertura - interval '1 days'
				else c.dtmAbertura
		end)::date*/
        1,3,4,5,6,7,8,9,10,11
	having sum(isnull(c.numValorGorjeta,0))  > 0
	
	union all
	
	-- desmembra multiplas formas nos pagamentos correspondentes       
	select	f.vchDescricao vchDescricao,
			isnull(tfp.numValor,0) Valor, 
			( case
				when tfp.tnyFormaPagamento in (5,46) then convert(bit,0)
				else convert(bit,1) 
			end ) ConsideraFaturamento,
			t.intCodigoCliente,
			isnull(a.vchDescricao,'') NomeAdquirente,
			tfp.tnyFormaPagamento,
			(case when t.bitNadaPay = 1 then 'NADAPAY' else (case when t.Totem = 1 then 'TOTEM' else 'TERMINAL'end) end) Origem,
			isnull(' (' + t.TipoEquipamento + ')','') TipoEquipamento,
			t.ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			t.data_referencia
	from	cte_ResumoTransacao t
			join {{ref('rfd_net_transacaoformapagamento')}} tfp
				on t.Transacao_Id = tfp.Transacao_ID
			join {{ref('rfd_net_formapagamento')}} f            
				on tfp.tnyFormaPagamento = f.tnyFormaPagamento
			left join {{ref('rfd_net_pagamentoadquirente')}} pa
				on pa.intCodigoControle = t.intCodigoControle 
				and pa.vchSerialTerminal = t.vchSerialTerminal
				and pa.tnyFormaPagamento = tfp.tnyFormaPagamento
				and pa.numValor = tfp.numValor
				and pa.sdtDataHora = tfp.dtmDataHora
				and pa.tnyStatus = 2
			left join {{ref('rfd_net_adquirente')}} a
				on a.intAdquirente = pa.intAdquirente
	where	t.tnyFormaPagamento in (33) -- Para forma de pagamento, ignora movimentações de MiFare         
		and t.tnyTipoPontoVenda in (1, 3)
	
	union all
	
	select	f.vchDescricao,      
			case       
			  when f.tnyFormaPagamento = 19 and t.tnyTipoPontoVenda = 1  
				then isnull(t.numPrecoFace,0) -- Consumação      
			  when f.tnyFormaPagamento = 10 or (f.tnyFormaPagamento <> 10 AND t.tnyTipoPontoVenda = 1)   
				then isnull(t.numPrecoFace,0) - (select isnull(SUM(mbe.numValor),0) 
														from {{ref('rfd_net_movimentobaladeiroevento')}} mbe   
														where mbe.Transacao_ID = t.Transacao_Id  
															and mbe.tnyStatus = 2   
															and mbe.chrTipoMovimento = 'C'  
															and ( mbe.bitEstornoValorVencimento = 1  
															or  
															mbe.bitCreditoAnoAnterior = 1  
															))  -- atecipada desconsiderando os créditos referentes à devolução para carteira virtual e aos créditos do ano anterior  
			 end Valor,
			convert(bit,0) ConsideraFaturamento,
			t.intCodigoCliente,
			'' NomeAdquirente,
			f.tnyFormaPagamento,
			(case when t.Totem = 1 then 'TOTEM' else 'TERMINAL'end) Origem,
			isnull(' (' + t.TipoEquipamento + ')','') TipoEquipamento,
			t.ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			t.data_referencia
	from	cte_ResumoTransacao t
            join {{ref('rfd_net_formapagamento')}} f            
				on t.tnyFormaPagamento = f.tnyFormaPagamento         
	where	t.tnyFormaPagamento = 5 -- trata os casos de compra de ficha com mifare
		and t.tnyTipoPontoVenda in (1, 3)
		and t.sntCodigoOperadora = 141
		and t.sntCodigoProduto in (302,315)
	
	union all
	
	select	fp.vchDescricao vchDescricao,
			(case 
				when pa.tnyTipoOperacao = 3 then pa.numValor
				when pa.tnyTipoOperacao = 4 then pa.numValor * (-1)
			end) numValor,
			convert(bit,0) ConsideraFaturamento,
			pa.intCodigoCliente,
			isnull(a.vchDescricao,'') NomeAdquirente,
			fp.tnyFormaPagamento,
			'OPERAÇÃO AVULSA' Origem,
			isnull(' (' + te.vchDescricao + ')','') TipoEquipamento,
			(select top 1 cd.ClienteData_ID from {{ref('rfd_net_clientedata')}} cd where cd.intCodigoCliente = pa.intCodigoCliente and pa.sdtDataHora >= cd.dtmInicio and pa.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			(case
				when extract(hour from pa.sdtDataHora) < 8 then pa.sdtDataHora - interval '1 days'
				else pa.sdtDataHora
			end)::date
	from	{{ref('rfd_net_pagamentoadquirente')}} pa
            join {{ref('rfd_net_cliente')}} c
				on pa.intCodigoCliente = c.intCodigoCliente 
			left join {{ref('rfd_net_adquirente')}} a
				on pa.intAdquirente = a.intAdquirente
			left join {{ref('rfd_net_formapagamento')}} fp
				on fp.tnyFormaPagamento = pa.tnyFormaPagamento
			left join {{ref('rfd_net_terminalpos')}} pos
				on pos.vchSerialTerminal = pa.vchSerialTerminal
			left join {{ref('rfd_net_tipoequipamento')}} te
				on te.intTipoEquipamento = pos.intTipoEquipamento
	where	pa.tnyStatus = 2
		/*and pa.sdtDataHora >= @dtmInicio  
		and pa.sdtDataHora <= @dtmFim*/
		and pa.tnyTipoOperacao in (3,4)
	
	union all -- adiciona a receita de creditos antecipados e não resgatados
	
	select f.vchDescricao vchDescricao, 
			isnull(sum(mbe.numValor),0) Valor,
			convert(bit,0) ConsideraFaturamento,
			mbe.intCodigoCliente,
			isnull(a.vchDescricao,'') NomeAdquirente,
			f.tnyFormaPagamento,
			'CRÉDITO ANTECIPADO NÃO RESGATADO' Origem,
			'' TipoEquipamento,
			(select top 1 cd.ClienteData_ID from {{ref('rfd_net_clientedata')}} cd where cd.intCodigoCliente = mbe.intCodigoCliente and mbe.sdtDataHora >= cd.dtmInicio and mbe.sdtDataHora <= cd.dtmFim ) ClienteData_ID,
			convert(bit,0) bitInconsistencia,
			(case
				when extract(hour from mbe.sdtDataHora) < 8 then mbe.sdtDataHora - interval '1 days'
				else mbe.sdtDataHora
			end)::date
	from	{{ref('rfd_net_movimentobaladeiroevento')}} mbe
		join {{ref('rfd_net_formapagamentorecarga')}} f
			on mbe.tnyFormaPagamento = f.tnyFormaPagamento
		join {{ref('rfd_net_pagamentoadquirente')}} pa
			on pa.PagamentoAdquirente_ID = mbe.PagamentoAdquirente_ID
		left join {{ref('rfd_net_adquirente')}} a
			on a.intAdquirente = pa.intAdquirente
	where	1=1
        /*and mbe.sdtDataHora >= @dtmInicio
		and mbe.sdtDataHora <= @dtmFim*/
		and mbe.tnyStatus = 2
		and mbe.chrTipoMovimento = 'C'
		and mbe.bitCreditoAnoAnterior = 0
		and mbe.bitEstornoValorVencimento = 0
		and mbe.Transacao_ID is null
	group by
        /*f.vchDescricao, f.tnyFormaPagamento, mbe.intCodigoCliente, a.vchDescricao,
		(case
			when extract(hour from mbe.sdtDataHora) < 8 then mbe.sdtDataHora - 'interval 1 days'
			else mbe.sdtDataHora
		end)::date*/
        1,3,4,5,6,7,8,9,10,11
	
	union all -- adiciona a receita em créditos antecipados resgatados, mas que não há consistência entre a soma dos registros correspondentes na tabela MovimentoBaladeiroEvento
	
	select	'Crédito Antecipado' vchDescricao,
			(ValorTransacao - ValorMBE) Valor,
			convert(bit,1) ConsideraFaturamento,
			InconsistenciaTransacaoMBE.intCodigoCliente,
			'' NomeAdquirente,
			10 tnyFormaPagamento,
			'CRÉDITO ANTECIPADO' Origem,
			isnull(' (' + te.vchDescricao + ')','') TipoEquipamento,
			InconsistenciaTransacaoMBE.ClienteData_ID,
			convert(bit,1) bitInconsistencia,
			data_referencia
	from
	(
		select	t.intCodigoCliente,
				t.ClienteData_ID,
				t.Transacao_ID,
				t.vchSerialTerminal,
				(isnull(t.numprecoface,0) - isnull(t.numValorBonus,0)) ValorTransacao,
				(isnull(sum(mbe.numValor),0) - isnull(sum(mbe.numValorBonus),0)) ValorMBE,
				(case
					when extract(hour from t.sdtDataHora) < 8 then t.sdtDataHora - interval '1 days'
					else t.sdtDataHora
				end)::date as data_referencia
		from	{{ref('rfd_net_transacao')}} t
                join {{ref('rfd_net_movimentobaladeiroevento')}} mbe
					on	mbe.Transacao_ID = t.Transacao_Id
					and mbe.chrTipoMovimento = 'C'
					and mbe.tnyStatus = 2 
					and mbe.bitCreditoAnoAnterior = 0
					and mbe.bitEstornoValorVencimento = 0
		where	t.tnyStatus = 2	
			/*and t.sdtDataHora >= @dtmInicio
			and t.sdtDataHora <= @dtmFim*/
			and t.tnyFormaPagamento = 10 -- Crédito Antecipado
			and t.tnyTipoAtivacaoCartao in (1,3)  
		group by
			/*t.intCodigoCliente, t.ClienteData_ID, t.Transacao_ID, t.vchSerialTerminal, isnull(t.numprecoface,0), isnull(t.numValorBonus,0),
			(case
				when extract(hour from t.sdtDataHora) < 8 then t.sdtDataHora - interval '1 days'
				else t.sdtDataHora
			end)::date*/
            1,2,3,4,5,7
		having (isnull(t.numprecoface,0) - isnull(t.numValorBonus,0)) <> (isnull(sum(mbe.numValor),0) - isnull(sum(mbe.numValorBonus),0))
	) InconsistenciaTransacaoMBE
	left join {{ref('rfd_net_terminalpos')}} tp
		on InconsistenciaTransacaoMBE.vchSerialTerminal = tp.vchSerialTerminal
	left join {{ref('rfd_net_tipoequipamento')}} te
		on te.intTipoEquipamento = tp.intTipoEquipamento

) Faturamento
join {{ref('rfd_net_cliente')}} c
		on Faturamento.intCodigoCliente = c.intCodigoCliente
group by
	c.vchNomeFantasia, Faturamento.vchDescricao, c.intCodigoCliente, c.Proposta_ID, NomeAdquirente, tnyFormaPagamento, Origem, TipoEquipamento, ClienteData_ID, ConsideraFaturamento, bitInconsistencia, data_referencia
)
-----------------------------------------------------------------------
select	*
from	cte_FaturamentoEvento
where	Valor is not null 
	and Valor <> 0
