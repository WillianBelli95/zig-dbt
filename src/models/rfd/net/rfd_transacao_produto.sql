{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key=["Transacao_ID", "id_produto", "codigoevento", "codsessao"],
        tags=["netpdv", "hourly"]
	)
}}

with cte_table as (
    select
        Transacao_ID,
        intCodigoCliente as CodigoEvento,
        ClienteData_ID as CodSessao,
        dms_timestamp::datetime as dms_timestamp
    from {{ ref('rfd_net_transacao') }}
    where 1=1
        and partition_0 = '2023'
        and partition_1 = '02'
    {% if is_incremental() %}
        and dms_timestamp::datetime >= (select max(dms_timestamp) from {{ this }})
    {% endif %}
)
select
    cte_table.CodigoEvento,
    cte_table.CodSessao,
    cte_table.Transacao_ID,
	right('0000000000' || rfd_net_transacaoproduto.sntCodigoProduto::text, 10) || right('0000000000' || rfd_net_transacaoproduto.sntCodigoOperadora::text,10) as "ID_Produto",
	isnull(rfd_net_categoriaproduto.vchDescricao, 'Sem Info') as "Categoria_Produto",
	rfd_net_produto.vchNomereduzido "Produto",
	rfd_net_transacaoproduto.intQuantidade as "Qtd",
	rfd_net_transacaoproduto.numValorUnitario as "Valor_Unitario",
	rfd_net_transacaoproduto.numValorTotal "Valor_Total",
    cte_table.dms_timestamp
from
    cte_table
join
    {{ ref('rfd_net_transacaoproduto') }}
on
    cte_table.Transacao_ID = rfd_net_transacaoproduto.Transacao_ID
join
    {{ ref('rfd_net_produto') }}
on
    rfd_net_transacaoproduto.sntCodigoProduto = rfd_net_produto.sntCodigoProduto 
	and rfd_net_transacaoproduto.sntCodigoOperadora = rfd_net_produto.sntCodigoOperadora
left join
    {{ ref('rfd_net_categoriaproduto') }}
on
    rfd_net_produto.intCategoriaProduto = rfd_net_categoriaproduto.intCodigoCategoria
