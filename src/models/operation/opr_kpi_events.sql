{{
	config(
		tags=["daily"]
	)
}}

with z_events as (
	select
		case
			when trim(split_part(zigoffice,'-',1)) ilike '%ribeirão%preto%' then 'RAO'
			when zigoffice ilike '%polo%remoto%' then 'PLR'
			when zigoffice ilike 'Europa' then 'EUR' 
		else trim(split_part(zigoffice,'-',2)) end as polo
		,rfd_organizations.id as organization_id
		,rfd_organizations.name as organization_name
		,rfd_places.id as place_id
		,rfd_places.name as place_name
		,rfd_events.id as event_id
		,rfd_events.name as event_name
		,(rfd_events.beginat - interval '3 hours')::date as beginat
		,'PRODUTO Z' as system_origin
		,coalesce((select 1 from {{ref('rfd_transactions')}} where rfd_transactions.eventid = rfd_events.id and "source" in ('cashless', 'zigQrcode') limit 1) = 1, false) is_cashless -- true
		,coalesce((select 1 from {{ref('rfd_transactions')}} where rfd_transactions.eventid = rfd_events.id and "source" = 'ficha' limit 1) = 1, false) is_ficha -- true
	from {{ref('rfd_organizations')}}
	join {{ref('rfd_places')}} on rfd_organizations.id = rfd_places.organizationid
	join {{ref('rfd_place_configs')}} on rfd_places.id = rfd_place_configs.placeid
	join {{ref('rfd_events')}} on rfd_events.placeid = rfd_places.id
	join {{ref('rfd_zig_locations')}} on rfd_places.ziglocationid = rfd_zig_locations.id
	join {{ref('rfd_countries')}} on rfd_organizations.countryid = rfd_countries.id
	where 1=1
		and not rfd_organizations.istest
		and not rfd_organizations.isdeleted
		and not rfd_place_configs.ishouse
		and not rfd_places.isdeleted
		and not rfd_events.isdeleted
		and rfd_events.transactionscount > 0
		and rfd_events.beginat >= '2022-01-01'::date + interval '3 hours'
		and upper(rfd_countries.name) in ('BRAZIL')
		and rfd_organizations.id not in ('df73bf55-50cf-48fe-8665-c2fc29acd810', '2c615500-3b67-4d46-bc06-9ee4ca520136', '6eac49c1-89ec-4b4e-a5f9-75fd2fdf8cd9'))
