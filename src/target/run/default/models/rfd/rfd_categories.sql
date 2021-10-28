
      

  create  table
    "lakehouse_prd"."rfd"."rfd_categories"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_categories"

    

)
select id
    , "name"
    , "description"
    , priority
    , imageid
    , parentid
    , organizationid
    , createdby
    , createdat
    , updatedat
    , case isdeleted when 'true' then true else false end isdeleted
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  