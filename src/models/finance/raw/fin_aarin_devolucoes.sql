{{
    config(
        enabled=true,
        tags=['concil']
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_csv_aarin_devolucoes' -%}

with cte_convert as (
    select
        * 	
        , cast(replace(valor_pix, ',', '') as integer) as valor_p	
        , cast(replace(valor_devolvido, ',', '') as integer) as valor_d	
        , cast(replace(valor_retido_aarin, ',', '') as integer) as valor_ra
        , row_number () over(partition by id_cobranca order by py_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    /*where 1=1
    {{ incremental_partition_where() }}*/
)
select
      cte_convert.id_cobranca
    , cte_convert.cpf_cnpj
    , cte_convert.id_do_recebimento    
    , cte_convert.valor_p/100.00 as "Valor_pix"
    , cte_convert.id_devolucao
    , case
        when dt_solicitacao = '' then null
        else cast(
            split_part(split_part(dt_solicitacao,' ',1),'/',3) || '-' ||
            split_part(split_part(dt_solicitacao,' ',1),'/',2) || '-' ||
            split_part(split_part(dt_solicitacao,' ',1),'/',1) || ' ' ||
            split_part(split_part(dt_solicitacao,' ',2),'/',1)
        as timestamp)
    end as "dt_solicitacao"
    , case
        when dt_liquidacao = '' then null
        else cast(
            split_part(split_part(dt_liquidacao ,' ',1),'/',3) || '-' ||
            split_part(split_part(dt_liquidacao,' ',1),'/',2) || '-' ||
            split_part(split_part(dt_liquidacao,' ',1),'/',1) || ' ' ||
            split_part(split_part(dt_liquidacao,' ',2),'/',1)
        as timestamp)
    end as "dt_liquidacao"     
    , cte_convert.valor_d/100.00 as "valor_devolvido"
    , cte_convert.valor_ra/100.00 as "valor_retido_aarin"
    , file_name
    , py_timestamp
    , rnk
 from cte_convert
 where 1 = 1
 and rnk = 1
