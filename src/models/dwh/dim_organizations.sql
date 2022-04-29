{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select organizations.id as organizationid
    , organizations."name"
    , row_number() over(order by organizations.createdat asc, organizations.id) as sk_pbi_organizations
from {{ref('rfd_organizations')}} as organizations
where not organizations.isdeleted
    and not organizations.istest
