select 
        data_int__transaction_payments.userid,
        data_int__transaction_payments.placeid,
        rfd_transaction_products.productid,
        data_int__transaction_payments.eventid,
        sum(rfd_transaction_products.count) as contagem_produto
from 
        {{ ref('data_int__transaction_payments')}}
inner join
        {{ ref('rfd_transaction_products')}}
on
        data_int__transaction_payments.transactionid = rfd_transaction_products.transactionid 
and 
        rfd_transaction_products.placeid = data_int__transaction_payments.placeid
where
        1 = 1
and not 
        isrelativetotip
group by
        data_int__transaction_payments.userid,
        data_int__transaction_payments.placeid,
        rfd_transaction_products.productid,
        data_int__transaction_payments.eventid 




