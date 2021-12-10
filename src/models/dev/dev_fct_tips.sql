{{
    config(
        materialized='view'
    )
}}

with cte_organizations as (
	select '46ec43b2-f955-453e-840d-02e68e40a9c2' as organizationid
)
, cte_events as (
	select rfd_places.organizationid
		, rfd_places.id as placeid
		, rfd_events.id as eventid
		, (rfd_events.beginat - interval '3 hours')::date as beginat
	from {{ref('rfd_places')}}
	join {{ref('rfd_events')}} on rfd_places."id" = rfd_events."placeid"
	where rfd_places.organizationid = any (select organizationid from cte_organizations)
		and rfd_places."name" not ilike '%delivery%'
		--and rfd_events."beginat" >= current_date - interval '2 months'
	group by 1, 2, 3, 4
)
, cte_tips as (
	select transactionid
		, sum(case when isrelativetotip then value else 0 end)::float/100::float as total_tips
	from {{ref('rfd_buyer_payments')}}
	where placeid = any(select placeid from cte_events group by 1)
	group by 1
)
, cte_transactions as (
	select rfd_transactions."id" 																							--id do pedido
		, cte_events.beginat 																								--data de inicio da operacao
		, rfd_transactions.createdat - interval '3 hours' as createdat														--momento da inserção do registro do pedido no banco
		, rfd_transactions.eventid																							--id do dia de operação
		, rfd_transactions.placeid																							--id da casa
		, rfd_transactions."date" - interval '3 hours' as "date"															--momento da realização do pedido
		, rfd_transactions.sellerid																							--id do garçom / funcionário que atendeu o pedido
		, rfd_transactions."type"																							--tipo da transação
		, rfd_transaction_products.barid																					--id do bar que recebeu o pedido
		, rfd_transaction_products.productid																				--id do produto
		, rfd_transaction_products.promotionid																				--id da promocao
		, coalesce(cte_tips.total_tips, 0) as total_tips																	--total de gorjeta
		, sum(rfd_transaction_products."count") as total_products															--total de produtos
		, sum(rfd_transaction_products."count" * rfd_transaction_products."value")::float / 100::float as total_value		--valor total do produto
		, sum(rfd_transaction_products.discountvalue)::float / 100::float as total_discount									--total de desconto
		, row_number() over(partition by rfd_transactions.id order by rfd_transaction_products.promotionid desc) as rnk		--ordenação por pedido e id da promoção
	from cte_events
	join {{ref('rfd_transactions')}} on cte_events."eventid" = rfd_transactions."eventid"
	join {{ref('rfd_transaction_products')}} on rfd_transactions."id" = rfd_transaction_products."transactionid" and rfd_transaction_products.eventid = any(select eventid from cte_events group by 1)
	left join cte_tips on rfd_transactions."id" = cte_tips."transactionid"
	where rfd_transactions.eventid = any(select eventid from cte_events group by 1)
		and not rfd_transactions.isrefunded
		and rfd_transactions."type" = 'Normal'
	group by 1,2,3,4,5,6,7,8,9,10,11,12
)
select *
from cte_transactions