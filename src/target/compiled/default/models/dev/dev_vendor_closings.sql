

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from spectrum.lnd_zig_vendor_closings

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , createdby
    , eventid
    , vendorid
    , totalsoldvalue
    , fixedfee
    , generalpercentagefee
    , paydate
    , generalfeevalue
    , otherproductsfeevalue
    , vendorvaluetoreceive
    , barids
    , totaltipvalue
    , dms_timestamp
    , op
from cte_table
where rnk = 1