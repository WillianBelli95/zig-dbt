{{
    config(
        enabled=true,
        materialized="incremental",
        unique_id="dbt_id"
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by carimbo_de_datahora order by 1) as rnk
    from {{ source('spectrum', 'lnd_gdr_xls_csat') }}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
    {% endif %}
)
select
    md5(carimbo_de_datahora || place_id) as dbt_id,
    carimbo_de_datahora::datetime as carimbo_de_datahora,
    place_id,
    qual_o_nome_do_estabelecimento_ao_qual_voce_esta_atuando,
    qual_a_regional,
    qual_o_seu_nome_opcional,
    {{ normalize_null_values('"1__no_geral_minha_primeira_impressao_sobre_a_zig_foi_e_continua_sendo_positiva"', 'int') }} as "1__no_geral_minha_primeira_impressao_sobre_a_zig_foi_e_continua_sendo_positiva",
    {{ normalize_null_values('"2__ate_aqui_tudo_foi_muito_organizado_e_a_zig_cuidou_de_todos_os_detalhes"', 'int') }} as "2__ate_aqui_tudo_foi_muito_organizado_e_a_zig_cuidou_de_todos_os_detalhes",
    {{ normalize_null_values('"3__todas_as_duvidas_foram_e_continuam_sendo_sanadas_me_deixando_confortavel_e_seguroa_para_atuar_com_a_ferramenta"', 'int') }} as "3__todas_as_duvidas_foram_e_continuam_sendo_sanadas_me_deixando_confortavel_e_seguroa_para_atuar_com_a_ferramenta",
    {{ normalize_null_values('"4__o_treinamento_que_recebi_da_zig_foi_eficientedidatico_com_informacoes_suficientes_para_minha_atuacao"', 'int') }} as "4__o_treinamento_que_recebi_da_zig_foi_eficientedidatico_com_informacoes_suficientes_para_minha_atuacao",
    {{ normalize_null_values('"5__o_periodo_que_a_zig_esteve_aqui_em_operacoes_assistidas_foram_suficientes_para_eu_desempenhar_a_nova_rotina_com_autonomia_"', 'int') }} as "5__o_periodo_que_a_zig_esteve_aqui_em_operacoes_assistidas_foram_suficientes_para_eu_desempenhar_a_nova_rotina_com_autonomia_",
    {{ normalize_null_values('"6___apesar_de_ser_algo_novo_ja_noto_que_a_energia_zig_que_o_sistema_traz_e_positiva_e_cria_um_ambiente_inovador"', 'int') }} as "6___apesar_de_ser_algo_novo_ja_noto_que_a_energia_zig_que_o_sistema_traz_e_positiva_e_cria_um_ambiente_inovador",
    {{ normalize_null_values('"7__sinto_claramente_que_o_meus_clientes_terao_uma_experiencia_melhor_com_a_solucao_zig"', 'int') }} as "7__sinto_claramente_que_o_meus_clientes_terao_uma_experiencia_melhor_com_a_solucao_zig",
    {{ normalize_null_values('"8__me_sinto_satisfeitoa_com_a_qualidade_dos_equipamentos_que_recebi_para_executar_as_rotinas_com_a_zig"', 'int') }} as "8__me_sinto_satisfeitoa_com_a_qualidade_dos_equipamentos_que_recebi_para_executar_as_rotinas_com_a_zig",
    {{ normalize_null_values('"9___tive_problemas_sistemicos_mas_foi_solucionado_rapidamente"', 'int') }} as "9___tive_problemas_sistemicos_mas_foi_solucionado_rapidamente",
    {{ normalize_null_values('"10__ao_que_se_refere_a_solucao_zig_tenho_facilidade_em_iniciar_e_encerrar_meu_dia_de_trabalho"', 'int') }} as "10__ao_que_se_refere_a_solucao_zig_tenho_facilidade_em_iniciar_e_encerrar_meu_dia_de_trabalho",
    "tem_algo_que_gostaria_de_dizer_que_essa_pesquisa_nao_te_perguntouvamos_deixar_aqui_um_campo_livre_pra_voce_poder_dar_uma_sugestao_opiniao_ou_ate_mesmo_uma_reclamacao_ok",
    qual_seu_gargo_atual,
    nuvem_positiva,
    nuvem_oportunidade


from cte_table
--where rnk = 1