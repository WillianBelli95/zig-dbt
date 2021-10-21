
      

  create  table
    "lakehouse_prd"."rfd"."rfd_credit_authorizations"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_credit_authorizations"

    

)
select id
    , createdat
    , updatedat
    , case isdeleted when 'true' then true else false end as isdeleted
    , case captured when 'true' then true else false end as captured
    , captureddate
    , cardid
    , "date"
    , fail
    , offlineid
    , placeid
    , acquirertransactionid
    , "value"
    , usedvalue
    , userid
    , zigid
    , eventid
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  