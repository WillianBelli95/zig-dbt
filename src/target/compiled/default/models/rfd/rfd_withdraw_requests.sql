

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_withdraw_requests"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
    , createdat
    , createdby
    , case isdeleted when 'true' then true else false end as isdeleted
    , "type"
    , "value"
    , requestdate
    , paymentdate
    , "status"
    , anticipationfee
    , paymentmethod
    , organizationid
    , placeid
    , obs
    , updatedat
    , clientobservation
    , json_extract_path_text(bankaccount, 'bank', true) as bank_number
    , json_extract_path_text(bankaccount, 'agency', true) as bank_agency
    , json_extract_path_text(bankaccount, 'account', true) as bank_account
    , json_extract_path_text(bankaccount, 'cpfOrCnpj', true) as bank_document
    , proratafee
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1