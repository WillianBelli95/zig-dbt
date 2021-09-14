SELECT id
    , createdby
    , createdat
    , updatedat
    , case isdeleted when 'true' then True else False end as isdeleted
    , isforeign when 'true' then True else False end as isforeign
    , cpf
    , email
    , resetpasstoken
    , cpfdata
    , phone
    , birthdate
    , gender
    , isblocked when 'true' then True else False end as isblocked
    , isblockedfromapp when 'true' then True else False end as isblockedfromapp
    , hassetupcomplete when 'true' then True else False end as hassetupcomplete
    , setupcompletedat
    , "name"
    , hasreceivedfirstcardbonus when 'true' then True else False end as hasreceivedfirstcardbonus
    , ppulimit
    , iswaitingforcpfdata when 'true' then True else False end as iswaitingforcpfdata
    , "state"
    , greeting
    , blockedreason
FROM spectrum.trd_users
