
      

  create  table
    "lakehouse_prd"."rfd"."rfd_recharge_consumptions"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_recharge_consumptions"

    

)
select id
    , createdat
    , case isdeleted when 'true' then true else false end as isdeleted
    , "date"
    , employeeid
    , rechargeid
    , userid
    , placeid
    , eventid
    , "value"
    , case isfromotherevent when 'true' then true else false end as isfromotherevent
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  