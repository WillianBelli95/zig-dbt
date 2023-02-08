{{
    config(        
        materialized="incremental",
        tags=['concil'],
        unique_key = 'id'
    )
}}


{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_arn_extrato' -%} 



with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}

    where 1=1
    /*{{ incremental_partition_where() }}*/
    {% if is_incremental() %}
        and partition_0::int = date_part('year', current_date)
        and partition_1::int = date_part('month', current_date)
        and partition_2::int = date_part('day', current_date)
        and py_timestamp >= (select max(py_timestamp) from {{ this }})
    {% endif %}
)

select 
        id,
        {{normalize_null_values('data', 'datetime')}} - interval '3 hours' as "data",
        natureza,
        {{normalize_null_values('valor', 'float')}} / 100.00 as valor,
        tipo,
        cobrancaid,
        nullif(json_extract_path_text(origem, 'nome', true), '') as origem_nome,
		nullif(json_extract_path_text(origem, 'conta', 'numeroConta', true), '') as origem_numero_conta,
		nullif(json_extract_path_text(origem, 'conta', 'banco', true), '') as origem_numero_banco,
		nullif(json_extract_path_text(origem, 'conta', 'agencia', true), '') as origem_numero_agencia,
		nullif(json_extract_path_text(origem, 'cpf', true), '') as origem_cpf,
		nullif(json_extract_path_text(origem, 'cnpj', true), '') as origem_cnpj,		
		nullif(json_extract_path_text(destino, 'nome', true), '') as destino_nome,
		nullif(json_extract_path_text(destino, 'conta', 'numeroConta', true), '') as destino_numero_conta,
		nullif(json_extract_path_text(destino, 'conta', 'banco', true), '') as destino_numero_banco,
		nullif(json_extract_path_text(destino, 'conta', 'agencia', true), '') as destino_numero_agencia,
		nullif(json_extract_path_text(destino, 'cpf', true), '') as destino_cpf,
		nullif(json_extract_path_text(destino, 'cnpj', true), '') as destino_cnpj,
        statusoperacao,
        --report_pagina,
        report_account,
        py_timestamp
from cte_table
where rnk = 1

