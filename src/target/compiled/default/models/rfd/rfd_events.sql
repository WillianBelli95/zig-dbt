

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_events"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select "id"
	, "createdat"
	, "updatedat"
	, "createdby"
	, case "isdeleted" when 'true' then true else false end as "isdeleted"
	, "name"
	, "placeid"
	--, "imageid"
	, "status"
	, "beginat"
	, "endat"
	, "transactionscount"
	, "financialclosing" as "financialclosingid"
	--, "config"
	, "offlinekey"
	, "description"
	--, "cover"
	--, "location"
	, case "isclosing" when 'true' then true else false end as "isclosing"
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1