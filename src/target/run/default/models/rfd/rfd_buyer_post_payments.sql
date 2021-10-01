
      

  create  table
    "lakehouse_prd"."rfd"."rfd_buyer_post_payments"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_buyer_post_payments"

    

)
select transactionid
    , userid
    , postpaymentid
    , case paid when 'true' then true else false end as paid
    , transactiontype
    , "value"
    , case paidbyapp when 'true' then true else false end as  paidbyapp
    , placeid
    , eventid
    , id
    , case isrelativetotip when 'true' then true else false end as isrelativetotip
    , discountintentionofflineid
    , case isbonus when 'true' then true else false end as isbonus
    , dms_timestamp
    , op
from cte_table
where rnk = 1
  );
  