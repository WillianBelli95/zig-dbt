{{
    config(
        enabled=true,
        materilized="incremental",
        unique_key="id"
    )
}}

with cte_table as (
    select
        *,
        split_part("cidadeufid",'.',1) as cidadeufid2,
        row_number() over(partition by id order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk,
        rank() over(partition by py_timestamp order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk2
    from {{ source('spectrum', 'lnd_lst_pipe_eventos') }}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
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
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select
    id::int as id,
    {{ normalize_null_values('modified', 'datetime') }} as modified,
    {{ normalize_null_values('created', 'datetime') }} as created,
    {{ normalize_null_values('authorid', 'int') }} as authorid,
    {{ normalize_null_values('editorid', 'int') }} as editorid,
    {{ normalize_null_values('guid', '') }} as guid,
    {{ normalize_null_values('datain_x00ed_cioevento', 'date') }} as data_inicio_evento,
    {{ normalize_null_values('datafimevento', 'date') }} as data_fim_evento,
    {{ normalize_null_values('nomeevento', '') }} as nome_evento,
    {{ normalize_null_values('nomeeventofinanceiroid', 'int') }} as nome_evento_financeiro_id,
    {{ normalize_null_values('nomecliente_x002f_organiza_x00e7', '') }} as nome_cliente_organizacao,
    {{ normalize_null_values('codcontrato', 'int') }} as cod_contrato,
    {{ normalize_null_values('tipoevento', '') }} as tipo_evento,
    {{ normalize_null_values('nomeclienterespons_x00e1_vel', '') }} as nome_cliente_responsavel,
    {{ normalize_null_values('telefonecontato', '') }} as telefone_contato,
    {{ normalize_null_values('e_x002d_mail', '') }} as email,
    {{ normalize_null_values('p_x00f3_loid', 'int') }} as polo,
    {{ normalize_null_values('tipodeprodutoid', 'int') }} as tipo_de_produto_id,
    {{ normalize_null_values('statusnegocia_x00e7__x00e3_o', '') }} as status_negociacao,
    {{ normalize_null_values('qtdedediasdeevento', 'int') }} as qtd_de_dias_de_evento,
    {{ normalize_null_values('p_x00fa_blicopordia', 'int') }} as publico_por_dia,
    {{ normalize_null_values('tipodeservi_x00e7_o', '') }} as tipo_de_servico,
    {{ normalize_null_values('qtdedesmartpos', 'int') }} as qtd_de_smart_pos,
    {{ normalize_null_values('qtdedepdv', 'int') }} as qtd_de_pdv,
    {{ normalize_null_values('tipochip', '') }} as tipo_chip,
    {{ normalize_null_values('qtdechippersonalizado', 'int') }} as qtd_de_chip_personalizado,
    {{ normalize_null_values('qtdecart_x00e3_ocomodato', 'int') }} as qtd_de_cartao_comodato,
    {{ normalize_null_values('qtdedetotens', 'int') }} as qtd_de_totens,
    {{ normalize_null_values('wifi', '') }} as wifi,
    {{ normalize_null_values('adquirente', '') }} as adquirente,
    {{ normalize_null_values('responsabilidadehospedagem', '') }} as responsabilidade_de_hospedagem,
    {{ normalize_null_values('pagadorhospedagem', '') }} as pagador_hospedagem,
    {{ normalize_null_values('sitepr_x00e9__x002d_carga', '') }} as site_pre_carga,
    {{ normalize_null_values('sitereembolso', '') }} as site_reembolso,
    {{ normalize_null_values('trocaprodutopor_x00c1_gua', '') }} as troca_produto_por_agua,
    {{ normalize_null_values('hospedagem', '') }} as hospedagem,
    {{ normalize_null_values('m_x00ea_sinevento', 'int') }} as mes_inicio_evento,
    /*{{ normalize_null_values('endere_x00e7_o0', '') }} as endereco,*/
    {{ normalize_null_values('countryorregion', '') }} as country_region,
    {{ normalize_null_values('state', '') }} as "state",
    {{ normalize_null_values('city', '') }} as city,
    {{ normalize_null_values('postalcode', '') }} as postalcode,
    {{ normalize_null_values('street', '') }} as street,
    /*{{ normalize_null_values('geoloc', '') }} as geoloc,*/
    {{ normalize_null_values('cidadeufid2', '') }} as cidadeufid,
    {{ normalize_null_values('dispname', '') }} as dispname,
    {{ normalize_null_values('pessoaid', 'int') }} as pessoaid,
    {{ normalize_null_values('transporte', '') }} as transporte,
    {{ normalize_null_values('responsabilidadetransporte', '') }} as responsabilidadetransporte,
    {{ normalize_null_values('pagadortransporte', '') }} as pagadortransporte,
    {{ normalize_null_values('pessoastringid', 'int') }} as pessoastringid,
    {{ normalize_null_values('app', '') }} as app,
    {{ normalize_null_values('tipochipvendido', '') }} as tipochipvendido,
    {{ normalize_null_values('respons_x00e1_veloperacionalid', 'int') }} as responsaveloperacionalid,
    {{ normalize_null_values('respons_x00e1_veloperacionalstringid', 'int') }} as responsaveloperacionalstringid,
    case when rnk2 <> rnk then true else false end as isdeleted
from cte_table
where rnk = 1
