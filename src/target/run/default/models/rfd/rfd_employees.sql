
      

  create  table
    "lakehouse_prd"."rfd"."rfd_employees__dbt_tmp"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_employees"

    

)
select id
	, createdat
	, updatedat
	, createdby
	, case isdeleted when 'true' then true else false end as isdeleted
	, avatar
	, barid
	, "name"
	, organizationid
	--, password
	, "permissions"
	, "role"
	, signkey
	, username
	, placeids
	, entrancesblacklist
	, blockedbarids
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  