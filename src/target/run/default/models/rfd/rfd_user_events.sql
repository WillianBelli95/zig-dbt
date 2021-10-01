

  create  table
    "lakehouse_prd"."rfd"."rfd_user_events__dbt_tmp"
    
    
  as (
    WITH cte_buyer_payments AS (
    SELECT eventId, userId
        , COALESCE(sum(CASE WHEN buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) paid
        , COALESCE(sum(CASE WHEN NOT buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) notPaid
    FROM "lakehouse_prd"."rfd"."rfd_buyer_payments" as buyer_payments
    WHERE buyer_payments."paymentType" <> 'Bonus'
        AND buyer_payments."paymentType" <> 'MinimumConsumption'
        AND not buyer_payments."isRefunded"
    GROUP BY buyer_payments.eventId
		, buyer_payments.userId
)
SELECT events.id AS "eventId"
	, events."placeId"
	, users.id AS "userId"
	, events."beginAt" AS "eventDate"
	, COALESCE(cte_buyer_payments.paid, 0) as paid
    , COALESCE(cte_buyer_payments.notPaid, 0) as notPaid
	, COALESCE((
		SELECT COALESCE(sum((recharges."totalValue" - recharges."usedValue")), (0)) AS "coalesce"
		FROM "lakehouse_prd"."rfd"."rfd_recharges" as recharges
		WHERE (recharges.type = 'CreditViaPlace')
			AND (not recharges."isDeleted")
			AND (not recharges."isRefunded")
			AND (recharges."userId" = users.id)
			AND (recharges."placeId" = events."placeId")
		), 0
	) AS "notUsedRecharges"
	, c."firstInteraction" AS "CheckInTime"
	, COALESCE(c."checkoutTime", c."lastInteraction") AS "CheckOutTime"
FROM "lakehouse_prd"."rfd"."rfd_checkins" c
JOIN "lakehouse_prd"."rfd"."rfd_events" as events ON events.id = c."eventId"
JOIN "lakehouse_prd"."rfd"."rfd_users" as users ON users.id = c."userId"
LEFT JOIN cte_buyer_payments ON cte_buyer_payments.eventId = events.id and cte_buyer_payments.userId = users.id
  );