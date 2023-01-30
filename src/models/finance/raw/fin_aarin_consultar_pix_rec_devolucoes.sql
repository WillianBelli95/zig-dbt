{{
    config(
        tags=['concil']
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_arn_pix' -%}

with cte_num as (
	select 0 as num
	union all
	select 1 as num
	union all
	select 2 as num
	union all
	select 3 as num
	union all
	select 4 as num
	union all
	select 5 as num
	union all
	select 6 as num
	union all
	select 7 as num
	union all
	select 8 as num
	union all
	select 9 as num
), cte_array_txt as (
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
        {{normalize_null_values('horario','datetime') }} as horario,
        infopagador,
        report_account,
        py_timestamp
 from {{source(source_schema, source_table)}}
) 
select 
	cte_array_txt.* ,
	--cte_array_txt.id_recebimento as id_r , --excluir depois
	--cte_array_txt.devolucoes as id_d,  -- excluir depois
	--JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 
        JSON_ARRAY_LENGTH(cte_array_txt.devolucoes) as devol_array,
	nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'rtrId' , true), '') as devolucoes_rtrId, 
	nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'id', true), '') as devolucoes_id,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'pixId', true), '') as devolucoes_pixId,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'linkComprovante', true), '') as devolucoes_linkComprovante,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'status', true), '') as devolucoes_status,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'horario', 'solicitacao' ,true), '') as devolucoes_dt_solicitacao,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'horario', 'liquidacao', true), '') as devolucoes_dt_liquidacao,       
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'regrasSplit', true), '') as devolucoes_Split,
        nullif(json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(cte_array_txt.devolucoes, cte_num.num), 'valor', true), '') as devolucoes_valor
from  cte_array_txt , cte_num
where 1 = 1
        --and cte_array_txt.devolucoes <> '[]'
	--and  cte_array_txt.id_recebimento = 'E18236120202210090346s19f202b8e7'
	and  cte_num.num < JSON_ARRAY_LENGTH(cte_array_txt.devolucoes)
order by cte_array_txt.id_recebimento  desc
        