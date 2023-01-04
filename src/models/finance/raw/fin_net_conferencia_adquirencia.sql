{{
	config(
		materialized="incremental",
        unique_key="dbt_id",
		tags=["hourly", "concil"],
        enabled=true
	)
}}

{%- set dbt_id = 'md5(id::float::int::text || tabela)' -%}

with cte_table as (
    select *
		, {{ dbt_id }} as dbt_id
        , rank() over(partition by "datareferencia" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_conferencia_adquirencia')}}
    where 1=1
		and partition_0 = '2023'
		--and partition_1 = '12'
    	/*{{ incremental_partition_where() }}*/
		and id <> 'nan'
		and id <> 'None'
)
select
	dbt_id
	, {{ normalize_null_values('id', 'int') }} as id
	, tabela
	, {{ normalize_null_values('datareferencia', 'datetime') }} as datareferencia
	, {{ normalize_null_values('codigooperacao', 'int') }} as codigooperacao
	, tipo
	, {{ normalize_null_values('datahorarealizacao', 'datetime') }} as datahorarealizacao
	, {{ normalize_null_values('datahoracadastro', 'datetime') }} as datahoracadastro
	, operacao
	, {{ normalize_null_values('codigoevento', 'int') }} as codigoevento
	, evento
	, {{ normalize_null_values('codsessao', 'int') }} as codsessao
	, codigoponto
	, nomeponto
	, tipoponto
	, operador
	, terminal
	, terminallogico
	, terminalfisico
	, cartao
	, situacao
	, documento
	, nome
	, {{ normalize_null_values('nascimento', 'date') }} as nascimento
	, email
	, telefone
	, uf
	, cidade
	, {{ normalize_null_values('datahoraadquirente', 'datetime') }} as datahoraadquirente
	, formapagamento
	, {{ normalize_null_values('valor', 'float') }} as valor
	, {{ normalize_null_values('valorbonus','float') }} as valorbonus
	, adquirente
	, nsu
	, codigoautorizacao
	, transacaoadquirente
	, paymentid
	, bandeiracartao
	, ultimosdigitoscartao
	, cnpjadquirenteec
	, codigoativacaoecpagseguro
	, adquirentezignet
	, case exiberelatorioconferenciaadquirencia when '1' then true else false end as exiberelatorioconferenciaadquirencia
	, modalidadepagamento
	, {{ normalize_null_values('qtdparcelas', 'int') }} as qtdparcelas
	, dms_timestamp
from cte_table
where rnk = 1
