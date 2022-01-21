{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select employees.id as employeeid
    , employees."name"
    , employees.username
    , row_number() over(order by employees.id asc) as sk_pbi_employees
from {{ref('rfd_employees')}} as employees
