
      

  create  table
    "lakehouse_prd"."rfd"."rfd_financial_adjusts"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_financial_adjusts"

    

)
select id
	, case isdeleted when 'true' then true else false end as isdeleted
	, createdat
	, createdby
	, eventid
	, placeid
	, "date"
	, financialclosingvalueid
	, value
	, obs
	, category
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  