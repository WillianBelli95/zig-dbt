select *
from {{ ref('rfd_buyer_payments') }}
where transactionid = 'e92b001208e9'