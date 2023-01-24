{{
    config(
        enabled=true,
        materialized="incremental",
        unique_id="dbt_id"
    )
}}

{%set dbt_id = "md5(carimbo_de_datahora || replace(place_id, chr(10), ''))"%}

with cte_table as (
    select
        *,
        {{dbt_id}} as dbt_id,
        row_number() over(partition by {{dbt_id}} order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_gdr_xlsx_nps') }}
    where 1=1
    {{ incremental_partition_where() }}
)
, datetime_normalizing as (
select
    dbt_id,
    split_part(carimbo_de_datahora,' ', 1) as "carimbo_data",
    split_part(carimbo_de_datahora,' ', 2) as "carimbo_hora"
from cte_table
where rnk = 1 
) 
select
    cte_table.dbt_id,
--	datetime_normalizing.carimbo_data,
--  datetime_normalizing.carimbo_hora,
    (right('20' || split_part(trim(datetime_normalizing.carimbo_data), '/', 3), 4) || '-' || right('0' || split_part(trim(datetime_normalizing.carimbo_data), '/', 2), 2) || '-' || right('0' || split_part(trim(datetime_normalizing.carimbo_data), '/', 1), 2) || ' ' || datetime_normalizing.carimbo_hora)::datetime as carimbo_de_datahora, 
--  carimbo_de_datahora as carimbo_de_datahora_original,
    qual_o_seu_nome_opcional,
    qual_o_nome_do_estabelecimento,
    replace(place_id, chr(10), '') as place_id,
    regional,
    {{ normalize_null_values('"1__a_solucao_que_a_zig_trouxe_para_meu_negocio_se_moldou_de_acordo_com_minha_necessidade_e_as_adversidades_que_surgem_no_dia_a_dia_de_trabalho_sao_adaptadas_da_melhor_maneira_possivel_com_o_que_precisamos"', 'int') }} as "1__a_solucao_que_a_zig_trouxe_para_meu_negocio_se_moldou_de_acordo_com_minha_necessidade_e_as_adversidades_que_surgem_no_dia_a_dia_de_trabalho_sao_adaptadas_da_melhor_maneira_possivel_com_o_que_precisamos",
    {{ normalize_null_values('"2__das_vezes_que_nos_deparamos_com_problemas_a_zig_se_mostrou_segura_na_resolucao_me_deixando_tranquilo_quanto_a_conclusao"', 'int') }} as "2__das_vezes_que_nos_deparamos_com_problemas_a_zig_se_mostrou_segura_na_resolucao_me_deixando_tranquilo_quanto_a_conclusao",
    {{ normalize_null_values('"3__a_qualidade_dos_equipamentos_recebidos_me_atende_bem_tornando_o_dia_a_dia_de_trabalho_da_equipe_mais_linear_e_sem_muita_necessidade_de_manutencao"', 'int') }} as "3__a_qualidade_dos_equipamentos_recebidos_me_atende_bem_tornando_o_dia_a_dia_de_trabalho_da_equipe_mais_linear_e_sem_muita_necessidade_de_manutencao",
    {{ normalize_null_values('"4__a_expectativa_alinhada_na_aquisicao_do_produto_zig_foi_e_continua_sendo_na_pratica_atendida_conforme_combinado"', 'int') }} as "4__a_expectativa_alinhada_na_aquisicao_do_produto_zig_foi_e_continua_sendo_na_pratica_atendida_conforme_combinado",
    {{ normalize_null_values('"5___qual_e_a_probabilidade_de_voce_recomendar_o_nosso_produtoservicoempresa_para_um_amigo_parceiro_ou_familiar"', 'int') }} as "5___qual_e_a_probabilidade_de_voce_recomendar_o_nosso_produtoservicoempresa_para_um_amigo_parceiro_ou_familiar",
    "tem_algo_que_devemos_saber_que_nao_teve_oportunidade_de_apontar_nas_perguntas_dessa_pesquisa_elogio_sugestao_insatisfacaoopcional",
    nuvem_positiva,
    nuvem_negativa
from cte_table
join datetime_normalizing on cte_table.dbt_id = datetime_normalizing.dbt_id
where rnk = 1

