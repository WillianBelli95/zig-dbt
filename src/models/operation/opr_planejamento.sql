{{
    config(
        enabled=false
    )
}}

select
	upper(aba) as "SEMANA"
	,polo
	,ano
	,split_part(mes,'-',2) as "mes"
	, {{ normalize_null_values('quantidade', 'int') }} as quantidade
	,tipo
	,nome_do_responsavel
	, {{ normalize_null_values('comercial', '') }} as comercial
	,organizador
	,evento
	,produto
	, {{ normalize_null_values('tamanho_evento', '') }} as tamanho_evento
	, {{ normalize_null_values('sla', '') }} as sla
	, split_part(upper({{ normalize_null_values('solucao', '') }}), ' ', 1) as solucao
	,{{ normalize_date_column('data_inicio_evento') }} as data_inicio_evento
	,{{ normalize_date_column('data_fim_evento') }} as data_fim_evento
	,{{ normalize_date_column('data_volta_equipamento') }} as data_volta_equipamento
	,cidade
	,{{ normalize_date_column('data_envio_pse') }} as data_envio_pse
	,horario_entrega_pse
	,status
	, {{ normalize_null_values('smart_getnet', 'int') }} as smart_getnet
	, {{ normalize_null_values('smart_pagseguro', 'int') }} as smart_pagseguro
	, {{ normalize_null_values('smart_safra', 'int') }} as smart_safra
	, {{ normalize_null_values('pdv', 'int') }} as pdv
	, {{ normalize_null_values('positivo_l200', 'int') }} as positivo_l200
	, {{ normalize_null_values('moderninha', 'int') }} as moderninha
	, {{ normalize_null_values('totem_zig', 'int') }} as totem_zig
	, {{ normalize_null_values('totem_pag', 'int') }} as totem_pag
	, {{ normalize_null_values('carregador_getnet', 'int') }} as carregador_getnet
	, {{ normalize_null_values('cartao_net_pdv', 'int') }} as cartao_net_pdv
	, {{ normalize_null_values('cartao_zigpay', 'int') }} as cartao_zigpay
	, {{ normalize_null_values('cartao_personalizado', 'int') }} as cartao_personalizado
	, {{ normalize_null_values('bobina_cx', 'int') }} as bobina_cx
	, {{ normalize_null_values('cordao_suporte', 'int') }} as cordao_suporte
	, {{ normalize_null_values('capa_smart', 'int') }} as capa_smart
	, {{ normalize_null_values('power_bank', 'int') }} as power_bank
	, {{ normalize_null_values('filtro_de_linha', 'int') }} as filtro_de_linha
	, {{ normalize_null_values('head', '') }} as head
	, {{ normalize_null_values('lider', '') }} as lider
	, {{ normalize_null_values('supervisor', 'int') }} as supervisor
	, {{ normalize_null_values('tecnico', 'int') }} as tecnico
	, {{ normalize_null_values('dash', '') }} as dash
	, {{ normalize_null_values('place', '') }} as place
from operation.opr_xls_planejamento_operacoes
where 1=1
	and polo <> 'SP'

union all

/*
select
    upper(split_part(lista, ' ', 3) || ' ' || left(split_part(lista, ' ', 2), 1)) as semana,
    'SP' as polo,
    '2022' as ano,
    upper(split_part(lista, ' ', 1)) as mes,
    1 as quantidade,
    upper(case tipo
        when '0' then 'Evento'
        when '1' then 'Evento Recorrente'
        when '2' then 'Casa de Evento'
        when '3' then 'Casa'
        when '4' then 'Festa Junina'
        when '5' then 'Réveillon'
        when '6' then 'Festival'
        when '7' then 'Carnaval'
        when '8' then 'Feiras/Exposições'
    end) as tipo,
    organizadoracliente as nome_do_responsavel,
    case executivo
        when '0' then 'Nérope Bulgareli'
        when '1' then 'Bruno Lindoso'
        when '2' then 'Carlos Lino'
        when '3' then 'Camila Sacchetin'
        when '4' then 'Celson Correia'
        when '5' then 'Claudio Silva'
        when '6' then 'Daniel Quintino'
        when '7' then 'Danilo Mota'
        when '8' then 'Demitri Acquesta'
        when '9' then 'Marco Argiona'
        when '10' then 'Zenon Rezende'
        when '11' then 'Eduardo Baldasso'
    end as comercial,
    organizadoracliente as organizadora_cliente,
    task_name as evento,
    case tipo_produto
        when '0' then 'NET'
        when '1' then 'ZIG'
    end as tipo_produto,
    case tamanho_do_evento
        when '0' then 'P'
        when '1' then 'M'
        when '2' then 'G'
        when '3' then 'MEGA'
    end as tamanho,
    case sla
        when '0' then 'DENTRO'
        when '1' then 'FORA'
    end as sla,
    upper(case solucao
        when '0' then 'Cashless'
        when '1' then 'Ficha'
        when '2' then 'Misto'
    end) as solucao,
    (timestamp 'epoch' + left(data_do_evento, 10)::int * interval '1 second')::date as data_do_evento,
    null::date as data_fim_do_evento,
    (timestamp 'epoch' + left(data_prevista_de_retorno, 10)::int * interval '1 second')::date as data_prevista_de_retorno,
    local_do_evento,
    null::date as data_envio_pse,
    null as horario_entrega_pse,
    status,
    {{ normalize_null_values('smart_getnet_n910', 'int') }},
    {{ normalize_null_values('smart_pag_a930', 'int') }},
    {{ normalize_null_values('smart_safra_a910', 'int') }},
    pdv_motorola::float::int + pdv_p2_mini::float::int + pdv_sony::float::int as pdv,
    {{ normalize_null_values('positivo_l200', 'int') }},
    {{ normalize_null_values('moderninha_a50', 'int') }},
    {{ normalize_null_values('totem', 'int') }},
    null::int,
    {{ normalize_null_values('carregadores_v8', 'int') }},
    {{ normalize_null_values('cartoes_netpdv__padrao', 'int') }},
    {{ normalize_null_values('cartao_zigpay__padrao', 'int') }},
    cartao_netpdv__personalizado::float::int + cartao_zigpay__personalizado::float::int,
    {{ normalize_null_values('bobinas', 'int') }},
    {{ normalize_null_values('cordao_pdvmoderninha', 'int') }},
    {{ normalize_null_values('capa__smart', 'int') }},
    {{ normalize_null_values('power_bank', 'int') }},
    {{ normalize_null_values('extensao', 'int') }},
    responsavel_operacional,
    null,
    {{ normalize_null_values('quantidade_de_supervisores', 'int') }},
    {{ normalize_null_values('quantidade_de_consultores', 'int') }},
    null,
    id_ou_codigo_place
from {{ ref('opr_int__planejamento') }}
*/

