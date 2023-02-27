{{
    config(
            materialized="incremental",
            unique_key="dbt_id"

    )

}}

WITH cte_buyer_payments AS (
    SELECT 
          eventId 
        , userId
        , COALESCE(sum(CASE WHEN buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) paid
        , COALESCE(sum(CASE WHEN NOT buyer_payments.paid THEN buyer_payments.value ELSE 0 END), 0) notPaid
        , max(dms_timestamp) as dms_timestamp
    FROM {{ref('rfd_buyer_payments')}} as buyer_payments
    {%if is_incremental()%}
    JOIN (
            select 
                      eventid 
                    , userid
            from
                    {{ref('rfd_buyer_payments')}}
            where
                    dms_timestamp >= (select max(dms_timestamp) from {{this}})
            group by
                      eventid 
                    , userid

    ) as tmp on buyer_payments.userId = tmp.userId and buyer_payments.eventid = tmp.eventId 

    {%endif%}
    WHERE buyer_payments."paymentType" <> 'Bonus'
        AND buyer_payments."paymentType" <> 'MinimumConsumption'
        AND not buyer_payments."isRefunded"

    GROUP BY buyer_payments.eventId
		, buyer_payments.userId
)
SELECT
      md5(users.id || events.id) AS dbt_id
    , events.id AS "eventId"
	, events."placeId"
	, users.id AS "userId"
	, events."beginAt" AS "eventDate"
	, COALESCE(cte_buyer_payments.paid, 0) as paid
    , COALESCE(cte_buyer_payments.notPaid, 0) as notPaid
	, COALESCE((
		SELECT COALESCE(sum((recharges."totalValue" - recharges."usedValue")), (0)) AS "coalesce"
		FROM {{ref('rfd_recharges')}} as recharges
		WHERE (recharges.type = 'CreditViaPlace')
			AND (not recharges."isDeleted")
			AND (not recharges."isRefunded")
			AND (recharges."userId" = users.id)
			AND (recharges."placeId" = events."placeId")
		), 0
	) AS "notUsedRecharges"
	, c."firstInteraction" AS "CheckInTime"
	, COALESCE(c."checkoutTime", c."lastInteraction") AS "CheckOutTime"
    , COALESCE(dms_timestamp, '1900-01-01'::datetime) AS dms_timestamp
FROM {{ref('rfd_checkins')}} c
JOIN {{ref('rfd_events')}} as events ON events.id = c."eventId"
JOIN {{ref('rfd_users')}} as users ON users.id = c."userId"
LEFT JOIN cte_buyer_payments ON cte_buyer_payments.eventId = events.id and cte_buyer_payments.userId = users.id
WHERE 1 = 1 
{%if is_incremental()%}
and c.dms_timestamp >= (select max(dms_timestamp) from {{this}})
{%endif%}
