

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_financial_closing_values"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
    , createdat
    , createdby
    , case isdeleted when 'true' then true else false end as isdeleted
    , financialclosingid
    , placeid
    , eventid
    , "value"
    , relativeto
    , paydate
    , financialclosingdate
    , originalpaydate
    , withdrew
    , doneafterevent
    , obs
    , billid
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1