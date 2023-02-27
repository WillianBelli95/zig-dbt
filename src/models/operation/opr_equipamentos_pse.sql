{{
    config(
        materialized='table',
        tags=['hourly']
    )
}}

with cte_info_eventos as (
    select
            nome_evento,
            cod_contrato,
            cod_evento,
            case
                when dt_inicio_evento::date >= current_date + interval '5 years' then null
                when dt_inicio_evento::date < '2022-01-01'::date then null
                else dt_inicio_evento::date
            end as dt_inicio_evento,
            case
                when dt_fim_evento::date >= current_date + interval '5 years' then null
                when dt_fim_evento::date < '2022-01-01'::date then null
                else dt_fim_evento::date
            end as dt_fim_evento,
            trim(split_part(split_part(file_name, '/', 9), '.', 2)) as ano_ref,
            trim(split_part(split_part(file_name, '/', 9), '.', 1)) as mes_ref,
            trim(split_part(split_part(file_name, '/', 9), '.', 4)) as sem_ref,
            file_name
    from
            {{ref('opr_xls_zigplans_capa_zigplan')}}
    
    union all
    
    select
            nome_evento,
            cod_contrato,
            cod_evento,
            case
                when dt_inicio_evento::date >= current_date + interval '5 years' then null
                when dt_inicio_evento::date < '2022-01-01'::date then null
                else dt_inicio_evento::date
            end as dt_inicio_evento,
            case
                when dt_fim_evento::date >= current_date + interval '5 years' then null
                when dt_fim_evento::date < '2022-01-01'::date then null
                else dt_fim_evento::date
            end as dt_fim_evento,
            trim(split_part(split_part(file_name, '/', 9), '.', 2)) as ano_ref,
            trim(split_part(split_part(file_name, '/', 9), '.', 1)) as mes_ref,
            trim(split_part(split_part(file_name, '/', 9), '.', 4)) as sem_ref,
            file_name
    from
            {{ref('opr_xls_zigplans_ordem_de_servico')}}
)

select
		 nome_evento,
         cod_contrato,
         cod_evento,
         dt_inicio_evento,
         dt_fim_evento,
         item,
		 opr_xls_zigplans_pse.solicitacao,
         opr_xls_zigplans_pse.saida,
         opr_xls_zigplans_pse.retornooperacao,
         opr_xls_zigplans_pse.avaria,
         opr_xls_zigplans_pse.conferestoque,
         opr_xls_zigplans_pse.avaria_adic,
         ano_ref,
         mes_ref,
         sem_ref,
         cte_info_eventos.file_name,
         'https://zigpay.sharepoint.com' || cte_info_eventos.file_name as url
from 
		cte_info_eventos
join
		{{ref('opr_xls_zigplans_pse')}}
on
		cte_info_eventos.file_name = opr_xls_zigplans_pse.file_name