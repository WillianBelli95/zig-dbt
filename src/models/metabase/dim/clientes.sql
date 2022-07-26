select 
     rfd_organizations.id as client_id,
     rfd_places.id as event_id,
     rfd_organizations.countryid,
     rfd_countries."name" as country_name,
     rfd_countries.currency as country_currence,
     'Produto Z' as systems,
     rfd_organizations."name" as client_name,
     rfd_places."name"  as event_name,
     case when rfd_place_configs.ishouse then 'Casa' else 'Evento' end as event_type,
     rfd_places.createdat as dt_insert_db_createdat,
     min(rfd_events.beginat) as transaction_min
from {{ref('rfd_organizations')}}  
join {{ref('rfd_places')}}  on rfd_organizations.id = rfd_places.organizationid 
join {{ref('rfd_events')}}  on rfd_events.placeid = rfd_places.id
join {{ref('rfd_place_configs')}}  on rfd_places.id = rfd_place_configs.placeid 
join {{ref('rfd_countries')}}  on rfd_organizations.countryid  = rfd_countries.id
group by 1,2,3,4,5,6,7,8,9,10 

union all

select 
		fin_net_contratos.codcliente::text as client_id,
		fin_net_contratos.codevento::text  as event_id,
		'',
		fin_net_contratos.paisevento as country_name,
		'',
		'Produto N' as systems,
		fin_net_contratos.cliente as client_name,
		fin_net_contratos.evento as event_name,
		fin_net_contratos.tipoevento as event_type,
		fin_net_contratos.iniciocontrato as dt_insert_db_createdat,	
		min(rfd_transacao.data_realizacao) as  transaction_min
from 
		{{ref('fin_net_contratos')}}
join
		{{ref('rfd_transacao')}}
on
		fin_net_contratos.codevento  = rfd_transacao.codigoevento 
group by 
		1,2,3,4,5,6,7,8,9,10