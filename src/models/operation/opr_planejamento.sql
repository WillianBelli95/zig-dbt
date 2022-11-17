{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='id'
    )
}}

select
    id,
    task_name as evento,
    status,
    dt_criacao,
    dt_atualizacao,
    projeto as mes,
    lista as mes_semana,
    case tipo_produto
        when '0' then 'Produto N'
        when '1' then 'Produto Z'
    end as tipo_produto,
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
    end as executivo,
    case responsavel_operacional
        when '0' then 'Eric Moraes'
        when '1' then 'Vinicius Souza'
        when '2' then 'Iago Castro'
        when '3' then 'Karine Mendes'
        when '4' then 'Daniele Ramos'
        when '5' then 'Leticia Barbosa'
        when '6' then 'Bruna Lino'
        when '7' then 'Fernando Martins'
        when '8' then 'Filipe Cavalcante'
        when '9' then 'Guto Santos'
        when '10' then 'Gabriela Alencar'
        when '11' then 'Leonardo Reis'
        when '12' then 'Luis Pio'
        when '13' then 'Marcio Bramé'
        when '14' then 'Ruan Carlos'
        when '15' then 'Vitor Borba'
        when '16' then 'Welinton Carmelo'
    end as responsavel_operacional,
    contato_do_cliente as contato_cliente,
    organizadoracliente as organizadora_cliente,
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
    end as tipo,
    id_ou_codigo_place as placeid,
    local_do_evento,
    case sla
        when '0' then 'DENTRO'
        when '1' then 'FORA'
    end as sla,
    case solucao
        when '0' then 'Cashless'
        when '1' then 'Ficha'
        when '2' then 'Misto'
    end as solucao,
    case tamanho_do_evento
        when '0' then 'P'
        when '1' then 'M'
        when '2' then 'G'
        when '3' then 'MEGA'
    end as tamanho,
    timestamp 'epoch' + left(data_do_evento, 10)::int * interval '1 second' as data_do_evento,
    timestamp 'epoch' + left(data_limite_para_expedicao, 10)::int * interval '1 second' as data_limite_para_expedicao,
    timestamp 'epoch' + left(data_prevista_de_retorno, 10)::int * interval '1 second' as data_prevista_de_retorno,
    case site_de_precarga
        when '0' then true
        when '1' then false
        else false
    end as site_precarga,
    quantidade_de_consultores::int as qtd_consultores,
    quantidade_de_supervisores::int as qtd_supervisores,
    positivo_l200::int as qtdpositivo_l200,
    pdv_motorola::int as qtd_pdv_motorola,
    totem::int as qtd_totem,
    pontos_de_tomada::int as qtd_tomada,
    smart_pag_p2::int as qtd_smart_pag_p2,
    carregadores_tipo_c::int as qtd_carregadores_tipo_c,
    suporte_porta_copo::int as qtd_suporte_porta_copo
from {{ref('opr_int__planejamento')}}