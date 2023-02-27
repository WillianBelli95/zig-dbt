{{
	config(
		tags=["hourly"]
	)
}}

select 
	rfd_organizations.id as client_id,
	rfd_places.id as place_id,
	rfd_organizations.countryid as country_id,
	rfd_countries."name" as country_name,
	rfd_countries.currency as country_currence,
	'Produto Z' as "system",
	rfd_organizations."name" as client_name,
	rfd_places."name"  as place_name,
	case when rfd_place_configs.ishouse then 'Casa' else 'Evento' end as place_type,
	upper(trim(case
		when split_part(rfd_zig_locations."name", '-', 1) ilike '%Ribeirão%Preto%' then 'RAO'
	 	else split_part(rfd_zig_locations."name", '-', 2)
	end)) as polo,
	rfd_places.createdat as dt_insert_db_createdat,
	min(rfd_events.beginat) as transaction_min
from {{ref('rfd_organizations')}}  
join {{ref('rfd_places')}}  on rfd_organizations.id = rfd_places.organizationid 
left join {{ref('rfd_events')}}  on rfd_events.placeid = rfd_places.id
join {{ref('rfd_place_configs')}}  on rfd_places.id = rfd_place_configs.placeid 
join {{ref('rfd_countries')}}  on rfd_organizations.countryid  = rfd_countries.id
join {{ref('rfd_zig_locations')}} on rfd_places.ziglocationid = rfd_zig_locations.id
where 1=1
	and not rfd_organizations.istest
	and not rfd_organizations.isdeleted
	and not rfd_places.isdeleted
group by 1,2,3,4,5,6,7,8,9,10,11

union all

select 
	fin_net_contratos.codcliente::text as client_id,
	fin_net_contratos.codevento::text  as place_id,
	'',
	fin_net_contratos.paisevento as country_name,
	'',
	'Produto N' as systems,
	fin_net_contratos.cliente as client_name,
	fin_net_contratos.evento as place_name,
	fin_net_contratos.tipoevento as event_type,
	upper(trim(coalesce(fin_net_contratos.polo, fin_net_contratos.ufevento))) as polo,
	fin_net_contratos.iniciocontrato as dt_insert_db_createdat,	
	min(rfd_transacao.data_realizacao) as  transaction_min
from 
		{{ref('fin_net_contratos')}}
left join
		{{ref('rfd_transacao')}}
on
		fin_net_contratos.codevento  = rfd_transacao.codigoevento 
group by 
		1,2,3,4,5,6,7,8,9,10,11