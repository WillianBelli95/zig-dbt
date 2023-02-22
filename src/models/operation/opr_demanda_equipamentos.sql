{{
    config(
        materialized='view',
        bind=False
    )
}}

{% set smart_pag_a930 = "'SMARTPOS - PAX A930 - Pagseguro'" %}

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
, cte_demanda_equipamentos as (
    select
            file_name,
            sum(case when item in ('SMARTPOS - PAX A930 - Pagseguro') then solicitacao else 0 end) as smart_pag_a930,
            sum(case when item in ('SMARTPOS - SUNMI P2 - Pagseguro') then solicitacao else 0 end) as smart_pag_p2,
            sum(case when item in ('SMARTPOS - PAX A910 - SafraPay') then solicitacao else 0 end) as smart_safra_a910,
            sum(case when item ilike 'PDV%' then solicitacao else 0 end) as pdv,
            sum(case when item in ('POSITIVO - L200') then solicitacao else 0 end) as positivo_l200,
            sum(case when item in ('MODERNINHA X - Pagseguro') then solicitacao else 0 end) as moderninha_a50,
            sum(case when item ilike 'TOTEM%' then solicitacao else 0 end) as totem,
            sum(case when item in ('CARREGADOR - V8') then solicitacao else 0 end) as carregadores_v8,
            sum(case when item in ('CARREGADOR - Tipo C') then solicitacao else 0 end) as carregadores_tipo_c,
            sum(case when item in ('CARTÃO N - PADRÃO') then solicitacao else 0 end) as cartoes_netpdv__padrao,
            sum(case when item in ('CARTÃO Z - PADRÃO') then solicitacao else 0 end) as cartoes_zigpay__padrao,
            sum(case when item in ('CARTÃO N - PERSONALIZADO', 'CARTÃO Z - PERSONALIZADO') then solicitacao else 0 end) as cartoes__personalizados,
            sum(case when item ilike 'BOBINA%' then solicitacao else 0 end) as bobinas,
            sum(case when item in ('SUPORTE PORTA COPO') then solicitacao else 0 end) as suporte_porta_copo,
            sum(0 /*case when item in () then solicitacao else 0 end*/) as cordao_pdvmoderninha, --TODO
            sum(case when item in ('CAPA - APOS') then solicitacao else 0 end) as capa__smart,
            sum(case when item in ('CAPA MODERNINHA X') then solicitacao else 0 end) as capa__moderninha_a50,
            sum(case when item ilike 'POWER BANK%' then solicitacao else 0 end) as power_bank,
            sum(case when item in ('UNIFORME P') then solicitacao else 0 end) as uniforme_p,
            sum(case when item in ('UNIFORME M') then solicitacao else 0 end) as uniforme_m,
            sum(case when item in ('UNIFORME G') then solicitacao else 0 end) as uniforme_g,
            sum(case when item in ('UNIFORME GG') then solicitacao else 0 end) as uniforme_gg,
            sum(case when item ilike 'BONÉ%' then solicitacao else 0 end) as bone,
            sum(case when item ilike 'BATERIA%EXTRA%' then solicitacao else 0 end) as bateria_extra,
            sum(case when item in ('COSTEIRA+PIRULITO') then solicitacao else 0 end) as pirulito_de_caixa
    from
            {{ref('opr_xls_zigplans_pse')}}
    group by
            1
)
select
        *,
        'https://zigpay.sharepoint.com' || file_name as url
from
        cte_info_eventos
left join
        cte_demanda_equipamentos
using
        (file_name)