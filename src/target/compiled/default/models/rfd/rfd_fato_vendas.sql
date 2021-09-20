-- Fato Vendas
with bp as (
select 	
	bp."transactionId"
	,bp."userId"
from rfd.rfd_buyer_payments bp 
where 1=1 
group by 1,2
)
select 
    to_char(tp."date",'yyyy-MM-dd') "date"
	,to_char(tp."date",'yyyy-MM-dd HH24:00:00') "transactionTime"
	,tp."eventId" 
	,bp."userId"
	,tp."productId"
	,p."name" "productName"
	,sum(tp.count) "productCount"
	,sum(tp."value")/100::decimal "productValue" 
	,sum(tp."discountValue")/100::decimal "discountValue" 
	,count(distinct tp."transactionId") "transactionCount"
from spectrum.trd_transaction_products tp
inner join bp on tp."transactionId"=bp."transactionId"
inner join spectrum.trd_products p on tp."productId" =p."id"
group by 1,2,3,4,5,6