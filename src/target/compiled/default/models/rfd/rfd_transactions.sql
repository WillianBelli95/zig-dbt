

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_transactions"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
	, offlineId
	, createdBy
	, createdAt
	, updatedAt
	, case isDeleted when 'true' then true else false end as isDeleted
	, tip
	, placeId
	, eventId
	, "date"
	, sellerId
	, sellerDevice
	, obs
	, case isRefunded when 'true' then true else false end as isRefunded
	, refundedBy
	, refundObs
	, refundedAt
	, numbering
	, relativeRefundedTransaction
	, "type"
	, groupId
	, lastTransferId
	, case fromGrabAndGo when 'true' then true else false end as fromGrabAndGo
	, "source"
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1