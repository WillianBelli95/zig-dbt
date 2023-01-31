{{
    config(
        enabled=true,
        materialized="view",
        tags=["netpdv"]
    )
}}

select b.vchNome Nome,  
  isnull(bec.vchNumeroChip, '') IdVinculado,    
  mbe.dtmCadastro DataHora,     
  case    
   when mbe.chrTipoMovimento = 'C' then mbe.numValor   
   when mbe.chrTipoMovimento = 'D' then mbe.numValor * -1     
  end Valor,
  isnull(mbe.numValorBonus,0) ValorBonus,  
  case    
   WHEN mbe.chrTipoMovimento = 'C' and mbe.bitEstornoValorVencimento = 0 then 'Crédito'    
   WHEN mbe.chrTipoMovimento = 'C' and mbe.bitEstornoValorVencimento = 1 then 'Retorno de saldo não utilizado na pulseira ' + cast(cast(ISNULL(pe2.chrNumeroPlastico,'') as bigint) as varchar(100))  
   when mbe.chrTipoMovimento = 'D' and mbe.bitReembolso = 1 then 'Solicitação de reembolso'
   when mbe.chrTipoMovimento = 'D' and mbe.bitReembolso = 0 then 'Resgate'    
  end Operacao,    
  st.vchDescricao Status,    
  isnull(pe.chrNumeroPlastico, '') IDResgatado,    
  isnull(mb.vchTransacaoAdquirente,'') TransacaoPayPal,    
  b.vchDocumento Documento,    
  b.vchEmail Email,  
  case  
 when mbe.chrTipoMovimento = 'D' and mbe.bitReembolso = 0 and mbe.Transacao_ID IS not null then ( select p.vchNomePonto  
                   from {{ ref('rfd_net_transacao') }} t (nolock) join {{ ref('rfd_net_pontovenda') }} p (nolock)  
                    on t.sntCodigoEmpresa = p.sntCodigoEmpresa  
                    and t.intCodigoCliente = p.intCodigoCliente  
                    and t.vchCodigoPonto = p.vchCodigoPonto  
                   where t.Transacao_Id = mbe.Transacao_ID  
                    )  
 else ''  
  end PontoResgate,  
  case  
 when mbe.bitCreditoAnoAnterior = 0 then 'Não'  
 else 'Sim'  
  end Remanescente,  
  case
	when mbe.chrTipoMovimento = 'D' then '' 
	else FPR.vchDescricao 
  end vchMeioDePagamente,  
  ISNULL(MPB.vchUltimosDigitosCartao,'') vchUltimosDigitosCartao,  
  ISNULL(MPB.vchBandeiraCartao, '') vchBandeiraCartao
from {{('rfd_net_movimentobaladeiroevento')}} mbe (nolock) join {{ ref('rfd_net_statustransacao')}} st    
  on mbe.tnyStatus = st.tnyStatus    
  join {{ref('rfd_net_baladeiro')}} b (nolock)    
  on mbe.Baladeiro_ID = b.Baladeiro_ID  
  join {{ref('rfd_net_formapagamentorecarga')}} FPR (nolock)  
  on mbe.tnyFormaPagamento = FPR.tnyFormaPagamento  
  left join {{ref('rfd_net_metodopagamentobaladeiro')}} MPB (nolock)  
  on mbe.MetodoPagamento_ID = MPB.MetodoPagamento_ID  
  and mbe.Baladeiro_ID = MPB.Baladeiro_ID    
  left join {{ref('rfd_net_movimentobaladeiro')}} mb (nolock)    
  on mbe.vchTransacaoAdquirente = mb.vchTransacaoAdquirente    
  left join {{ref('rfd_net_transacao')}} t (nolock)    
  on mbe.Transacao_ID = t.Transacao_Id    
  left join {{ref('rfd_net_produtoestoque')}} pe (nolock)    
  on t.vchCodigoHello = pe.vchCodigoHello    
  left join {{ref('rfd_net_baladeiroevento')}} be (nolock)    
  on mbe.Baladeiro_ID = be.Baladeiro_ID  
  and mbe.intCodigoCliente = be.intCodigoCliente  
  left join {{ref('rfd_net_baladeiroeventocartao')}} bec  
  on mbe.BaladeiroCartao_ID = bec.BaladeiroCartao_ID    
  and mbe.intCodigoCliente = be.intCodigoCliente   
  left join {{ref('rfd_net_produtoestoque')}} pe2 (nolock)    
  on mbe.vchCodigoHello = pe2.vchCodigoHello     