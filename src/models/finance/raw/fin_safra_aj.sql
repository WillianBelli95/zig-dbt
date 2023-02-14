{{
      config(
            enabled=true,
            tags=['concil']
      )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_saf_file_type_aj' -%} 

with cte_table as (
    select *
         , row_number() over(partition by numero_ro, codigo_ajuste order by dms_timestmp  desc) rnk 
    from {{source(source_schema, source_table)}} 
)
select
      tipo_registro,
      identificacao_loja,
      nsu_host_transacao_original,
      case 
	      when data_transacao_original = '00000000' then null
      	  else cast(substring(data_transacao_original, 1,4)||'-' || substring (data_transacao_original, 5,2)||'-'||substring (data_transacao_original, 7,2)as date) end as data_transacao_original,     
      numero_parcela,
      nsu_host_transacao,
      cast(substring(data_transacao_aj, 1,4)||'-' || substring (data_transacao_aj, 5,2)||'-'||substring (data_transacao_aj, 7,2)
      ||' '||substring(horario_transacao, 1,2)||':' ||substring(horario_transacao, 3,2)||':' ||substring(horario_transacao, 5,2)as timestamp) as data_transacao_aj,     
      tipo_lancamento,      
      cast(substring(data_lancamento, 1,4)||'-' || substring (data_lancamento, 5,2)||'-'||substring (data_lancamento, 7,2)as date) as data_lancamento,
      meio_de_captura,
      tipo_ajuste,
      codigo_ajuste,
      desc_motivo_ajuste,      
      cast(valor_bruto as float)/100.00 as valor_bruto,      
      cast(valor_desconto_comissao as float)/100.00 as valor_desconto_comissao,      
      cast(Valor_liq as float)/100.00 as Valor_liq,
      banco,
      agencia,
      conta,
      num_cartao_transacao_original,
      codigo_bandeira,
      codigo_produto,
      numero_op_pagamento,
      system_key_cmm,
      nseq,      
      cast(valor_desconto_4 as float)/100.00 as valor_desconto_4,     
      cast(valor_liq_venda_4 as float)/100.00 as valor_liq_venda_4,
      numero_total_parcelas,
      modalidade_venda,
      data_processamento_original,
      numero_ec_safrapay_submissor,
      numero_terminal,      
      cast(substring(dt_original_previsao_pagamento, 1,4)||'-' || substring (dt_original_previsao_pagamento, 5,2)||'-'||substring (dt_original_previsao_pagamento, 7,2)as date) as dt_original_previsao_pagamento,     
      cast(taxa_antecipacao as float)/100.00 as taxa_antecipacao,
      numero_dias_antecipados,
      numero_ec_safrapay_pagamento,
      numero_ro,
      tipo_conta,
      conta_pagamento,
      dms_timestmp as dms_timestamp     
from cte_table
where 1=1
      and  rnk = 1    
   