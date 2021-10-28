
      

  create  table
    "lakehouse_prd"."rfd"."rfd_buyers"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by zigid order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_buyers"

    

)
select zigid
    , userid
    , eventid
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  