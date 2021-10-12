
      

  create  table
    "lakehouse_prd"."rfd"."rfd_reserves"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_reserves"

    

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdby
    , "name"
    , "date"
    , eventid
    , placeid
    , estimatedpeoplecount
    , minimumconsumptionvalue
    , authorid
    , obs
    , reservevalue
    , createdat
    , expiresat
    , reservetemplateid
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  