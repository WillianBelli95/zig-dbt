{{
    config(
        tags=['concil']
    )
}}


{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_arn_pix' -%}

with cte_table as (
    select *
        , row_number() over(partition by e2eid order by py_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
)
select 
        nullif(json_extract_path_text(pagador, 'nome', true), '') as nome_pagador, 
        Coalesce(
            nullif(json_extract_path_text(pagador, 'cpf', true), '') , 
            nullif(json_extract_path_text(pagador, 'cnpj', true), '') 
        ) as cpf_cnpj,
        devolucoes,        
        id,
        e2eid as id_recebimento,
        cobrancaid as id_cobranca,
        {{normalize_null_values('valor','float') }} as valor_cobranca_aarin,
        {{normalize_null_values('horario','datetime') }} - interval '3 hours' as horario,
        infopagador,
        report_account,
        py_timestamp
 from cte_table
 where 1 = 1
    and rnk = 1
