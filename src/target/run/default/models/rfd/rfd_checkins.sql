
      

  create  table
    "lakehouse_prd"."rfd"."rfd_checkins"
    
    
  as (
    



with cte_table as (
    select *
        , md5(userid || placeid || eventid || firstinteraction::text) as id
        , row_number() over(partition by md5(userid || placeid || eventid || firstinteraction::text) order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_checkins"

    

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
    , op
from cte_table
where rnk = 1
  );
  