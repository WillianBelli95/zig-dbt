{{
    config(
        enabled=true,
        materialized="incremental",
        unique_key="id"
    )
}}

{% set table_id = "md5((getdate()::date)::text + fcv.placeid::text)" %}

select {{ table_id }} as id
	, current_date::date as "database"
	, fcv.placeid
	, sum(value - withdrew)::float/100 +
          coalesce((select sum(value)::float/100
                    from rfd.rfd_withdraw_requests wr
                    where wr.placeid = fcv.placeid and
                          not wr.isdeleted and
                          wr.status = 'Pending'),0) as saldo
from {{ref('rfd_financial_closing_values')}} fcv
inner join {{ref('rfd_places')}} p on fcv.placeid = p.id
inner join {{ref('rfd_organizations')}} o on p.organizationid = o.id
where not fcv.isdeleted and
     not o.istest and
     not o.isdeleted and
     not p.isdeleted
group by 1, 2, 3
having saldo <> 0
