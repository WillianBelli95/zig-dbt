{{
	config(
		materialized="incremental",
		unique_key="dbt_id",
        enabled=true,
        tags=["concil"]
	)
}}

{% set dbt_id = 'md5(id || table_origin)' %}

with cte_numrv as (
	select  numero_rv, cod_produto
	from {{ ref('fin_get_detalhe_rv') }}
	group by 1, 2
) , cte_num_serie as (
	select codigo_transacao, numero_serie_leitor
	from {{ ref('fin_pgs_transacional') }}
	group by 1,2

), cte_ady_comission as (
		select 
                finance.fin_ady_payments_accounting.psp_reference,
                sum(commission_sc) as commission_sc ,
                sum(markup_sc) as markup_sc,
                sum(scheme_fees_sc) as scheme_fees_sc, 
                sum(interchange_sc) as interchange_sc	  
           from {{ ref('fin_ady_payments_accounting') }}
	    group by 1 
) , cte_ady_comission_resume as (
		select 
                cte_ady_comission.psp_reference, 
            cte_ady_comission.commission_sc + cte_ady_comission.markup_sc + cte_ady_comission.scheme_fees_sc + cte_ady_comission.interchange_sc as total_comissao
	    from 												
                cte_ady_comission

), cte_range as (
    select
		    *
    from 
            {{ref('fin_aarin_extrato_bancario_lag')}}
    order by 
            1 asc
), cte_table as (
    select 
    	id as "id"
    	, fin_get_detalhe_cv.cod_ec::text
        , fin_get_detalhe_cv.cod_autorizacao
        , fin_get_detalhe_cv.nsu_adquirente
        , case 
            when cod_terminal like 'EC%' then tid 
            else right('000000'||(fin_get_detalhe_cv.cod_autorizacao)::text,6) || right('000000000'||(fin_get_detalhe_cv.nsu_adquirente)::text,9) 
            end as nsu
        , case
            when cod_terminal like 'EC%' then tid 
            else left(right('000000'||(fin_get_detalhe_cv.numero_cartao)::text,4),4) || right('000000000'||(fin_get_detalhe_cv.nsu_adquirente)::text,9) || right('00000000'||(fin_get_detalhe_cv.cod_terminal)::text,8)
        end as chave_concil      
        , valor_transacao
        , valor_comissao_venda
        , numero_parcelas
        , valor_parcela 
        , cod_terminal
        , left(numero_cartao, 6) as cartao_bin
        , right(numero_cartao, 4) as cartao_holder
       , case cte_numrv.cod_produto  
        	when '01' then 'Título'
        	when '02' then 'Convênio'
        	when '03' then 'Credit'
        	when '00' then 'Cupom Eletrônico'
        	when 'CE' then 'Cupom Eletrônico'
        	when 'CP' then 'Cupom Papel'
        	when 'SM' then 'Credit'
        	when 'SV' then 'Credit'
        	when 'SR' then 'Debit'
        	when 'SE' then 'Debit'
        	when 'PV' then 'Debit'
        	when 'PM' then 'Debit'
        	when 'PE' then 'Debit'
        	when 'PR' then 'Pagamento Recorrente'
        	when 'BM' then 'Credit'
        	when 'BV' then 'Crédit'
        	when 'ED' then 'Debit'
        	when 'EC' then 'Credit'
        	when 'AC' then 'Credit'
        	when 'HC' then 'Credit'
        	when 'CM' then 'Crediário'
        	when 'CV' then 'Crediário'
        	when 'CL' then 'Crediário'
        	when 'CA' then 'Crediário'
        	when 'CH' then 'Crediário'
        end as Produto
        , case cte_numrv.cod_produto 
        	when '01' then 'Título'
        	when '02' then 'Convênio'
        	when '03' then 'Crédito Digital'
        	when '00' then 'Cupom Eletrônico'
        	when 'CE' then 'Cupom Eletrônico'
        	when 'CP' then 'Cupom Papel'
        	when 'SM' then 'Mastercard'
        	when 'SV' then 'Visa'
        	when 'SR' then 'Mastercard'
        	when 'SE' then 'Visa Electron'
        	when 'PV' then 'Carnê Visa Electron'
        	when 'PM' then 'Carnê Maestro'
        	when 'PE' then 'Carnê ELO'
        	when 'PR' then 'Pagamento Recorrente'
        	when 'BM' then 'BNDES Mastercard'
        	when 'BV' then 'BNDES Visa'
        	when 'ED' then 'ELO'
        	when 'EC' then 'ELO'
        	when 'AC' then 'AMEX'
        	when 'HC' then 'HIPERCARD'
        	when 'CM' then 'Mastercard'
        	when 'CV' then 'Visa'
        	when 'CL' then 'ELO'
        	when 'CA' then 'AMEX'
        	when 'CH' then 'HIPERCARD'
        end as Bandeira
         , case status_transacao       	
        	when 'C' then 'Venda'        
        	when 'X' then 'Cancelada'
        	else 'VALIDAR'
        end::text as tipo_evento
        , dt_transacao
        , dt_pagamento
        , 'getnet' as acquirer        
        ,'fin_get_detalhe_cv' as table_origin
        , case 
            when status_transacao = 'C' then True 
            when status_transacao = 'X' then False
        end as fl_concil
        , coalesce(dt_ref, '2022-01-01')::datetime as dms_timestamp
    from {{ ref('fin_get_detalhe_cv') }}
    join cte_numrv
        on fin_get_detalhe_cv.num_rv  = cte_numrv.numero_rv 
    where 1=1
    {%- if is_incremental() %}
        and dt_ref::date >= (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_get_detalhe_cv')::date
    {%- endif %}

    union all

    select 
    	id as "id"
    	, fin_get_ajustes.cod_ec::text
        , null --cod_autorizacao'
        , fin_get_ajustes.nsu_adquirente
        , ('000000'::text) || right('000000000'||(fin_get_ajustes.nsu_adquirente)::text,9) as nsu
        , left(right(('000000'::text)||(fin_get_ajustes.num_cartao)::text,4),4) || right('000000000'||(fin_get_ajustes.nsu_adquirente)::text,9) || right('00000000'||(fin_get_ajustes.num_terminal)::text,8) as chave_concil      
        , valor_ajuste 
        , valor_comissao_venda  --valor_comissao_venda
        , null -- numo_parcelas
        , null --valor_parcela
        , num_terminal --cod_terminal
        , left(num_cartao, 6) as cartao_bin
        , right(num_cartao, 4) as cartao_holder
        , case cte_numrv.cod_produto  
        	when '01' then 'Título'
        	when '02' then 'Convênio'
        	when '03' then 'Credit'
        	when '00' then 'Cupom Eletrônico'
        	when 'CE' then 'Cupom Eletrônico'
        	when 'CP' then 'Cupom Papel'
        	when 'SM' then 'Credit'
        	when 'SV' then 'Credit'
        	when 'SR' then 'Debit'
        	when 'SE' then 'Debit'
        	when 'PV' then 'Debit'
        	when 'PM' then 'Debit'
        	when 'PE' then 'Debit'
        	when 'PR' then 'Pagamento Recorrente'
        	when 'BM' then 'Credit'
        	when 'BV' then 'Crédit'
        	when 'ED' then 'Debit'
        	when 'EC' then 'Credit'
        	when 'AC' then 'Credit'
        	when 'HC' then 'Credit'
        	when 'CM' then 'Crediário'
        	when 'CV' then 'Crediário'
        	when 'CL' then 'Crediário'
        	when 'CA' then 'Crediário'
        	when 'CH' then 'Crediário'
        end as Produto
        , case cte_numrv.cod_produto 
        	when '01' then 'Título'
        	when '02' then 'Convênio'
        	when '03' then 'Crédito Digital'
        	when '00' then 'Cupom Eletrônico'
        	when 'CE' then 'Cupom Eletrônico'
        	when 'CP' then 'Cupom Papel'
        	when 'SM' then 'Mastercard'
        	when 'SV' then 'Visa'
        	when 'SR' then 'Mastercard'
        	when 'SE' then 'Visa Electron'
        	when 'PV' then 'Carnê Visa Electron'
        	when 'PM' then 'Carnê Maestro'
        	when 'PE' then 'Carnê ELO'
        	when 'PR' then 'Pagamento Recorrente'
        	when 'BM' then 'BNDES Mastercard'
        	when 'BV' then 'BNDES Visa'
        	when 'ED' then 'ELO'
        	when 'EC' then 'ELO'
        	when 'AC' then 'AMEX'
        	when 'HC' then 'HIPERCARD'
        	when 'CM' then 'Mastercard'
        	when 'CV' then 'Visa'
        	when 'CL' then 'ELO'
        	when 'CA' then 'AMEX'
        	when 'CH' then 'HIPERCARD'
        end as Bandeira
        , case motivo_ajuste || sinal_ajuste  
        	when '01+' then 'Ajuste à crédito'
        	when '01-' then 'Ajuste à débito'
        	when '02+' then 'Dev. Aluguel'
        	when '02-' then 'Cobrança Aluguel'
        	when '03+' then 'Crédito Cancelamento'
        	when '03-' then 'Débito Cancelamento'
        	when '04+' then 'Dev. Chargeback '
        	when '04-' then 'Chargeback'
        	when '05+' then 'Crédito Recarga Telecom'
        	when '05-' then 'Débito Recarga Telecom'
        	when '06+' then 'Crédito Bilhetagem'
        	when '06-' then 'Débito Bilhetagem'
        	when '07+' then 'Crédito Consulta Serasa'
        	when '07-' then 'Débito Consulta Serasa'
        	when '08+' then 'Crédito Aluguel de verticais'
        	when '08-' then 'Débito Aluguel de verticais'
        	when '09+' then 'Crédito Carga e Recarga Cartão Pré Pago'
        	when '09-' then 'Débito Carga e Recarga Cartão Pré Pago'
        	when '10+' then 'Crédito Manutenção de Cartão'
        	when '10-' then 'Débito Manutenção de Cartão'
        	when '11+' then 'Crédito Venda de Cartão'
        	when '11-' then 'Débito Venda de Cartão'
        	when '12+' then 'Crédito Cancelamento com motivo de Estorno'
        	when '12-' then 'Débito Cancelamento com motivo de Estorno'
        	when '13+' then 'Crédito Recarga com cartão'
        	when '13-' then 'Débito Recarga com cartão'
        	when '14+' then 'Crédito Plataforma Digital'
        	when '14-' then 'Débito Plataforma Digital'
        	when '15+' then 'Crédito GetData'
        	when '15-' then 'Débito GetData'
        	when '16+' then 'Crédito Reversão de Chargeback'
        	when '16-' then 'Débito Reversão de Chargeback'        	
        	else 'VALIDAR'
        end::text as tipo_evento
        , dt_transacao_original  --dt_transacao  
        , dt_pagamento
        , 'getnet' as acquirer             
        , 'fin_get_ajustes' as table_origin
        , case motivo_ajuste || sinal_ajuste  
        	when '01+' then False
        	when '01-' then False
        	when '02+' then False
        	when '02-' then False
        	when '03+' then False
        	when '03-' then False
        	when '04+' then False
        	when '04-' then False
        	when '05+' then False
        	when '05-' then False
        	when '06+' then False
        	when '06-' then False
        	when '07+' then False
        	when '07-' then False
        	when '08+' then False
        	when '08-' then False
        	when '09+' then False
        	when '09-' then False
        	when '10+' then False
        	when '10-' then False
        	when '11+' then False
        	when '11-' then False
        	when '12+' then False
        	when '12-' then False
        	when '13+' then False
        	when '13-' then False
        	when '14+' then False
        	when '14-' then False
        	when '15+' then False
        	when '15-' then False
        	when '16+' then False
        	when '16-' then False 
            end  as fl_concil 
        , coalesce(dt_ref, '2022-01-01')::datetime as dms_timestamp
    from {{ ref('fin_get_ajustes') }}     
    join cte_numrv
        on fin_get_ajustes.num_rv_original  = cte_numrv.numero_rv
    where 1=1
    {%- if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_get_ajustes')
    {%- endif %}

    union all
    
    select
        movimento_api_codigo
    	, estabelecimento::text
        , codigo_autorizacao
        , nsu 
        , codigo_transacao -- nsu 
        , (cartao_bin) || (nsu) ||(numero_serie_leitor)
        , valor_original_transacao
        , taxa_intermediacao
        , quantidade_parcela
        , valor_parcela
        , numero_serie_leitor
        , cartao_bin
        , cartao_holder
        , case meio_pagamento 
		when '0' then 'Operacao conta pagseguro'
		when '1' then 'Debit'
        when '2' then 'Boleto'
        when '3' then 'Credit'
        when '4' then 'Saldo'
		when '7' then 'Deposito em conta'
		when '8' then 'Debit'
		when '9' then 'Debit'
        when '11' then 'Pix'
        else 'VALIDAR'
        end as produto
        , Upper(instituicao_financeira) as bandeira
        , case tipo_evento
        	when '1' then 'Venda'
        	when '2' then 'Ajuste a credito'
        	when '3' then 'Ajuste a debito'
        	when '4' then 'Saque'
        	when '5' then 'Chargeback'
        	when '6' then 'Cancelamento'
        	when '11' then 'Pre-chargeback'
        	when '12' then 'Encerramento Pre-chargeback'
        	else 'VALIDAR'
        end::text as tipo_evento
        , data_venda_ajuste
        , data_prevista_pagamento
        , 'pagseguro' as acquirer        
        , 'fin_pgs_transacional' as table_origin
        , case tipo_evento
            when '1' then True
        	when '2' then False
        	when '3' then False
        	when '4' then False
        	when '5' then False
        	when '6' then False
        	when '11' then False
        	when '12' then False 
            end as fl_concil
        , py_timestamp::datetime
    from {{ ref('fin_pgs_transacional') }}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_pgs_transacional')
    {%- endif %}
    
    union all

    select movimento_api_codigo
    	, estabelecimento::text
        , codigo_autorizacao
        , nsu
        , (cartao_bin) || (nsu) ||(numero_serie_leitor)
        , fin_pgs_financeiro.codigo_transacao        
        , valor_original_transacao
        , taxa_intermediacao
        , quantidade_parcela
        , valor_parcela
        , cte_num_serie.numero_serie_leitor 
        , cartao_bin
        , cartao_holder
        , case meio_pagamento 
    	when '0' then 'Operacao conta pagseguro'
		when '1' then 'Debit'
        when '2' then 'Boleto'
        when '3' then 'Credit'
        when '4' then 'Saldo'
		when '7' then 'Deposito em conta'
		when '8' then 'Debit'
		when '9' then 'Debit'
        when '11' then 'Pix'
        else 'VALIDAR'       
        end as produto
        , Upper(instituicao_financeira) as bandeira
        , case tipo_evento
        	when '1' then 'Pagamento'
        	when '2' then 'Ajuste a credito'
        	when '3' then 'Ajuste a debito'
        	when '4' then 'Saque'
        	when '5' then 'Chargeback'
        	when '6' then 'Cancelamento'
        	when '11' then 'Chargeback financeiro'
        	else 'VALIDAR'
        end::text as tipo_evento
        , data_venda_ajuste
        , null -- data_prevista_pagamento
        , 'pagseguro' as acquirer       
        , 'fin_pgs_financeiro' as table_origin
        , case tipo_evento
        	when '1' then False
        	when '2' then False
        	when '3' then False
        	when '4' then False
        	when '5' then False
        	when '6' then False
        	when '11' then False
        	end as fl_concil
        , py_timestamp::datetime        
    from {{ref('fin_pgs_financeiro')}}
	left join cte_num_serie
	on fin_pgs_financeiro.codigo_transacao = cte_num_serie.codigo_transacao
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_pgs_financeiro')
    {%- endif %}

    union all

    select 
        order_id 
    	, null-- cod_ec
        , null
        , null
        , record_id
        , null -- nsu novo
        , presentment_amount
        , total_fee_amount
        , number_of_installments
        , null
        , merchant_account_id
        , null
        , null
        , initcap(card_type) as produto
        , Upper(payment_instrument_subtype) as bandeira
        , case record_type 
        	when 'sale' then 'Venda'
        	when 'refund' then 'Estorno' 
        	else 'VALIDAR'
        end::text as tipo_evento   	
        , effective_date
        , projected_disbursement_date
        , 'paypal' as acquirer        
        ,'fin_btr_activity_report' as table_origin
        , case record_type 
        	when 'sale' then True
        	when 'refund' then False
        	end as fl_concil
        , py_timestamp::datetime
    from {{ ref('fin_btr_activity_report') }}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_btr_activity_report')
    {%- endif %}

union all

    select id_cobranca
    	, split_part(file_name , '_', 3 ) as file_name  -- cod_ec
        , null -- codigo_autorizacao
        , id_recebimento -- nsu
        , id_recebimento -- (cartao_bin) || (nsu) ||(numero_serie_leitor)
        , id_cobranca -- codigo_transacao        
        , valor_cobranca_aarin --valor_original_transacao
        , valor_retido_aarin -- taxa_intermediacao
        , null --quantidade_parcela
        , valor_cobranca_aarin --valor_parcela
        , null --cte_num_serie.numero_serie_leitor 
        , null --cartao_bin
        , null --cartao_holder
        , 'Pix' as produto
        , 'Pix'  as bandeira
        , 'Venda' as  tipo_evento
        , dt_criacao --data_inicial_transacao
        , dt_pagamento -- data_prevista_pagamento
        , 'aarin' as acquirer       
        , 'fin_aarin_vendas' as table_origin
        , True as fl_concil
        , py_timestamp::datetime
    from {{ref('fin_aarin_vendas')}}	
    where 1=1
        and cpf_cnpj <> '26356125000142' -- pedido em 14/10/22 por Liliane Santos
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_aarin_vendas')
    {%- endif %}

    union all
    -- aarin_api
    select id_cobranca
    	, report_account --split_part(file_name , '_', 3 ) as file_name  -- cod_ec
        , null -- codigo_autorizacao
        , id_recebimento -- nsu
        , id_recebimento -- (cartao_bin) || (nsu) ||(numero_serie_leitor)
        , id_cobranca -- codigo_transacao        
        , valor_cobranca_aarin --valor_original_transacao
        , cte_range.valor --valor_retido_aarin -- taxa_intermediacao
        , null --quantidade_parcela
        , valor_cobranca_aarin --valor_parcela
        , null --cte_num_serie.numero_serie_leitor 
        , null --cartao_bin
        , null --cartao_holder
        , 'Pix' as produto
        , 'Pix'  as bandeira
        , 'Venda' as  tipo_evento
        ,  horario  as  dt_criacao  
        ,  null --dt_pagamento -- data_prevista_pagamento
        , 'aarin_api' as acquirer       
        , 'consultar_pix_recebidos' as table_origin
        , True as fl_concil
        , py_timestamp::datetime
    from {{ref('fin_aarin_consultar_pix_recebidos')}}	
    join
		cte_range
    on
		fin_aarin_consultar_pix_recebidos.horario > cte_range.data_inicial and fin_aarin_consultar_pix_recebidos.horario <= coalesce(cte_range.data_final, getdate())		
    where 1=1
        and cpf_cnpj <> '26356125000142' -- pedido em 14/10/22 por Liliane Santos        
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'consultar_pix_recebidos')
    {%- endif %}
        

	union all

    select id_cobranca
    	, split_part(file_name , '_', 3 ) as file_name  -- cod_ec
        , null -- codigo_autorizacao
        , id_do_recebimento  -- nsu
        , id_do_recebimento -- (cartao_bin) || (nsu) ||(numero_serie_leitor)
        , null -- codigo_transacao        
        , valor_devolvido --valor_original_transacao
        , valor_retido_aarin -- taxa_intermediacao
        , null --quantidade_parcela
        , valor_devolvido --valor_parcela
        , null --cte_num_serie.numero_serie_leitor 
        , null --cartao_bin
        , null --cartao_holder
        , 'Pix' as produto
        , 'Pix'  as bandeira
        , 'Devolucao' as  tipo_evento
        , dt_solicitacao --data_inicial_transacao
        , dt_liquidacao -- data_prevista_pagamento
        , 'aarin' as acquirer       
        , 'fin_aarin_devolucoes' as table_origin
        , False as fl_concil
        , py_timestamp::datetime
    from {{ref('fin_aarin_devolucoes')}}	
    where 1=1
        and cpf_cnpj <> '26356125000142' -- pedido em 14/10/22 por Liliane Santos
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_aarin_devolucoes')
    {%- endif %}

    union all

select 
        system_key_cmm
        , numero_ec_safrapay_submissor
        , codigo_autorizacao
        , nsu_host_transacao
        , right('000000'||(codigo_autorizacao)::text,6) || right('000000000000'||(nsu_host_transacao)::text,12) as nsu
        , right('000000'||(codigo_autorizacao)::text,6) || right('000000000000'||(nsu_host_transacao)::text,12) as chave_concil
        , valor_bruto_venda
        , valor_desconto
        , cast(numero_total_parcelas as integer)
        , valor_bruto_parcela
        , numero_terminal
        , SUBSTRING(numero_cartao, 4 , 6) as cartao_bin
        , right(numero_cartao, 4) as cartao_holder
        , case 
        	when tipo_do_produto = 'C' then 'Credit'
        	when tipo_do_produto = 'D' then 'Debit'
        end as Produto        
        , case 
        	when codigo_bandeira_arranjo = 'AMEX' then 'AMEX'
        	when codigo_bandeira_arranjo = 'ELO' then 'ELO'
        	when codigo_bandeira_arranjo = 'MCRD' then 'Mastercard'
        	when codigo_bandeira_arranjo = 'VISA' then 'Visa'
        	when codigo_bandeira_arranjo = 'HIPR' then 'HIPERCARD'
        end as Bandeira 
        , 'venda' as tipo_evento 
        , data_transacao
        , dt_original_previsao_pagamento
        , 'safra' as acquirer
        , 'fin_safra_cv' as table_origin
        , True as fl_concil
        , min(dms_timestamp::datetime)     
    from {{ref('fin_safra_cv')}}
    where 1=1
    {%- if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_safra_cv')
    {%- endif %}
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21

    	union all

    select 
        system_key_cmm
        , numero_ec_safrapay_submissor
        , null -- cod_autoriazacao
        , nsu_host_transacao_original            
        , right('000000'||(left(num_cartao_transacao_original, 6))::text,6) ||right('000000'||(right(num_cartao_transacao_original, 4))::text,6) || right('000000000000'||(nsu_host_transacao_original)::text,12 ) as nsu
        , right('000000'||(left(num_cartao_transacao_original, 6))::text,6) ||right('000000'||(right(num_cartao_transacao_original, 4))::text,6) || right('000000000000'||(nsu_host_transacao_original)::text,12 ) as chave_concil
        , valor_bruto
        , valor_desconto_comissao
        , cast(numero_total_parcelas as integer)
        , null::float --valor_bruto_parcela
        , numero_terminal
        , left(num_cartao_transacao_original, 6) as cartao_bin
        , right(num_cartao_transacao_original, 4) as cartao_holder
        , case 
            when modalidade_venda = 'CRAV' then 'Credit'
            when modalidade_venda = 'CRED' then 'Credit'
            when modalidade_venda = 'DBAV' then 'Debit'
        end as Produto        
        , case 
            when codigo_bandeira = 'AMEX' then 'AMEX'
            when codigo_bandeira = 'ELO'   then 'ELO'
            when codigo_bandeira = 'MICRD' then 'Mastercard'
            when codigo_bandeira = 'VISA' then 'Visa'
            when codigo_bandeira = 'HIPR' then 'HIPERCARD'
        end as Bandeira 
        , case 
            when tipo_ajuste = '1' then 'Ajuste a credito'
            when tipo_ajuste = '2' then 'Ajuste a debito'
            when tipo_ajuste = '7' then 'Ajuste informativo credito'
            when tipo_ajuste = '8' then 'Ajuste informativo debito'
        end as tipo_evento
        , data_transacao_original
        , dt_original_previsao_pagamento
        , 'safra' as acquirer
        , 'fin_safra_aj' as table_origin
        , False as fl_concil
        , min(dms_timestamp::datetime)     
    from {{ref('fin_safra_aj')}}    
    where 1=1
    {%- if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_safra_aj')
    {%- endif %}
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21

        union all

     select  
            finance.fin_ady_received_payments.psp_reference  as "id"
            , finance.fin_ady_received_payments.merchant_account -- cod_ec
            , finance.fin_ady_received_payments.authorisation_code -- cod_autorizacao
            , finance.fin_ady_received_payments.acquirer_reference --nsu_adquirente
            , finance.fin_ady_received_payments.psp_reference as nsu
            , finance.fin_ady_received_payments.psp_reference as chave_concil      
            , finance.fin_ady_received_payments.amount
            , cte_ady_comission_resume.total_comissao 
            , null --numero_parcelas  nao tivemos parcela ainda
            , null --valor_parcela  nao tivemos parcela ainda
            , finance.fin_ady_payments_accounting.unique_terminal_id --cod_terminal online nao tem
            , finance.fin_ady_received_payments.issuer_id
            , finance.fin_ady_received_payments.shopper_pan 
            , case finance.fin_ady_received_payments.payment_method_variant          	 
                when 'visapremiumcredit' then 'Credit'
                when 'visasuperpremiumcredit' then 'Credit'
                when 'mccredit' then 'Credit'
                when 'visacorporatecredit' then 'Credit'
                when 'mcsuperpremiumdebit' then 'Debit'
                when 'visastandarddebit' then 'Debit'
                when 'visasuperpremiumdebit' then 'Debit'
                when 'maestro' then 'Debit'
                --when 'unknowncard' then ''
                when 'visastandardcredit' then 'Credit'
                when 'visacommercialpremiumdebit' then 'Debit'
                when 'mcsuperpremiumcredit' then 'Credit'
                when 'mcstandardcredit'then 'Credit'
                when 'mcpremiumdebit' then 'Debit'
                when 'elodebit' then 'Debit'
                when 'mcstandarddebit' then 'Debit'
                when 'visapremiumdebit' then 'Debit'
                when 'electron' then 'Debit'
                when 'visacommercialcredit' then 'Credit'
                when 'amex' then 'Credit'
                when 'elocredit' then 'Credit'
                when 'visacommercialpremiumcredit' then 'Credit'
                when 'visacommercialdebit' then 'Debit'
                when 'mc' then 'Credit'
                when 'mcpremiumcredit' then 'Credit'
                when 'visa' then 'Credit'    	        	
            end as Produto
            , case finance.fin_ady_received_payments.payment_method
                when 'maestro' then 'Mastercard'
                when 'elo' then 'ELO'
                when 'unknowncard' then 'Desconhecido'
                when 'mc' then 'Mastercard'  
                when 'visa' then 'Visa' 
                when 'amex' then 'AMEX' 
            end as Bandeira
            , case finance.fin_ady_received_payments.acquirer_response       	
                when 'APPROVED' then 'Venda'  
                else 'Outros status negada-cancelada' 
            end::text as tipo_evento
            , creation_date --dt_transacao
            , finance.fin_ady_payments_accounting.payout_date --dt_pagamento vem da settlement
            , 'adyen' as acquirer        
            ,'fin_ady_received_payments' as table_origin
            , case 
                when finance.fin_ady_received_payments.acquirer_response = 'APPROVED' then True   
                else False    
            end as fl_concil
            , coalesce(fin_ady_received_payments.py_timestamp, current_date)::datetime as py_timestamp    
    from {{ref('fin_ady_received_payments')}}
    join cte_ady_comission_resume
        on fin_ady_received_payments.psp_reference  = cte_ady_comission_resume.psp_reference  
    left join {{ref('fin_ady_payments_accounting')}}
        on fin_ady_received_payments.psp_reference  = finance.fin_ady_payments_accounting.psp_reference
        and finance.fin_ady_payments_accounting.payout_date is not null
        and fin_ady_payments_accounting.record_type in (
            'OpenInstallment',
            'SettledInstallment'
            )
    where 1=1
    {%- if is_incremental() %}
        and fin_ady_received_payments.py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_ady_received_payments')
    {%- endif %}

    union all

    select  
            psp_reference  as "id"
            , merchant_account -- cod_ec
            , null--authorisation_code -- cod_autorizacao
            , null--acquirer_reference --nsu_adquirente
            , finance.fin_ady_payments_accounting.psp_reference as nsu
            , finance.fin_ady_payments_accounting.psp_reference as chave_concil      
            , main_amount
            , commission_sc + markup_sc + scheme_fees_sc + interchange_sc as total_comissao
            , null --numero_parcelas  nao tivemos parcela ainda
            , null --valor_parcela  nao tivemos parcela ainda
            , unique_terminal_id --cod_terminal online nao tem
            , null --issuer_id
            , null --shopper_pan 
            , case payment_method_variant          	 
                when 'visapremiumcredit' then 'Credit'
                when 'visasuperpremiumcredit' then 'Credit'
                when 'mccredit' then 'Credit'
                when 'visacorporatecredit' then 'Credit'
                when 'mcsuperpremiumdebit' then 'Debit'
                when 'visastandarddebit' then 'Debit'
                when 'visasuperpremiumdebit' then 'Debit'
                when 'maestro' then 'Debit'
                --when 'unknowncard' then ''
                when 'visastandardcredit' then 'Credit'
                when 'visacommercialpremiumdebit' then 'Debit'
                when 'mcsuperpremiumcredit' then 'Credit'
                when 'mcstandardcredit'then 'Credit'
                when 'mcpremiumdebit' then 'Debit'
                when 'elodebit' then 'Debit'
                when 'mcstandarddebit' then 'Debit'
                when 'visapremiumdebit' then 'Debit'
                when 'electron' then 'Debit'
                when 'visacommercialcredit' then 'Credit'
                when 'amex' then 'Credit'
                when 'elocredit' then 'Credit'
                when 'visacommercialpremiumcredit' then 'Credit'
                when 'visacommercialdebit' then 'Debit'
                when 'mc' then 'Credit'
                when 'mcpremiumcredit' then 'Credit'
                when 'visa' then 'Credit'    	        	
            end as Produto
            , case payment_method
                when 'maestro' then 'Mastercard'
                when 'elo' then 'ELO'
                when 'unknowncard' then 'Desconhecido'
                when 'mc' then 'Mastercard'  
                when 'visa' then 'Visa' 
                when 'amex' then 'AMEX' 
            end as Bandeira
            , record_type /* case record_type    
                when 'Authorised' then 'Outros'
                when 'SettledInInstallments' then 'Outros'
                when 'SentForRefund' then 'Outros'
                when 'Retried' then 'Outros'
                when 'RefundedInstallment' then 'Outros'
                when 'Error' then 'Outros'
                when 'Received' then 'Outros'
                when 'Cancelled' then 'Outros'
                when 'AuthorisedPending' then 'Outros'
                when 'SentForSettle' then 'Outros'
                when 'OpenInstallment' then 'Outros'
                when 'Refused' then 'Outros'
                when 'Settled'then 'Outros'
                when 'SettledInstallment'then 'Outros'
                when 'RefundedInInstallments' then 'Outros'
                Else 'Validar' 
            end::text as tipo_evento' */
            , booking_date --dt_transacao
            , null --dt_pagamento vem da settlement
            , 'adyen' as acquirer        
            ,'fin_ady_payments_accounting' as table_origin
            , case record_type    
                when 'Authorised' then False
                when 'SettledInInstallments' then False
                when 'SentForRefund' then False
                when 'Retried' then False
                when 'RefundedInstallment' then False
                when 'Error' then False
                when 'Received' then False
                when 'Cancelled' then False
                when 'AuthorisedPending' then False
                when 'SentForSettle' then False
                when 'OpenInstallment' then False
                when 'Refused' then False
                when 'Settled'then False
                when 'SettledInstallment'then False
                when 'RefundedInInstallments' then False
                Else False
                end as fl_concil
            , coalesce(py_timestamp, current_date)::datetime as py_timestamp 
    from {{ref('fin_ady_payments_accounting')}} 
    where 1=1
   {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) - interval '1 days' from {{ this }} where table_origin = 'fin_ady_payments_accounting')
    {%- endif %}
)
select *
    , {{ dbt_id }} as dbt_id
from cte_table