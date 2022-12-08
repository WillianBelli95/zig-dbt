
{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_saf_file_type_ro' -%} 
 
 select 
		tipo_registro,  
		identificacao_loja,            
		ro_numero_ec_safrapay_submissor, 
		cast ('20'|| substring (ro_dt_operacao_ro, 1,2)||'-' || substring (ro_dt_operacao_ro, 3,2)||'-'||substring (ro_dt_operacao_ro, 5,2)as date) as ro_dt_operacao_ro,
		cast ('20'|| substring (ro_dt_processamento, 1,2)||'-' || substring (ro_dt_processamento, 3,2)||'-'||substring (ro_dt_processamento, 5,2)as date) as ro_dt_processamento,
		cast ('20'|| substring (ro_dt_pagamento_original, 1,2)||'-' || substring (ro_dt_pagamento_original, 3,2)||'-'||substring (ro_dt_pagamento_original, 5,2)as date) as ro_dt_pagamento_original,
		ro_num_meio_captura,
		ro_num_modalidade_venda,
		ro_num_bandeira,
		ro_num_terminal,
		ro_num_parcela,
		ro_num_total_parcelas, 
		ro_reservado, 
		tipo_transacao,
		num_ajuste,
		tipo_lancamento,
		cast(substring(data_lancamento, 1,4)||'-' || substring (data_lancamento, 5,2)||'-'||substring (data_lancamento, 7,2)as date) as data_lancamento,
		numero_ec_safrapay_pagamentos, 
		numero_op_pagamento,
		qtd_transacoes_RO,			
        cast(valor_total as float)/100.00 as valor_total,       
        cast(valor_bruto as float)/100.00 as valor_bruto,        
        cast( valor_desconto_administrativo as float)/10000.00 as valor_desconto_administrativo,                 
        cast(valor_liquido as float)/10000.00 as valor_liquido,       
        cast(valor_desconto_antecipado as float)/1000.00 as valor_desconto_antecipado,         
        cast(valor_liquido_antecipado as float)/1000.00 as valor_liquido_antecipado,         
        cast(taxa_administrativa as float)/1000.00 as taxa_administrativa,         
        cast(taxa_antecipacao as float)/1000.00 as taxa_antecipacao,    
        num_dias_antecipados,      
        banco,       
        agencia,      
        conta,
        identificacao_moeda,
        nseq,
        tipo_conta,
        conta_pagamento        
from {{source(source_schema, source_table)}}
/*where 1=1
    {{ incremental_partition_where() }}*/
