
      

  create  table
    "lakehouse_prd"."rfd"."rfd_promotions"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_promotions"

    

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , authorid
    , userid
    , expiresat
    , case isexpired when 'true' then true else false end as isexpired
    , promotioninfoid
    , uses
    , reserveid
    , eventid
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  