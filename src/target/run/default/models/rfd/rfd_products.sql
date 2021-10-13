
      

  create  table
    "lakehouse_prd"."rfd"."rfd_products"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_products"

    

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , updatedat
    , createdby
    , "name"
    , imageid
    , "type"
    , minimumconsumptionvalue
    , case hasalcohol when 'true' then true else false end as hasalcohol
    , innovaroid
    , organizationid
    , categoryid
    , fiscalcode
    , kindid
    , fiscalncm
    , "description"
    , consumptionobligation
    , basicstorageunit
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  