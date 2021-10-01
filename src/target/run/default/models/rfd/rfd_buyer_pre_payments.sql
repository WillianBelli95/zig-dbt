
      

  create  table
    "lakehouse_prd"."rfd"."rfd_buyer_pre_payments"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_buyer_pre_payments"

    

)
select transactionid
    , userid
    , rechargeid
    , "value"
    , transactiontype
    , "type"
    , eventid
    , placeid
    , id
    , case isrelativetotip when 'true' then true else false end as isrelativetotip
    , dms_timestamp
    , op
from cte_table
where rnk = 1
  );
  