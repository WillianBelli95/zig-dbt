

  create  table
    "lakehouse_prd"."dev"."dev_fct_tips__dbt_tmp"
    
    
  as (
    with cte_events as (
	select rfd.rfd_events."id" as eventid
		, rfd.rfd_events."beginat" - interval '3 hours' as beginat
	from rfd.rfd_places
	join rfd.rfd_events on rfd_places."id" = rfd_events."placeid"
	where rfd_places.organizationid in (
		'46ec43b2-f955-453e-840d-02e68e40a9c2' --FDNM Participações aka Quintal
	)
		and rfd.rfd_events."beginat" - interval '3 hours' >= date_trunc('month', current_date)
	group by 1,2
)
, cte_tips as (
	select "transactionid"
		, sum(case when isrelativetotip then "value" else 0 end) as tips
	from cte_events
	join rfd.rfd_buyer_payments on cte_events."eventid" = rfd_buyer_payments."eventid"
	group by 1
)
, cte_transactions as (
	select rfd_transactions."id" 
	, rfd_transactions."createdby"
	, rfd_transactions."createdat" - interval '3 hours' as createdat
	, rfd_transactions."sellerid"
	, rfd_transactions."placeid" 
	, rfd_transactions."eventid"
	, cte_events."beginat"
	, rfd_transactions."type"
	, rfd_transactions."relativerefundedtransaction"
	, sum(coalesce(cte_tips."tips", 0)) as total_tips_value
	from cte_events
	join rfd.rfd_transactions on cte_events."eventid" = rfd_transactions."eventid"
	left join cte_tips on rfd_transactions."id" = cte_tips."transactionid"
	group by 1,2,3,4,5,6,7,8,9
)
, cte_final_table as (
	select cte_transactions.*
		, rfd_transaction_products."productId"
		, rfd_transaction_products."promotionId"
		, sum(rfd_transaction_products."count") as total_product_count
		, sum(case when rfd_transaction_products."promotionId" is not null then rfd_transaction_products."value" else 0 end) total_promotional_product_value
		, sum(case when rfd_transaction_products."promotionId" is null then rfd_transaction_products."value" else 0 end) total_non_promotional_product_value
		, sum(rfd_transaction_products."discountvalue") as total_discount_value
		, row_number() over(partition by cte_transactions."id" order by rfd_transaction_products."promotionId" desc) as rnk
	from cte_transactions
	join rfd.rfd_transaction_products on cte_transactions."id" = rfd_transaction_products."transactionId"
	group by 1,2,3,4,5,6,7,8,9,10,11,12
)
select "sellerid"
	, "placeid"
	, "eventid"
	, "beginat"
	, "promotionId"
	, count(distinct "id") as total_unique_transaction_count
	, sum(case "rnk" when 1 then "total_tips_value" else 0 end) as total_tips_value
	, sum("total_product_count") as total_product_count
	, sum("total_promotional_product_value") as total_promotional_product_value
	, sum("total_non_promotional_product_value") as total_non_promotional_product_value
	, sum("total_discount_value") as total_discount_value
from cte_final_table
group by 1,2,3,4,5
  );