

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_users"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
    , createdby
    , createdat
    , updatedat
    , case isdeleted when 'true' then true else false end as isdeleted
    , case isforeign when 'true' then true else false end as isforeign
    , cpf
    , email
    , resetpasstoken
    --, cpfdata
    , phone
    , birthdate
    , gender
    , case isblocked when 'true' then true else false end as isblocked
    , case isblockedfromapp when 'true' then true else false end as isblockedfromapp
    , case hassetupcomplete when 'true' then true else false end as hassetupcomplete
    , setupcompletedat
    --, auth
    , "name"
    --, "password"
    , avatar
    , case hasreceivedfirstcardbonus when 'true' then true else false end as hasreceivedfirstcardbonus
    , ppulimit
    , case iswaitingforcpfdata when 'true' then true else false end as iswaitingforcpfdata
    --, "state"
    , greeting
    , blockedreason
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1