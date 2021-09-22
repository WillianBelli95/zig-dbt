

  create  table
    "lakehouse_prd"."rfd"."rfd_fato_totem_tpv__dbt_tmp"
    
    
  as (
    WITH result AS (
    SELECT e2."id"                                as "eventId"
         , p."name"                               as "placeName"
         , "paymentMethod"::text
         , SUM("totalValue")::FLOAT             as "value"
    FROM "lakehouse_prd"."rfd"."rfd_recharges"
    inner join "lakehouse_prd"."spectrum"."trd_employees" e         ON e."id"::TEXT = "authorId"
    inner join "lakehouse_prd"."spectrum"."trd_events" e2           ON e2."id" = "eventId"
    inner join "lakehouse_prd"."spectrum"."trd_places" p            on e2."placeId" = p."id"
    inner join "lakehouse_prd"."spectrum"."trd_organizations" o2    on e."organizationId" = o2."id"
    where e."name" ilike '%totem%'
      and o2."isTest"='false'
      and "paymentMethod" in ('ZigPosCredit', 'ZigPosDebit')
    group by e2."id", p."name", "paymentMethod"
    UNION ALL
    SELECT e2."id"
         , p2."name"
         , p."paymentMethod"::TEXT
         , SUM(p."totalValue")::FLOAT             as "value"
    FROM "lakehouse_prd"."spectrum"."trd_post_payments" pp
    INNER JOIN (
        select "id"
             , REGEXP_SUBSTR(split_part("payments",',',1), '[A-z0-9]+') as "paymentMethod"
             , REGEXP_SUBSTR(split_part("payments",',',2), '[A-z0-9]+')::float as "totalValue"
        from "lakehouse_prd"."spectrum"."trd_post_payments"
    ) p ON pp."id" = p."id"
    inner join "lakehouse_prd"."spectrum"."trd_employees" e         ON e."id" = pp."employeeId"
    inner join "lakehouse_prd"."spectrum"."trd_events" e2           ON e2."id" = "eventId"
    inner join "lakehouse_prd"."spectrum"."trd_places" p2           on e2."placeId" = p2."id"
    inner join "lakehouse_prd"."spectrum"."trd_organizations" o     on e."organizationId" = o."id"
    where e."name" ilike '%totem%'
      and "isTest"='false'
    group by e2."id", p2."name", p."paymentMethod"
)
select "eventId",
    sum(case when r."paymentMethod" = 'ZigPosCredit' then value else 0 end) as "totemCredit",
    sum(case when r."paymentMethod" = 'ZigPosDebit' then value else 0 end) as "totemDebit",
    sum(value) as "totemGeneral"
from result r
group by 1
  );