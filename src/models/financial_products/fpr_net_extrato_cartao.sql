{{
    config(
        materialized='view'
    )
}}

with cte_TMP_CLIENTES as(
    select intCodigoCliente, vchNomeGrupo
    from {{ref('rfd_net_grupoevento')}}
    where sntCodigoEmpresa = 1
        and bitEventoPrincipal = 1 
    group by 1, 2

    union all

    select intCodigoCliente, 'RIR19'
    from {{ref('rfd_net_cliente')}}
    where UPPER(vchNomeFantasia) like '%RIR19.%'  

    union all

    select intCodigoCliente, 'CARNEIRO20'
    from {{ref('rfd_net_cliente')}}
    where intCodigoCliente in (9858, 9859)  
)
, cte_TRANSACAO as (
-- Prepara uma partição da tabela de transações com os filtros informados
select	t.*, (t1.vchCodigoHello) vchCodigoHelloPai, (t2.vchCodigoHello) vchCodigoHelloFilho, tmp.vchNomeGrupo
from	{{ref('rfd_net_transacao')}} t
        left join cte_TMP_CLIENTES tmp
			on t.intCodigoCliente = tmp.intCodigoCliente
		left join {{ref('rfd_net_transacao')}} t1 
			on t1.transacao_pai_id = t.Transacao_Id
		left join {{ref('rfd_net_transacao')}} t2 
			on t2.Transacao_Id = t.transacao_pai_id
where	t.sntCodigoEmpresa = 1 	
	and t.tnyStatus = 2
)
select    
	intContadorCartao,   
	Cartao,       
	StatusCartao,
	vchDocumento,       
	Transacao_Id,   
	contador,           
	vchNomePonto, 
	(case 
		when sntCodigoOperadora = 141 and sntCodigoProduto = 304 then
			vchNomereduzido + ' para o cartão ' + CartaoDestinoTransferencia::text
		when transacao_pai_id is not null and sntCodigoOperadora = 141 and sntCodigoProduto in (300,301) then
			vchNomereduzido + ' ( Transf Credito do cartão ' + CartaoOrigemTransferencia::text + ' )'
		else vchNomereduzido 
	end) vchNomereduzido,            
	sdtDataHora,            
	(case
		when sntCodigoOperadora = 141 and sntCodigoProduto in (302,315) and tnyFormaPagamento = 5 and vchCodigoHello is not null then numPrecoFace * (-1)
		else numPrecoFace
	end) numPrecoFace,            
	vchNomereduzidoProduto,           
	intQuantidade,   
	numValorUnitario,   
	numValorTotal,   
	numValorAtivacao,         
	numValorRecarga,
	numValorBonusCartao,
	numSaldoAtual,   
	vchSerialTerminal,   
	vchFormaPagamento,   
	vchLoginOperador
from     
(
	select    
        isNull(t.intContadorCartao,0) intContadorCartao,   
        pe.chrNumeroPlastico Cartao,       
        scm.vchDescricao StatusCartao,
        isnull(pes.vchDocumento,'') vchDocumento,       
        isNull(t.Transacao_Id, 0) Transacao_Id,   
        ROW_NUMBER() over(order by pe.chrNumeroPlastico, isnull(pes.vchDocumento,''), t.Transacao_Id, t.sdtDataHora) as contador,           
        --t.vchLoginOperador,           
        isnull(pdv.vchNomePonto, 'Sistema') vchNomePonto, --CEDC: mostrar nome do ponto ao invez do operador   
        p.vchNomereduzido,            
        t.sdtDataHora,            
        t.numPrecoFace,            
        isNull(p2.vchNomereduzido,'') vchNomereduzidoProduto,           
        isNull(tp.intQuantidade,0) intQuantidade,   
        isNull(tp.numValorUnitario,0) numValorUnitario,   
        isNull(tp.numValorTotal,0) numValorTotal,   
        isnull(t.numValorAtivacao,0) numValorAtivacao,         
        isnull(t.numValorRecarga,0) numValorRecarga,  
        isnull(t.numValorBonusCartao,0) numValorBonusCartao, 
        isnull(t.numSaldoAtual,0) numSaldoAtual,   
        t.vchSerialTerminal,   
        isnull(fp.vchDescricao, '') vchFormaPagamento,   
        t.vchLoginOperador,
        t.sntCodigoOperadora,
        t.sntCodigoProduto,
        ( select pe1.chrNumeroPlastico::bigint from {{ref('rfd_net_produtoestoque')}} pe1 where pe1.vchCodigoHello = t.vchCodigoHelloPai ) CartaoDestinoTransferencia,
        t.Transacao_pai_id,
        ( select pe2.chrNumeroPlastico::bigint from {{ref('rfd_net_produtoestoque')}} pe2 where pe2.vchCodigoHello = t.vchCodigoHelloFilho) CartaoOrigemTransferencia,
        t.tnyFormaPagamento,
        t.vchCodigoHello,
        t.vchNomeGrupo
	from	cte_TRANSACAO t
            join {{ref('rfd_net_produto')}} p    
				on t.sntCodigoOperadora = p.sntCodigoOperadora           
				and t.sntCodigoProduto = p.sntCodigoProduto         
			join {{ref('rfd_net_operadora')}} o
				on p.sntCodigoOperadora = o.sntCodigoOperadora         
			join {{ref('rfd_net_produtoestoque')}} pe 
				on t.vchCodigoHello = pe.vchCodigoHello
			join {{ref('rfd_net_statuscartaomifare')}} scm 
				on pe.tnyStatus = scm.tnyStatus       
			left join {{ref('rfd_net_transacaoproduto')}} tp       
				on t.transacao_id = tp.Transacao_ID           
			left join {{ref('rfd_pessoa')}} pes    
				on t.Pessoa_ID = pes.Pessoa_ID       
			left join {{ref('rfd_net_produto')}} p2
				on tp.sntCodigoOperadora = p2.sntCodigoOperadora           
				and tp.sntCodigoProduto = p2.sntCodigoProduto         
			left join {{ref('rfd_net_operadora')}} o2 
				on p2.sntCodigoOperadora = o2.sntCodigoOperadora        
			left join {{ref('rfd_net_pontovenda')}} pdv 
				on t.sntCodigoEmpresa = pdv.sntCodigoEmpresa
				and t.intCodigoCliente = pdv.intCodigoCliente   
				and t.vchCodigoPonto = pdv.vchCodigoPonto   
			left join {{ref('rfd_net_formapagamento')}} fp 
				on t.tnyFormaPagamento = fp.tnyFormaPagamento   
) Consulta