select
    case
        when lista like 'receptora%' then null
        else split_part(lista, '.', 2) || ' ' || split_part(lista, '.', 3)
    end as semana,
    'SP' as polo,
    '2022' as ano,
    case
        when lista like 'receptora%' then null
        else split_part(lista, '.', 1)
    end as mes,
    1 as quantidade,
    upper(case tipo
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
    end) as tipo,
    {{ normalize_null_values('organizadoracliente', '') }} as nome_do_responsavel,
    {{ normalize_null_values('executivo', '') }} as comercial,
    {{ normalize_null_values('organizadoracliente', '') }} as organizadora_cliente,
    initcap(task_name) as evento,
    case tipo_produto
        when '0' then 'NET'
        when '1' then 'ZIG'
        else null
    end as tipo_produto,
    {{ normalize_null_values('tamanho_do_evento', '') }} as tamanho,
    case sla
        when '0' then 'Dentro'
        when '1' then 'Fora'
        else null
    end as sla,
    upper(case solucao
        when '0' then 'Cashless'
        when '1' then 'Ficha'
        when '2' then 'Misto'
        else null
    end) as solucao,
    (timestamp 'epoch' + left(data_do_evento, 10)::int * interval '1 second')::date as data_do_evento,
    null::date as data_fim_do_evento,
    (timestamp 'epoch' + left(data_prevista_de_retorno, 10)::int * interval '1 second')::date as data_prevista_de_retorno,
    {{ normalize_null_values('local_do_evento', '') }},
    null::date as data_envio_pse,
    null as horario_entrega_pse,
    status,
    {{ normalize_null_values('smart_getnet_n910', 'int') }},
    {{ normalize_null_values('smart_pag_a930', 'int') }},
    {{ normalize_null_values('smart_safra_a910', 'int') }},
    pdv_motorola::float::int + pdv_p2_mini::float::int + pdv_sony::float::int as pdv,
    {{ normalize_null_values('positivo_l200', 'int') }},
    {{ normalize_null_values('moderninha_a50', 'int') }},
    {{ normalize_null_values('totem', 'int') }},
    null::int,
    {{ normalize_null_values('carregadores_v8', 'int') }},
    {{ normalize_null_values('cartoes_netpdv__padrao', 'int') }},
    {{ normalize_null_values('cartao_zigpay__padrao', 'int') }},
    cartao_netpdv__personalizado::float::int + cartao_zigpay__personalizado::float::int,
    {{ normalize_null_values('bobinas', 'int') }},
    {{ normalize_null_values('cordao_pdvmoderninha', 'int') }},
    {{ normalize_null_values('capa__smart', 'int') }},
    {{ normalize_null_values('power_bank', 'int') }},
    {{ normalize_null_values('extensao', 'int') }},
    {{ normalize_null_values('responsavel_operacional', '') }},
    null,
    {{ normalize_null_values('quantidade_de_supervisores', 'int') }},
    {{ normalize_null_values('quantidade_de_consultores', 'int') }},
    null,
    id_ou_codigo_place
from {{ ref('opr_dev__planejamento_pivot') }}
where projeto = 'POLO SP'