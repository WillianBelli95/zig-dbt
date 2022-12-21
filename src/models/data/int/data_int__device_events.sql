with device_events as (
    
select distinct
		(e."beginAt" - interval '3 hours')::date as begin_at,
		o.id as organization_id,
		o.name as organization_name,
		e."placeId" as place_id,
		p.name as place_name,
		e."id" as event_id,
		d.id as device_id,
		d.ip as device_ip,
		d.type,
		d.platform_brand as "brand",
		d.platform_model as "model",
		d."version",
		
		case
			when 
				pf."featureId"='hasFiscal' 
			then 
				'Sim' else 'Nao' 
			end as 
				"has_Fiscal",
		case 
			when 
				p."postPaidLimit" > 0 
			then 
				'Pos' else 'Pre' 
			end as 
				"payment_Config",
		case 
			rfd_place_configs.ishouse 
		when true then 
			'Sim' else 'Não' 
		end as 
			ishouse
from 
		rfd.rfd_device_event_activities dea
inner join 
		rfd.rfd_devices d 
on 
		d.id = dea."deviceId"
inner join 
		rfd.rfd_events e 
on 
		dea."eventId" = e.id
inner join 
		rfd.rfd_places p 
on 
		e."placeId" = p.id
inner join 
		rfd.rfd_place_configs 
on 
		rfd_place_configs.placeid = p.id
inner join 
		rfd.rfd_organizations o 
on 
		p."organizationId" = o.id
left join 
		(select "placeId", "featureId" 
		from rfd.rfd_place_feature_place 
		where "featureId"='hasFiscal') pf 
		on pf."placeId" = p.id
where
		1=1
		and d.type = 'android'
        and not o."istest"
		and not d."isold"
		
                        )
select * from device_events       