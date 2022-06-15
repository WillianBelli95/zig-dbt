{{
    config(
        enabled=true,
        materialized='table',
		tags=["daily"]
    )
}}

select users.sk_pbi_users, users.userid
	, client_struct.sk_pbi_organizations, client_struct.organizationid
	, client_struct.sk_pbi_places, client_struct.placeid
	, client_struct.sk_pbi_events, client_struct.eventid
	, client_struct.beginat
	, buyer_payments.transactiontype
	, case
		when buyer_payments.paidbyapp = true then 'App'
		when credit_authorizations.id is not null then 'App'
		else coalesce(recharges.paymentmethod, post_payments.payments_method, 'Outros') end as paymentmethod
	, case
		when buyer_payments.transactiontype = 'Tip' or buyer_payments.isrelativetotip then true
		else false end as isrelativetotip
	, sum(case buyer_payments.paid when true then buyer_payments.value::float/100::float else 0 end) as "paid_value"
	, sum(case buyer_payments.paid when false then buyer_payments.value::float/100::float else 0 end) as "not_paid_value"
from {{ref('cte_client_struct')}} client_struct
join {{ref('rfd_buyer_payments')}} buyer_payments on buyer_payments.eventid = client_struct.eventid
join {{ref('dim_users')}} users on users.userid = buyer_payments.userid
left join {{ref('rfd_recharges')}} recharges on buyer_payments.srcid = recharges.id
left join {{ref('rfd_post_payments')}} post_payments on buyer_payments.srcid = post_payments.id
left join {{ref('rfd_credit_authorizations')}} credit_authorizations on buyer_payments.srcid = credit_authorizations.id
where not buyer_payments.isrefunded
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
