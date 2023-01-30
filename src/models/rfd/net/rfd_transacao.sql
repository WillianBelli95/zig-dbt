{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="transacao_id",
        tags=["netpdv"]
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by transacao_id order by dms_timestamp desc) as rnk_tmp
    from {{ref('rfd_net_transacao')}}
    where 1=1
    /*{% if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }})
    {% endif %}*/
    and dms_timestamp::datetime >= '2023-01-01'::datetime
)
select Transacao.intCodigoCliente as CodigoEvento
    , Transacao.ClienteData_ID as CodSessao
	, Transacao.Transacao_Id
	, Transacao.sdtDataHora as "data_realizacao"
	, Transacao.dtmDataHoraCadastro as "data_cadastro"
	, TipoPontoVenda.vchDescricao as "tipo_operacao"
	, Produto.vchNomeExpandido as "operacao"
	, FormaPagamento.vchDescricao as "forma_pagamento"
	, Transacao.vchSerialTerminal as "terminal"
	, coalesce(ProdutoEstoque.chrNumeroPlastico,'') as "cartao"
	, Transacao.vchLoginOperador as "operador"
	, isnull(Transacao.intNumeroMesa, -1) as "numero_mesa"
	, PontoVenda.Ponto_ID as PontoVenda_ID
	, PontoVenda.vchCodigoPonto as "id_pdv"
	, coalesce(PontoVenda.vchNomePonto, '') as "nome_ponto"
	, coalesce(ModalidadeAplicacao.vchDescricao, '') as "modalidade_ponto_de_venda"
	, coalesce(Transacao.numPrecoFace, 0) as "valor"
	, coalesce(Transacao.numValorBonus, 0) as "bonus"
	, coalesce(Transacao.numValorAtivacao, 0) as "taxa_ativacao"
	, coalesce(Transacao.numValorGorjeta, 0) as "gorjeta"
	, coalesce(Transacao.numSaldoAnterior, 0) as "saldo_anterior"
	, coalesce(Transacao.numSaldoAtual, 0) as "saldo_atual"
	, StatusTransacao.vchDescricao as "status"
	, Transacao.Pessoa_ID
    , Transacao.dms_timestamp::datetime as dms_timestamp
from cte_table as Transacao
join {{ref('rfd_net_produto')}} as Produto
	on Transacao.sntCodigoOperadora = Produto.sntCodigoOperadora
	and Transacao.sntCodigoProduto = Produto.sntCodigoProduto
join {{ref('rfd_net_formapagamento')}} as FormaPagamento
	on Transacao.tnyFormaPagamento = FormaPagamento.tnyFormaPagamento
join {{ref('rfd_net_tipopontovenda')}} as TipoPontoVenda
	on Transacao.tnyTipoAtivacaoCartao = TipoPontoVenda.tnyTipoPontoVenda
join {{ref('rfd_net_pontovenda')}} as PontoVenda
	on Transacao.intCodigoCliente = PontoVenda.intCodigoCliente
	and Transacao.vchCodigoPonto = PontoVenda.vchCodigoPonto
join {{ref('rfd_net_modalidadeaplicacao')}} as ModalidadeAplicacao
	on PontoVenda.tnyModalidade = ModalidadeAplicacao.tnyModalidade
join {{ref('rfd_net_statustransacao')}} as StatusTransacao
	on Transacao.tnyStatus = StatusTransacao.tnyStatus
left join {{ref('rfd_net_produtoestoque')}} as ProdutoEstoque
	on Transacao.vchCodigoHello = ProdutoEstoque.vchCodigoHello
where 1=1
	and Transacao.tnyStatus = 2
    and Transacao.rnk_tmp = 1
