
      

  create  table
    "lakehouse_prd"."rfd"."rfd_transactions__dbt_tmp"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_transactions"

    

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
    , op
from cte_table
where rnk = 1
  );
  