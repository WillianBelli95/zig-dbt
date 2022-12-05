{{
	config(
        enabled=true
	)
}}

select tipo_registro
    , (substring(dt_criacao_arquivo, 5, 4)+'-'+substring(dt_criacao_arquivo, 3, 2)+'-'+substring(dt_criacao_arquivo, 1, 2)+' '+substring(hora_criacao_arquivo,1,2)+':'+substring(hora_criacao_arquivo,3,2)+':'+substring(hora_criacao_arquivo,5,2))::datetime as dt_criacao_arquivo
    , (substring(dt_ref_movimento, 5, 4)+'-'+substring(dt_ref_movimento, 3, 2)+'-'+substring(dt_ref_movimento, 1, 2))::date as dt_ref_movimento
    , arquivo_versao
    , cod_estabelecimento
    , cnpj_adquirente
    , nome_adquirente
    , seq::int as seq
    , cod_adquirente
    , versao_layout
    --, reservado
    , ec::int as ec
    , (substring(dt_ref,1,4)+'-'+substring(dt_ref,5,2)+'-'+substring(dt_ref,7,2))::date as dt_ref
from {{source('spectrum','lnd_get_file_type_0')}}
/*where 1=1
    {{ incremental_partition_where() }}*/