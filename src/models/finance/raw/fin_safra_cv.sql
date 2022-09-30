{{
    config(
        materialized="incremental",
        unique_key="dbt_id",
        tags=["concil"]
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_saf_file_type_cv' -%} 

with cte_table as (
    select *
        , rank() over(partition by file_name order by dms_timestmp desc) rnk
        , row_number() over(partition by system_key_cmm order by dms_timestmp desc) as rnk_id
    from {{source(source_schema, source_table)}}
    where 1=1
    {%- if is_incremental() %}
        {%- if get_start_run_hour() == 0 %}
        and ((
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        ))
        {%- else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {%- endif %}
    {%- endif %}
)
select
    md5(system_key_cmm) as dbt_id,
    tipo_registro,
    identificacao_loja,
    nsu_host_transacao,       
    cast(substring(data_transacao, 1,4)||'-' || substring (data_transacao, 5,2)||'-'||substring (data_transacao, 7,2)
    ||' '||substring(horario_transacao, 1,2)||':' ||substring(horario_transacao, 3,2)||':' ||substring(horario_transacao, 5,2) as timestamp) as data_transacao,       
    tipo_lancamento,
    cast(substring(data_lancamento, 1,4)||'-' || substring (data_lancamento, 5,2)||'-'||substring (data_lancamento, 7,2) as date) as data_lancamento,
    tipo_do_produto,
    meio_de_captura_,        
    cast(valor_bruto_venda as float)/100.00 as valor_bruto_venda,        
    cast(valor_desconto as float)/100.00 as valor_desconto,        
    cast(Valor_liq_Venda as float)/100.00 as Valor_liq_Venda,
    numero_cartao,
    numero_parcela,
    numero_total_parcelas,         
    cast(valor_bruto_parcela as float)/100.00 as valor_bruto_parcela,        
    cast(valor_desconto_parcela as float)/100.00 as valor_desconto_parcela,        
    cast(valor_liquido_parcela as float)/100.00 as valor_liquido_parcela,
    banco,
    agencia,
    conta,        
    codigo_autorizacao,
    codigo_bandeira_arranjo,
    codigo_produto,
    modalidade_venda,
    numero_op_pagamento,
    system_key_cmm,
    nseq,
    id_transacao,       
    cast(valor_desconto_4 as float)/10000.00 as valor_desconto_4,        
    cast(valor_liq_venda_4 as float)/10000.00 as valor_liq_venda_4,
    indicador_local_emissao_cartao,        
    cast(taxa_administracao as float)/100.00 as taxa_administracao,        
    cast(substring(data_processamento, 1,4)||'-' || substring (data_processamento, 5,2)||'-'||substring (data_processamento, 7,2) as date) as data_processamento,
    numero_ec_safrapay_submissor,
    numero_terminal,        
    cast(substring(dt_original_previsao_pagamento, 1,4)||'-' || substring (dt_original_previsao_pagamento, 5,2)||'-'||substring (dt_original_previsao_pagamento, 7,2)as date) as dt_original_previsao_pagamento,
    numero_dias_antecipados,
    numero_ec_safrapay_pagamentos,
    modo_entrada_captura,
    tipo_equip_captura,        
    cast(valor_taxa_embarque as float)/100.00 as valor_taxa_embarque,
    numero_ro,        
    cast(valor_entrada as float)/100.00 as  valor_entrada,
    tipo_conta,       
    conta_pagamento,        
    cast(valor_bruto_unificado_4 as float)/10000.00 as valor_bruto_unificado_4,        
    cast(valor_desconto_total_4 as float)/10000.00 as  valor_desconto_total_4,
    identificacao_safra_qrcode,
    file_name,
    dms_timestmp as dms_timestamp
from cte_table
where rnk = 1
    and rnk_id = 1
