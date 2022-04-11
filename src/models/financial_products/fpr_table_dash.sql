select
    case
        when ca.transacaoadquirente = '' then (ca.codigoautorizacao || ca.nsu)
        else ca.transacaoadquirente 
    end as unique_id,
    to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date  as data,
    ca.nome as user_name,
    cn.cliente as organization_name,
    ca.evento as place_name,
    lower(ca.adquirente) as adquirente,
    case
        when lower(ca.bandeiracartao) like '%elo%' then 'elo'
        when lower(ca.bandeiracartao) like '%master%' then 'mastercard'
        when lower(ca.bandeiracartao) like '%hiper%' then 'hipercard'
        when lower(ca.bandeiracartao) like '%amex%' then 'american express'
        when lower(ca.bandeiracartao) like '%visa%' then 'visa'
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
        when ca.valor::float > 0 then 'NetPDV'
        else ''
    end as zig_net,
    sum(ca.valor)::float8 as value
    from finance.fin_net_conferencia_adquirencia ca
    inner join finance.fin_net_contratos cn on cn.codevento = ca.codigoevento
    where to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date  > date_trunc('month', current_date - interval '1 months')
    and to_char(ca.datahorarealizacao, 'YYYY-MM-DD')::date < current_date
    and ca.valor is not null
    and cn.tipoadquirencia not in ('Sem adquirencia','Adquirencia separada','Adquirência do Cliente')
    and ca.valor > 0
    group by 1,2,3,4,5,6,7,8,9,10
    union all
    select
    case 
        when a.acquirer = 'pagseguro' then (a.nsu)::text
        when a.acquirer in ('auttar','stone')  then (a.approval_code || a.authorizer_nsu)::text
        else a.authorization_code || a.nsu
    end as unique_id,
    to_char(a.date - interval '3 hours','YYYY-MM-DD')::date as data,
    u.name as user_name,
    ro.name as organization_name,
    p.name as place_name,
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
    d.fingerprint as terminal,
    case 
        when a.amount::float > 0 then 'ZigPay'
        else ''
    end as zig_net,
    sum(a.amount)::float8 as value
from {{ref('rfd_acquirer_transactions')}} a
inner join {{ref('rfd_events')}} e on a.eventid = e.id
inner join {{ref('rfd_places')}} p on a.placeid = p.id
inner join {{ref('rfd_users')}} u on u.id = a.userid 
inner join {{ref('rfd_organizations')}} ro on p.organizationid = ro.id
inner join {{ref('rfd_card_machine_transactions')}} cmt on a.id = cmt.acquirer_internalid
inner join {{ref('rfd_devices')}} d on d.id = cmt.deviceid
where to_char(a.date - interval '3 hours','YYYY-MM-DD')::date  > (current_date - extract(day from current_date)) - extract(day from (current_date - extract(day from current_date)))
    and to_char(a.date - interval '3 hours','YYYY-MM-DD')::date < current_date
    and a.amount is not null
    and a.amount > 0
    and a.brand <> 'BRAND'
group by 1,2,3,4,5,6,7,8,9,10