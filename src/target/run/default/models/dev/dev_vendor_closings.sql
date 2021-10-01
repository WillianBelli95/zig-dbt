
      

  create  table
    "lakehouse_prd"."dev"."dev_vendor_closings"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from spectrum.lnd_zig_vendor_closings

    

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
  );
  