with cte_acquirer_trans as (
    select a.id
    , a.date
    , a.userid
    , a.eventid
    , a.nsu
    , a.approvalcode
    , a.authorizernsu
    , a.authorizationcode
    , a.acquirer
    , a.brand
    , a.type
    , a.method
    , a.amount
    from {{ref('rfd_acquirer_transactions')}} as a
    join {{ref('rfd_card_machine_transactions')}} on rfd_card_machine_transactions.acquirer_internalid = a.id
    where to_char(a.date - interval '3 hours','YYYY-MM-DD')::date  >= date_trunc('month',current_date - interval '1 months')
        and to_char(a.date - interval '3 hours','YYYY-MM-DD')::date < current_date
        and a.amount is not null
        and a.amount > 0
        and rfd_card_machine_transactions.isclientec = False
)
, cte_places as (
    select rfd_organizations."name" as organization_name
        , rfd_places."name" as place_name
        , case
            when rfd_place_configs."ishouse" = 1 then 'casa'
            else 'evento'
          end as casa_evento
        , rfd_events.id as eventid
    from {{ref('rfd_organizations')}}
    join {{ref('rfd_places')}} on rfd_organizations.id = rfd_places.organizationid
    join {{ref('rfd_events')}} on rfd_places.id = rfd_events.placeid
    join {{ref('rfd_place_configs')}} on rfd_place_configs.placeid = rfd_places.id
    where not rfd_organizations.istest
        and not rfd_organizations.isdeleted
        and not rfd_places.isdeleted
)
, cte_terminals as (
    select distinct rfd_card_machine_transactions.acquirer_internalid
        , rfd_devices.id as device_id
        , rfd_devices.fingerprint
    from cte_acquirer_trans
    left join {{ref('rfd_card_machine_transactions')}} on cte_acquirer_trans.id = rfd_card_machine_transactions.acquirer_internalid
    left join {{ref('rfd_devices')}} on rfd_devices.id = rfd_card_machine_transactions.deviceid
)
select
    case
        when ca.transacaoadquirente = '' then (ca.codigoautorizacao || ca.nsu)
        else ca.transacaoadquirente 
    end as unique_id,
    to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date  as data,
    ca.nome as user_name,
    cn.cliente as organization_name,
    ca.evento as place_name,
    case
        when cn.tipoevento in ('Casa Fixa', 'Escola', 'Restaurante', 'Bar') then 'casa'
        else 'evento'
    end as casa_evento,
    lower(ca.adquirente) as adquirente,
    case
        when lower(ca.bandeiracartao) like '%elo%' then 'elo'
        when lower(ca.bandeiracartao) like '%master%' then 'mastercard'
        when lower(ca.bandeiracartao) like '%hiper%' then 'hipercard'
        when lower(ca.bandeiracartao) like '%amex%' then 'american express'
        when lower(ca.bandeiracartao) like '%visa%' then 'visa'
        when lower(ca.bandeiracartao) = 'brand' then 'não identificado'
        when lower(ca.bandeiracartao) = '' then 'não identificado'
        else lower(ca.bandeiracartao)
    end as card_brand,
    case
        when ca.formapagamento like '%DEBITO%' then 'debit'
        when ca.formapagamento like '%CREDITO%' then 'credit'
        else lower(ca.formapagamento) 
    end as payment_type,
    ca.terminal as terminal,
    case
        when ca.terminal = '' then 'online'
        else 'mundo_fisico'
    end fisico_online,
    case 
        when ca.valor::float > 0 then 'NetPDV'
        else ''
    end as zig_net,
    sum(ca.valor)::float8 as value
from {{ref('fin_net_conferencia_adquirencia')}} ca
inner join {{ref('fin_net_contratos')}} cn on cn.codevento = ca.codigoevento
where to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date  >= date_trunc('month', current_date - interval '1 months')
    and to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date < current_date
    and ca.valor is not null
    and cn.tipoadquirencia not in ('Sem adquirencia','Adquirencia separada','Adquirência do Cliente')
    and cn.paisevento = 'Brasil'
    and ca.valor > 0
    group by 1,2,3,4,5,6,7,8,9,10,11,12
union all
select case 
        when a.acquirer = 'pagseguro' then (a.nsu)::text
        when a.acquirer in ('auttar','stone')  then (a.approvalCode || a.authorizerNsu)::text
        else a.authorizationCode || a.nsu
    end as unique_id,
    to_char(a.date - interval '3 hours','YYYY-MM-DD')::date as data,
    u.name as user_name,
    p.organization_name,
    p.place_name,
    p.casa_evento,
    lower(a.acquirer) as adquirente,
    case
        when lower(a.brand) like '%elo%' then 'elo'
        when lower(a.brand) like '%master%' then 'mastercard'
        when lower(a.brand) like '%hiper%' then 'hipercard'
        when lower(a.brand) like '%amex%' then 'american express'
        when lower(a.brand) like '%visa%' then 'visa'
        when lower(a.brand) = '' then 'não identificado'
        else lower(lower(a.brand))
    end as card_brand,
    case
        when a.type = 2 then 'debit'
        when a.type = 11 then 'credit'
        when a.type = 1 then 'não identificado'
        when a.type = 30 then 'não identificado'
        when a.method is not null then lower(a.method)
    end as payment_type,
    t.fingerprint as terminal,
    case
        when t.device_id is null then 'online'
        else 'mundo_fisico'
    end as fisico_online,
    case 
        when a.amount::float > 0 then 'ZigPay'
        else ''
    end as zig_net,
    sum(a.amount)::float8 / 100 as value
from cte_acquirer_trans as a
join {{ref('rfd_users')}} as u on a.userid = u.id
left join cte_places as p on a.eventid = p.eventid
left join cte_terminals as t on a.id = t.acquirer_internalid
group by 1,2,3,4,5,6,7,8,9,10,11,12
order by 2