with cte_table_inicial as (SELECT    rfd_buyer_pre_payments.transactionid as transactionid,
              		    rfd_buyer_pre_payments.value,
                    	rfd_organizations.id as organizationid,
                    	rfd_organizations."name"  as organizationame,
                    	rfd_places.name as place_name,
                    	(rfd_transactions.date - interval '3 hours')::date as data,
                    	rfd_users.name as users,
                    	rfd_users.cpf as cpf,
                    	rfd_users.phone as phone,
                    	rfd_places.id as placeid,
                        rfd_users.id as userid
             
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
                    	rfd_places.id as placeid,
                        rfd_users.id as userid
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
)

 , result_final as 
        (select 
            sum(value) as value, 
            userid,
            users,
            cpf,
            phone,
            transactionid,
            data,
            placeid
            from cte_table_inicial
            
            where 1=1

            group by 2,3,4,5,6,7,8
         )
         
         , cte_final as ( SELECT
            SUM(FLOOR(COALESCE(
                result_final.value *
                (rfd_transaction_products.value * rfd_transaction_products.count - rfd_transaction_products.discountvalue) /
                (SELECT sum(value) FROM {{ref('rfd_buyer_payments')}} where result_final.transactionid = rfd_buyer_payments.transactionid and result_final.placeid = rfd_buyer_payments.placeid AND NOT rfd_buyer_payments.isRelativeToTip)
            , 0))::float)/100 as bonusValue,
            rfd_transaction_products.count as quantidade,
            userid,
            users,
            cpf,
            phone, 
            rfd_products.name as produto,
            result_final.transactionid as transacaoid,
            rfd_products.id as produtoid,
            result_final.placeid,
            data
            
            
        FROM result_final
        INNER JOIN {{ref('rfd_transaction_products')}} ON rfd_transaction_products.transactionid = result_final.transactionid
        INNER JOIN {{ref('rfd_products')}} ON rfd_transaction_products.productId = rfd_products.id
      
        
        where 1=1
	

        GROUP BY 2,3,4,5,6,7,8,9,10,11
        order by data asc 
         )

             , cte_analise as (select 
 		cpf,
 		count(distinct produtoid) as qtd
 		
 		from cte_final
 		
 		group by cpf
 		
 		)
   
   select cte_final.*, 
            cte_analise.qtd
 		
     from cte_final
     join cte_analise on cte_analise.cpf = cte_final.cpf 