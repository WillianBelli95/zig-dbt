{{
	config(
        tags=["concil"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_csv_aarin_vendas' -%}

with cte_convert as (
	select
		*
		, cast(replace(valor_retido_aarin, ',', '') as integer) as valor_retido	
		, cast(replace(valor_cobranca, ',', '') as integer) as valor_cobranca_aarin
		, row_number () over(partition by id_cobranca order by py_timestamp desc) as rnk
	from {{source(source_schema, source_table)}}
	/*where 1=1
		{{ incremental_partition_where() }}*/
)
select 
	cte_convert.tipo_codigo
	, cte_convert.id_cobranca
	, nome_pagador
	, cpf_cnpj
	, case
        when dt_criacao = '' then null
		else cast(
			split_part(split_part(dt_criacao,' ',1),'/',3) || '-' ||
			split_part(split_part(dt_criacao,' ',1),'/',2) || '-' ||
			split_part(split_part(dt_criacao,' ',1),'/',1) || ' ' ||
			split_part(split_part(dt_criacao,' ',2),'/',1)
		as timestamp)
	end as "dt_criacao"
	, case 
	    when dt_pagamento = '' then null
		else cast(
			split_part(split_part(dt_pagamento,' ',1),'/',3) || '-' ||
			split_part(split_part(dt_pagamento,' ',1),'/',2) || '-' ||
			split_part(split_part(dt_pagamento,' ',1),'/',1) || ' ' ||
			split_part(split_part(dt_pagamento,' ',2),'/',1)
		as timestamp)
	end as "dt_pagamento"
	, cte_convert.valor_cobranca_aarin/100.00 as valor_cobranca_aarin
	, id_recebimento
	, usuario_gerador
	, cast(quantidades_devolucoes as integer) as quantidades_devolucoes 
	, cte_convert.valor_retido/100.00 as valor_retido_aarin
	, file_name
	, py_timestamp
    , rnk
from cte_convert
 where 1 = 1
 and rnk = 1