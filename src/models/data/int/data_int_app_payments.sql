    {{
	config(
		materialized="incremental",
        unique_key="dbt_id"

	)
}}
   with cte_table as (


   select rfd_buyer_payments.srcid
        ,rfd_buyer_payments.userid
        ,rfd_buyer_payments.type
        ,rfd_buyer_payments.transactiontype
        ,rfd_buyer_payments.paymenttype
        ,rfd_buyer_payments.eventid
        ,rfd_buyer_payments.placeid
        ,(rfd_events.beginat - interval '3 hours')::date as date
        ,sum(rfd_buyer_payments.value)/100::float as value
        
    from  {{ref('rfd_buyer_payments')}}  
            join {{ref('rfd_events')}}  on rfd_events.id = rfd_buyer_payments.eventid
    where  rfd_buyer_payments.paymenttype = 'FromApp'
        and rfd_events.beginat::date >= '2020-11-01'
        and isrefunded is false
        and paid is true
        and paidbyapp is true
        group by 1,2,3,4,5,6,7,8
   )


   select *
        ,md5(srcid || date ) as dbt_id
        from cte_table
