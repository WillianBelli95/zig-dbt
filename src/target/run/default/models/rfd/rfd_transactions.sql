

  create  table
    "lakehouse_prd"."rfd"."rfd_transactions__dbt_tmp"
    
    
  as (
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
from "lakehouse_prd"."spectrum"."trd_transactions"
  );