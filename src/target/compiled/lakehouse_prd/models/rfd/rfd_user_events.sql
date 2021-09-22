WITH cte_buyer_payments AS (
    SELECT eventId, userId
        , COALESCE(sum(CASE WHEN buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) paid
        , COALESCE(sum(CASE WHEN NOT buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) notPaid
    FROM "lakehouse_prd"."public"."rfd_buyer_payments" as buyer_payments
    WHERE buyer_payments."paymentType" <> 'Bonus'
        AND buyer_payments."paymentType" <> 'MinimumConsumption'
        AND buyer_payments."isRefunded" = 'false'
    GROUP BY buyer_payments.eventId
		, buyer_payments.userId
)
SELECT spectrum.trd_events.id AS "eventId"
	, spectrum.trd_events."placeId"
	, spectrum.trd_users.id AS "userId"
	, spectrum.trd_events."beginAt" AS "eventDate"
	, COALESCE(cte_buyer_payments.paid, 0) as paid
    , COALESCE(cte_buyer_payments.notPaid, 0) as notPaid
	, COALESCE((
		SELECT COALESCE(sum((spectrum.trd_recharges."totalValue" - spectrum.trd_recharges."usedValue")), (0)) AS "coalesce"
		FROM spectrum.trd_recharges
		WHERE (spectrum.trd_recharges.type = 'CreditViaPlace')
			AND (spectrum.trd_recharges."isDeleted" = 'false')
			AND (spectrum.trd_recharges."isRefunded" = 'false')
			AND (spectrum.trd_recharges."userId" = spectrum.trd_users.id)
			AND (spectrum.trd_recharges."placeId" = spectrum.trd_events."placeId")
		), 0
	) AS "notUsedRecharges"
	, c."firstInteraction" AS "CheckInTime"
	, COALESCE(c."checkoutTime", c."lastInteraction") AS "CheckOutTime"
FROM spectrum.trd_checkins c
JOIN spectrum.trd_events ON spectrum.trd_events.id = c."eventId"
JOIN spectrum.trd_users ON spectrum.trd_users.id = c."userId"
LEFT JOIN cte_buyer_payments ON cte_buyer_payments.eventId = spectrum.trd_events.id and cte_buyer_payments.userId = spectrum.trd_users.id