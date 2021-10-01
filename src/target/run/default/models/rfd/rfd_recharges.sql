
      

  create  table
    "lakehouse_prd"."rfd"."rfd_recharges__dbt_tmp"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_recharges"

    

)
SELECT id
    , offlineid
    , createdat
    , createdby
    , case isdeleted when 'true' then True else False end as isdeleted
    , bonustype
    , "date"
    , case isexpired when 'true' then True else False end as isexpired
    , expiresat
    , paymentmethod
    , reason
    , rechargescope
    , refundobs
    , placeid
    , eventid
    , case isrefunded when 'true' then True else False end as isrefunded
    , refundedat
    , refundedby
    , relativeto
    , totalvalue
    , transactionid
    , "type"
    , usedvalue
    , authorid
    , userid
    , validplaces
    , innovaroid
    , dms_timestamp
    , op
from cte_table
where rnk = 1
  );
  