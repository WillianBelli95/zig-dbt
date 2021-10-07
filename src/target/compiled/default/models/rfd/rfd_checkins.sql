



with cte_table as (
    select *
        , md5(userid || placeid || eventid || firstinteraction::text) as id
        , row_number() over(partition by md5(userid || placeid || eventid || firstinteraction::text) order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_checkins"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select md5(userid || placeid || eventid || firstinteraction::text) as id
    , userid
    , placeid
    , eventid
    , firstinteraction
    , firstinteractionby
    , lastinteraction
    , lastinteractionby
    , checkouttime
    , checkoutby
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1