,transacoes_prep as (
	select
		codigoevento
		,md5(codigoevento || case when date_part('hour', rfd_transacao.data_realizacao) < 8 then rfd_transacao.data_realizacao::date - interval '1 days' else rfd_transacao.data_realizacao::date end::text) event_id
		,'Dia ' || case when date_part('hour', rfd_transacao.data_realizacao) < 8 then rfd_transacao.data_realizacao::date - interval '1 days' else rfd_transacao.data_realizacao::date end::text as event_name
		,case when date_part('hour', rfd_transacao.data_realizacao) < 8 then rfd_transacao.data_realizacao::date - interval '1 days' else rfd_transacao.data_realizacao::date end beginat
		, max(case (operacao = 'Consumo Cashless') when true then 1 else 0 end) as is_cashless
		, max(case (operacao = 'Compra Ficha' or operacao = 'Compra Parcial Ficha') when true then 1 else 0 end) as is_ficha
	from {{ref('rfd_transacao')}}
	where beginat >= '2022-01-01'::date
	and tipo_operacao = 'Operacional'
	group by 1,2,3,4
)	
,n_events as (
	select
		ufevento as polo
		,codcliente::text as organization_id
		,cliente as organization_name
		,codevento::text as place_id
		,evento as place_name
		,transacoes_prep.event_id
		,transacoes_prep.event_name
		,transacoes_prep.beginat
		,'PRODUTO N' as system_origin
		,case when transacoes_prep.is_cashless = 1 then true else false end as is_cashless
		,case when transacoes_prep.is_ficha = 1 then true else false end as is_ficha
	from {{ref('fin_net_contratos')}}
	join transacoes_prep on fin_net_contratos.codevento = transacoes_prep.codigoevento
	where 1=1
		and upper(fin_net_contratos.tipoevento) in ('EVENTO', 'OUTROS', 'FESTIVAL', 'FEIRAS')
		and (transacoes_prep.is_cashless = 1 or transacoes_prep.is_ficha = 1)
		and ufevento not in ('OU')
)
,union_events as (
	select * from z_events
	union all
	select * from n_events
)
,total_events as (
	select
		trim(polo) as polo
		,organization_id
		,upper(organization_name) as organization_name
		,place_id
		,upper(place_name) as place_name
		,event_id
		,upper(event_name) as event_name
		,beginat
		,system_origin
		,case
			when is_cashless and not is_ficha then 'CASHLESS'
			when is_ficha and not is_cashless then 'FICHA'
			when is_cashless and is_ficha then 'CASHLESS + FICHA'
			else 'OUTROS'
		end as Tipo_Operacao
	from union_events
)
,seller_list as (
	select rfd_employees.id as employee_id
		, rfd_employees."name"
		, rfd_employees."role"
		, coalesce(rfd_employee_roles."permissions", rfd_employees."permissions") as "permissions"
	from {{ref('rfd_employees')}}
	left join {{ref('rfd_employee_roles')}} on rfd_employees."role" = rfd_employee_roles.id
)
,seller_count as (
	select rfd_transactions.eventid,
		case
			when seller_list."permissions" ilike '%deliveryproduct%' and seller_list."permissions" ilike '%sellproduct%' then 'barman'
			when seller_list."permissions" ilike '%sellproduct%' then 'waiter'
			when seller_list."role" ilike '%vipwaiter%' then 'both'
		end as "type",
		count(distinct seller_list.employee_id) as num_seller
	from seller_list
	join {{ref('rfd_transactions')}} on seller_list.employee_id = rfd_transactions.sellerid
	join {{ref('rfd_transaction_products')}} on rfd_transactions.id = rfd_transaction_products.transactionid
	where 1=1
		and rfd_transaction_products.barid is not null
	group by 1,2
)
,device_count as (
	select
		eventid
		,count(distinct deviceid) as qtd
	from {{ref('rfd_device_event_activities')}}
	group by 1
	union all
	select
		transacoes_prep.event_id
		,count(distinct rfd.rfd_transacao.terminal)
	from transacoes_prep
	join {{ref('rfd_transacao')}} on transacoes_prep.codigoevento = rfd_transacao.codigoevento 
	group by 1
)
,consumption_count as (
	select
		eventid
		,num_seller as "count"
	from seller_count
	where "type" in ('waiter', 'barman')
	union all
	select
		transacoes_prep.event_id
		,count(distinct rfd.rfd_transacao.operador)
	from transacoes_prep
	join {{ref('rfd_transacao')}} on transacoes_prep.codigoevento = rfd_transacao.codigoevento 
	where rfd_transacao.operacao in ('Compra Ficha', 'Consumo Cashless') and rfd.rfd_transacao.tipo_operacao = 'Operacional'
	group by 1--> barman // garçom
)
,cashier_count_z as (
	select
			eventid
			,count(distinct authorid)
		from {{ref('rfd_recharges')}}
		where type not in ('Bonus')
		group by 1-- pré pago
		union all
		select
			eventid
			,count(distinct employeeid)
		from {{ref('rfd_post_payments')}}
		where payments_method not in ('Bonus')
		group by 1-- pós pago
)
,cashier_sum_z as (
	select
		eventid
		,sum("count") as "count"
	from cashier_count_z
	group by 1
)
,tickets_count_z as (
	select
		eventid
		,count(distinct sellerid)
	from {{ref('rfd_transactions')}} where type = 'Entrance'
	group by 1
)
,cashier_count as (
select
		cashier_sum_z.eventid
		,cashier_sum_z."count" - tickets_count_z."count" as "count"
	from cashier_sum_z
	join tickets_count_z on cashier_sum_z.eventid = tickets_count_z.eventid
	union all
	select
		transacoes_prep.event_id
		,count(distinct rfd.rfd_transacao.operador)
	from transacoes_prep
	join {{ref('rfd_transacao')}} on transacoes_prep.codigoevento = rfd_transacao.codigoevento 
	where rfd_transacao.operacao in ('Recarga', 'Ativação + Recarga')
	group by 1
)	
,both_count as (
	select
		eventid
		,num_seller as "count"
	from seller_count
	where "type" = 'both'
	union all
	select
		transacoes_prep.event_id
		,0 as "count"
	from transacoes_prep
	join {{ref('rfd_transacao')}} on transacoes_prep.codigoevento = rfd_transacao.codigoevento
	where rfd_transacao.operacao in ('Compra Ficha', 'Consumo Cashless')
	group by 1
)
select
	total_events.*
	,coalesce(device_count.qtd, 0) as "Device_quantity"
	,case
		when device_count.qtd <= 50 then 'P'
	  when device_count.qtd between 51 and 200 then 'M'
	  when device_count.qtd between 201 and 600 then 'G'
	  when device_count.qtd >= 601 then 'MEGA'
	end "Tamanho_Evento"
	,coalesce(consumption_count."count", 0) as "Consumo"
	,coalesce(cashier_count."count", 0) as "Caixas"
	,coalesce(both_count."count", 0) as "Ambos"
	,date_part('month', total_events.beginat) as index_month
	,case date_part('month', total_events.beginat) when 1 then 'JANEIRO'
		when 2 then 'FEVEREIRO'
		when 3 then 'MARCO'
		when 4 then 'ABRIL'
		when 5 then 'MAIO'
		when 6 then 'JUNHO'
		when 7 then 'JULHO'
		when 8 then 'AGOSTO'
		when 9 then 'SETEMBRO'
		when 10 then 'OUTUBRO'
		when 11 then 'NOVEMBRO'
		when 12 then 'DEZEMBRO'
		end as mes 
from total_events
left join device_count on total_events.event_id = device_count.eventid
left join consumption_count on total_events.event_id = consumption_count.eventid
left join cashier_count on total_events.event_id = cashier_count.eventid
left join both_count on total_events.event_id = both_count.eventid