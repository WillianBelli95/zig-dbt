

  create  table
    "lakehouse_prd"."rfd"."rfd_recharges__dbt_tmp"
    
    
  as (
    SELECT id
    , offlineid
    , createdat
    , createdby
    , case isdeleted when 'true' then True else False end as isdeleted
    , bonustype
    , "date"
    , case isexpired when 'true' then True else False end as isexpired
    , expiresat
    , paymentmethod
    , reason
    , rechargescope
    , refundobs
    , placeid
    , eventid
    , case isrefunded when 'true' then True else False end as isrefunded
    , refundedat
    , refundedby
    , relativeto
    , totalvalue
    , transactionid
    , "type"
    , usedvalue
    , authorid
    , userid
    , validplaces
    , innovaroid
FROM "lakehouse_prd"."spectrum"."trd_recharges"
  );