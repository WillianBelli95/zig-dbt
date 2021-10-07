

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_places"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
    , createdat
    , updatedat
    , "description"
    , case isdeleted when 'true' then true else false end as isdeleted
    , postpaidlimit
    , tippercentage
    , REGEXP_SUBSTR(split_part(couvert, ',', 1), '[A-z0-9.:-]+') as couvert_female
	, REGEXP_SUBSTR(split_part(couvert, ',', 2), '[A-z0-9.:-]+') as couvert_male
    , "name"
    , organizationid
    , imageid
    , zigtagproduct
    , parentplaceid
    , case isonline when 'true' then true else false end as isonline
    , sellvisualizationformat
    --, REGEXP_SUBSTR(split_part(couvert, ',', 1), '[A-z0-9.:-]+') as location_lat
	--, REGEXP_SUBSTR(split_part(couvert, ',', 2), '[A-z0-9.:-]+') as location_lng
    , ziglocationid
    , rechargenotintegratedlimit
    , devicefingerprints
    , case isapproved when 'true' then true else false end as isapproved
    , case isactive when 'true' then true else false end as isactive
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1