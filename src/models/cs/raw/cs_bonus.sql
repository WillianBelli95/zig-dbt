SELECT    rfd_buyer_pre_payments.transactionid as transactionid,
              		    rfd_buyer_pre_payments.value,
                    	rfd_organizations.id as organizationid,
                    	rfd_organizations."name"  as organizationame,
                    	rfd_places.name as place_name,
                    	(rfd_transactions.date - interval '3 hours')::date as data,
                    	rfd_users.name as users,
                    	rfd_users.cpf as cpf,
                    	rfd_users.phone as phone,
                    	rfd_places.id as placeid
             
            	FROM {{ref('rfd_buyer_pre_payments')}} 
            INNER JOIN {{ref('rfd_transactions')}}  ON rfd_buyer_pre_payments.transactionid  = rfd_transactions.id 
            inner join {{ref('rfd_places')}}  on rfd_buyer_pre_payments.placeid = rfd_places.id 
            inner join {{ref('rfd_organizations')}} on rfd_organizations.id = rfd_places.organizationid  
            inner join {{ref('rfd_users')}} on rfd_users.id = rfd_buyer_pre_payments.userid 
              WHERE 
                
                 rfd_buyer_pre_payments."type" = 'Bonus' AND
                not rfd_transactions.isrefunded  AND
                NOT rfd_buyer_pre_payments.isrelativetotip  AND
                rfd_buyer_pre_payments.value > 0
                
                     group by 1,2,3,4,5,6,7,8,9,10
 
            union all
            
                     SELECT
                        rfd_buyer_post_payments.transactionid, 
              		    rfd_buyer_post_payments.value,
                    	rfd_organizations.id, 
                    	rfd_organizations.name,
                    	rfd_places.name,
                    	(rfd_transactions.date - interval '3 hours')::date as data,
                    	rfd_users.name as users,
                    	rfd_users.cpf as cpf,
                    	rfd_users.phone as phone,
                    	rfd_places.id as placeid
            FROM {{ref('rfd_buyer_post_payments')}}
            INNER JOIN {{ref('rfd_transactions')}}  ON rfd_buyer_post_payments.transactionid  = rfd_transactions.id 
            inner join {{ref('rfd_places')}}  on rfd_buyer_post_payments.placeid = rfd_places.id 
            inner join {{ref('rfd_organizations')}} on rfd_organizations.id = rfd_places.organizationid 
            inner join {{ref('rfd_users')}} on rfd_users.id = rfd_buyer_post_payments.userid
            
            WHERE 
               
                rfd_buyer_post_payments."isBonus"
                AND  rfd_buyer_post_payments."paid" 
                AND NOT rfd_transactions."isRefunded"
                AND NOT rfd_buyer_post_payments."isRelativeToTip"
                AND value > 0
                
                group by 1,2,3,4,5,6,7,8,9,10
        