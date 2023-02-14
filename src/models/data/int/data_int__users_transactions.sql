select 
        rfd_users.name as nome,
        rfd_users.CPF,
        rfd_products.name as produto,
        count(rfd_products.id) as contagem_produto
from 
        {{ ref('data_int__transaction_payments')}}
inner join
        {{ ref('rfd_users')}} 
on
        data_int__transaction_payments.userid = rfd_users.id     
inner join
        {{ ref('rfd_events')}}
on
        data_int__transaction_payments.eventid = rfd_events.id
inner join
        {{ ref('rfd_places')}}
on
        data_int__transaction_payments.placeid = rfd_places.id
inner join
        {{ ref('rfd_transaction_products')}}
on
        data_int__transaction_payments.transactionid = rfd_transaction_products.transactionid 
and 
        rfd_transaction_products.placeid = rfd_places.id
inner join
        {{ ref('rfd_products')}}
on
        rfd_transaction_products.productid = rfd_products.id 
where
        1 = 1
group by
        rfd_users.name,
        rfd_users.CPF,
        rfd_products.name