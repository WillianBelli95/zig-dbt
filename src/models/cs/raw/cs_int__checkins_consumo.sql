with cte_checkins as (select   
		rfd_checkins.id as checkin_id
		,rfd_users.id as user_id 
        ,rfd_users.name as user_name
        ,cpf
        ,phone
        ,(rfd_checkins.firstinteraction - interval '3 hours') as firstinteraction
        ,(rfd_checkins.checkouttime - interval '3 hours') as checkouttime
        ,rfd.rfd_checkins.eventid as eventid
        ,rfd_checkins.placeid as place_id
        ,rfd_places.organizationid as organizationid
        ,rfd_places.name as place_name


        
        from {{ref('rfd_checkins')}}  
        join {{ref('rfd_users')}} on rfd_checkins.userid = rfd_users.id 
        join {{ref('rfd_places')}} on rfd_places.id = rfd_checkins.placeid
        
     
        
        )
        
       , cte_consumption as (select eventid,
							userid,
							(sum(VALUE)::float)/100 as total_value
							
                                from {{ref('rfd_buyer_payments')}}
                    where not rfd_buyer_payments.isrefunded and rfd_buyer_payments.paid

                    group by 1,2
)

select place_name
,cte_checkins.place_id
,cte_checkins.organizationid
,cte_checkins.user_id
,cte_checkins.checkin_id
 ,cte_checkins.user_name
 ,cte_checkins.cpf
 ,cte_checkins.phone
 , (rfd_events.beginat - interval '3 hours')::date as beginat
 , firstinteraction
 , checkouttime
 , coalesce(cte_consumption.total_value, 0) as total_value
from cte_checkins
join {{ref('rfd_events')}} on cte_checkins.place_id = rfd_events.placeid 
and rfd_events.id = cte_checkins.eventid
left join cte_consumption on cte_checkins.eventid = cte_consumption.eventid and cte_checkins.user_id = cte_consumption.userid

order by beginat desc 