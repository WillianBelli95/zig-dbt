{{
    config(
        enabled=true,
        tags=['hourly']
    )
}}

select
    id as clickup_id,
    initcap(task_name) as nome_evento,
    task_status,
    projeto as polo,
    case
        when lista like 'receptora%' then null
        when get_array_length(split_to_array(lista, '.')) = 4 then split_part(lista, '.', 1)
        else split_part(lista, '.', 1)
    end as mes,
    case
        when lista like 'receptora%' then null
        when get_array_length(split_to_array(lista, '.')) = 4 then split_part(lista, '.', 4)
        else split_part(lista, '.', 2) || ' ' || split_part(lista, '.', 3)
    end as semana,
    {{ normalize_null_values('_de_backup_planejado', '') }} as pct_de_backup_planejado,
    {{ normalize_null_values('_de_backup_real', '') }} as pct_de_backup_real,
    {{ normalize_null_values('adaptador_tipo_t', 'int') }} as adaptador_tipo_t,
    {{ normalize_null_values('bateria_extra', 'int') }} as bateria_extra,
    {{ normalize_null_values('bobinas', 'int') }} as bobinas,
    {{ normalize_null_values('bone', 'int') }} as bone,
    {{ normalize_null_values('cabo_usb__tipo_c', 'int') }} as cabo_usb__tipo_c,
    {{ normalize_null_values('cabo_usb__v8', 'int') }} as cabo_usb__v8,
    {{ normalize_null_values('cafeteira_220v', 'int') }} as cafeteira_220v,
    {{ normalize_null_values('caixa_acrilico_organizadora', 'int') }} as caixa_acrilico_organizadora,
    {{ normalize_null_values('caixas_extras_g', 'int') }} as caixas_extras_g,
    {{ normalize_null_values('caixas_extras_m', 'int') }} as caixas_extras_m,
    {{ normalize_null_values('caixas_extras_p', 'int') }} as caixas_extras_p,
    {{ normalize_null_values('capa__moderninha_a50', 'int') }} as capa__moderninha_a50,
    {{ normalize_null_values('capa__smart', 'int') }} as capa__smart,
    {{ normalize_null_values('capa_de_chuva', 'int') }} as capa_de_chuva,
    {{ normalize_null_values('carregadores_tipo_c', 'int') }} as carregadores_tipo_c,
    {{ normalize_null_values('carregadores_v8', 'int') }} as carregadores_v8,
    {{ normalize_null_values('carrinho_de_transporte', 'int') }} as carrinho_de_transporte,
    {{ normalize_null_values('cartao_netpdv__personalizado', 'int') }} as cartao_netpdv__personalizado,
    {{ normalize_null_values('cartao_zigpay__padrao', 'int') }} as cartao_zigpay__padrao,
    {{ normalize_null_values('cartao_zigpay__personalizado', 'int') }} as cartao_zigpay__personalizado,
    {{ normalize_null_values('cartoes_netpdv__padrao', 'int') }} as cartoes_netpdv__padrao,
    {{ normalize_null_values('chip_dados__claro', 'int') }} as chip_dados__claro,
    {{ normalize_null_values('chip_dados__oi', 'int') }} as chip_dados__oi,
    {{ normalize_null_values('chip_dados__tim', 'int') }} as chip_dados__tim,
    {{ normalize_null_values('chip_dados__vivo', 'int') }} as chip_dados__vivo,
    nullif(regexp_replace({{ normalize_null_values('codigo_da_proposta', '') }}, '[^0-9]', '', 1, 'ip'), '')::int as codigo_da_proposta,
    {{ normalize_null_values('contato_do_cliente', '') }} as contato_do_cliente,
    {{ normalize_null_values('cordao_pdvmoderninha', 'int') }} as cordao_pdvmoderninha,
    (timestamp 'epoch' + {{ normalize_null_values('left(data_do_evento, 10)', 'int') }} * interval '1 second')::date as data_do_evento,
    (timestamp 'epoch' + {{ normalize_null_values('left(data_limite_para_expedicao, 10)', 'int') }} * interval '1 second')::date as data_limite_para_expedicao,
    (timestamp 'epoch' + {{ normalize_null_values('left(data_prevista_de_retorno, 10)', 'int') }} * interval '1 second')::date as data_prevista_de_retorno,
    {{ normalize_null_values('demanda_real_qtd_maquinas', 'int') }} as demanda_real_qtd_maquinas,
    {{ normalize_null_values('executivo', '') }} as executivo,
    {{ normalize_null_values('extensao', 'int') }} as extensao,
    {{ normalize_null_values('fonte_usb', 'int') }} as fonte_usb,
    {{ normalize_null_values('id_ou_codigo_place', '') }} as id_ou_codigo_place,
    {{ normalize_null_values('impressora_laser', 'int') }} as impressora_laser,
    {{ normalize_null_values('impressora_zebra', 'int') }} as impressora_zebra,
    {{ normalize_null_values('kit_papelaria_caneta_fita_etiqueta_etc', 'int') }} as kit_papelaria_caneta_fita_etiqueta_etc,
    {{ normalize_null_values('leitor_de_codigo_de_barrasqr_code', 'int') }} as leitor_de_codigo_de_barrasqr_code,
    {{ normalize_null_values('local_do_evento', '') }} as local_do_evento,
    {{ normalize_null_values('moderninha_a50', 'int') }} as moderninha_a50,
    {{ normalize_null_values('monitor__carregador', 'int') }} as monitor__carregador,
    {{ normalize_null_values('organizadoracliente', '') }} as organizadoracliente,
    {{ normalize_null_values('pdv_motorola', 'int') }} as pdv_motorola,
    {{ normalize_null_values('pdv_p2_mini', 'int') }} as pdv_p2_mini,
    {{ normalize_null_values('pdv_sony', 'int') }} as pdv_sony,
    {{ normalize_null_values('pipe_comercial_qtd_maquinas', 'int') }} as pipe_comercial_qtd_maquinas,
    {{ normalize_null_values('pirulito_de_caixa', 'int') }} as pirulito_de_caixa,
    {{ normalize_null_values('pontos_de_tomada', 'int') }} as pontos_de_tomada,
    {{ normalize_null_values('positivo_l200', 'int') }} as positivo_l200,
    {{ normalize_null_values('possui_wifi', '') }} as possui_wifi,
    {{ normalize_null_values('power_bank', 'int') }} as power_bank,
    {{ normalize_null_values('pulseira_silicone_netpdv', 'int') }} as pulseira_silicone_netpdv,
    {{ normalize_null_values('pulseira_tecido_netpdv__personalizado', 'int') }} as pulseira_tecido_netpdv__personalizado,
    {{ normalize_null_values('pulseira_tecido_zigpay__padrao', 'int') }} as pulseira_tecido_zigpay__padrao,
    {{ normalize_null_values('pulseira_tecido_zigpay__personalizado', 'int') }} as pulseira_tecido_zigpay__personalizado,
    {{ normalize_null_values('qtd_solicitado_ao_estoque', 'int') }} as qtd_solicitado_ao_estoque,
    {{ normalize_null_values('qtd_utilizada_no_evento', 'int') }} as qtd_utilizada_no_evento,
    {{ normalize_null_values('quantidade_de_consultores', 'int') }} as quantidade_de_consultores,
    {{ normalize_null_values('quantidade_de_supervisores', 'int') }} as quantidade_de_supervisores,
    {{ normalize_null_values('responsavel_operacional', '') }} as responsavel_operacional,
    {{ normalize_null_values('sacolas', 'int') }} as sacolas,
    case site_de_precarga
        when '0' then false
        when '1' then true
        else null
    end as site_de_precarga,
    case site_de_reembolso
        when '0' then false
        when '1' then true
        else null
    end as site_de_reembolso,
    case sla
        when '0' then 'Dentro'
        when '1' then 'Fora'
        else null
    end as sla,
    {{ normalize_null_values('smart_getnet_n910', 'int') }} as smart_getnet_n910,
    {{ normalize_null_values('smart_pag_a930', 'int') }} as smart_pag_a930,
    {{ normalize_null_values('smart_pag_p2', 'int') }} as smart_pag_p2,
    {{ normalize_null_values('smart_safra_a910', 'int') }} as smart_safra_a910,
    case solucao
        when '0' then 'Cashless'
        when '1' then 'Ficha'
        when '2' then 'Misto'
        else null
    end as solucao,
    {{ normalize_null_values('status_uso', '') }} as status_uso,
    {{ normalize_null_values('suporte_porta_copo', 'int') }} as suporte_porta_copo,
    {{ normalize_null_values('tablet', 'int') }} as tablet,
    {{ normalize_null_values('tamanho_do_evento', '') }} as tamanho_do_evento,
    case tipo
        when '0' then 'Evento'
        when '1' then 'Evento Recorrente'
        when '2' then 'Casa de Evento'
        when '3' then 'Casa'
        when '4' then 'Festa Junina'
        when '5' then 'Réveillon'
        when '6' then 'Festival'
        when '7' then 'Carnaval'
        when '8' then 'Feiras/Exposições'
        else null
    end as tipo,
    case tipo_produto
        when '0' then 'Produto N'
        when '1' then 'Produto Z'
        else null
    end as tipo_produto,
    {{ normalize_null_values('totem', 'int') }} as totem,
    {{ normalize_null_values('transformador_110220', 'int') }} as transformador_110220,
    {{ normalize_null_values('uniforme_g', 'int') }} as uniforme_g,
    {{ normalize_null_values('uniforme_gg', 'int') }} as uniforme_gg,
    {{ normalize_null_values('uniforme_m', 'int') }} as uniforme_m,
    {{ normalize_null_values('uniforme_p', 'int') }} as uniforme_p
from {{ ref('opr_dev__planejamento_pivot') }}
