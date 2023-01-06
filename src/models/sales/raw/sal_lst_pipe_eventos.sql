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
        rank() over(order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk2
    from {{ source('spectrum', 'lnd_lst_pipe_eventos') }}
    where 1=1
        and file_name is not null
    {{ incremental_partition_where() }}
)
select
    id::int as id,
    {{ normalize_null_values('modificado', 'datetime') }} as modified,
    {{ normalize_null_values('criado', 'datetime') }} as created,
    {{ normalize_null_values('criado_por', '') }} as author,
    {{ normalize_null_values('modificado_por', 'int') }} as editor,
    /*{{ normalize_null_values('guid', '') }} as guid,*/
    {{ normalize_null_values('data_inicio_evento', 'date') }} as data_inicio_evento,
    {{ normalize_null_values('data_fim_evento', 'date') }} as data_fim_evento,
    {{ normalize_null_values('nome_evento', '') }} as nome_evento,
    /*{{ normalize_null_values('nomeeventofinanceiroid', 'int') }} as nome_evento_financeiro_id,*/
    {{ normalize_null_values('nome_cliente__organizacao', '') }} as nome_cliente_organizacao,
    {{ normalize_null_values('cod_contrato', 'int') }} as cod_contrato,
    {{ normalize_null_values('tipo_evento', '') }} as tipo_evento,
    {{ normalize_null_values('nome_cliente_responsavel', '') }} as nome_cliente_responsavel,
    {{ normalize_null_values("replace(telefone_contato, '.0', '')", '') }} as telefone_contato,
    {{ normalize_null_values('email', '') }} as email,
    {{ normalize_null_values("split_part(polo, '#', 2)", '') }} as polo,
    {{ normalize_null_values("split_part(tipo_de_produto, '#', 2)", '') }} as tipo_de_produto,
    {{ normalize_null_values('status_negociacao', '') }} as status_negociacao,
    /*{{ normalize_null_values('qtd_de_dias_de_evento', 'int') }} as qtd_de_dias_de_evento,*/
    {{ normalize_null_values('publico_por_dia', 'int') }} as publico_por_dia,
    /*{{ normalize_null_values('tipodeservi_x00e7_o', '') }} as tipo_de_servico,*/
    {{ normalize_null_values('qtde_de_smartpos', 'int') }} as qtd_de_smartpos,
    {{ normalize_null_values('qtde_de_pdv', 'int') }} as qtd_de_pdv,
    {{ normalize_null_values('tipo_chip', '') }} as tipo_chip,
    {{ normalize_null_values('qtdechippersonalizado', 'int') }} as qtd_de_chip_personalizado,
    {{ normalize_null_values('qtde_cartao_comodato', 'int') }} as qtd_de_cartao_comodato,
    {{ normalize_null_values('qtde_de_totens', 'int') }} as qtd_de_totens,
    {{ normalize_null_values('wifi', '') }} as wifi,
    {{ normalize_null_values('adquirente', '') }} as adquirente,
    {{ normalize_null_values('responsabilidade_hospedagem', '') }} as responsabilidade_de_hospedagem,
    {{ normalize_null_values('pagador_hospedagem', '') }} as pagador_hospedagem,
    {{ normalize_null_values('site_precarga', '') }} as site_pre_carga,
    {{ normalize_null_values('site_reembolso', '') }} as site_reembolso,
    {{ normalize_null_values('troca_produto_por_agua', '') }} as troca_produto_por_agua,
    {{ normalize_null_values('hospedagem', '') }} as hospedagem,
    {{ normalize_null_values("split_part(mes_inicio_evento, '#', 2)", 'int') }} as mes_inicio_evento,
    /*{{ normalize_null_values('endere_x00e7_o0', '') }} as endereco,*/
    /*{{ normalize_null_values('countryorregion', '') }} as country_region,
    {{ normalize_null_values('state', '') }} as "state",
    {{ normalize_null_values('city', '') }} as city,
    {{ normalize_null_values('postalcode', '') }} as postalcode,
    {{ normalize_null_values('street', '') }} as street,*/
    /*{{ normalize_null_values('geoloc', '') }} as geoloc,*/
    {{ normalize_null_values("split_part(cidade_uf, '#', 2)", '') }} as cidade_uf,
    {{ normalize_null_values("split_part(cidade_uf_uf, '#', 2)", '') }} as uf,
    /*{{ normalize_null_values('dispname', '') }} as dispname,*/
    /*{{ normalize_null_values('pessoaid', 'int') }} as pessoaid,*/
    /*{{ normalize_null_values('transporte', '') }} as transporte,
    {{ normalize_null_values('responsabilidadetransporte', '') }} as responsabilidadetransporte,
    {{ normalize_null_values('pagadortransporte', '') }} as pagadortransporte,
    {{ normalize_null_values('pessoastringid', 'int') }} as pessoastringid,*/
    {{ normalize_null_values('app', '') }} as app,
    {{ normalize_null_values('responsavel_operacional', '') }} as responsavel_operacional,
    /*{{ normalize_null_values('respons_x00e1_veloperacionalstringid', 'int') }} as responsaveloperacionalstringid,*/
    case when rnk2 <> rnk then true else false end as isdeleted,
    py_timestamp
from cte_table
where rnk = 1
