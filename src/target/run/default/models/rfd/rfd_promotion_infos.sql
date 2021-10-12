
      

  create  table
    "lakehouse_prd"."rfd"."rfd_promotion_infos"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_promotion_infos"

    

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , discountpercentagediscount
    , expiresin
    , maxuses
    , "name"
    , "description"
    , placeids
    , discountproductsids
    , offlineid
    , weekdays
    , begintime
    , endtime
    , frequencyofearning
    , typeofdiscount
    , bonusvalue
    , guestlist
    , checkintime
    , birthdayperson
    , gender
    , minimumvalueconsumed
    , maximumvalueconsumed
    , productsconsumed
    , productsconsumedquantity
    , minimumplacefrequency
    , maximumplacefrequency
    , case ppuusage when 'true' then true else false end as ppuusage
    , minimumrechargevalue
    , case isactive when 'true' then true else false end as isactive
    , discountcashdiscount
    , case everybody when 'true' then true else false end as everybody
    , case eventonly when 'true' then true else false end as eventonly
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1
  );
  