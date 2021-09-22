

  create  table
    "lakehouse_prd"."rfd"."rfd_users__dbt_tmp"
    
    
  as (
    SELECT id
    , createdby
    , createdat
    , updatedat
    , case isdeleted when 'true' then True else False end as isdeleted
    , case isforeign when 'true' then True else False end as isforeign
    , cpf
    , email
    , resetpasstoken
    , cpfdata
    , phone
    , birthdate
    , gender
    , case isblocked when 'true' then True else False end as isblocked
    , case isblockedfromapp when 'true' then True else False end as isblockedfromapp
    , case hassetupcomplete when 'true' then True else False end as hassetupcomplete
    , setupcompletedat
    , "name"
    , case hasreceivedfirstcardbonus when 'true' then True else False end as hasreceivedfirstcardbonus
    , ppulimit
    , case iswaitingforcpfdata when 'true' then True else False end as iswaitingforcpfdata
    , "state"
    , greeting
    , blockedreason
FROM "lakehouse_prd"."spectrum"."trd_users"
  );