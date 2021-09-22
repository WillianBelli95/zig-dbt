

  create  table
    "lakehouse_prd"."rfd"."rfd_fato_n_integrada_tpv__dbt_tmp"
    
    
  as (
    select "placeId"
       ,(date - interval '3 hours')::date                                                                       as "date"
       ,sum(case when ("category" = 'pos' and "obs" ilike '%cr_dito%') then value else 0 end)::float/100        as creditPosZig
       ,sum(case when ("category" = 'posTax' and "obs" ilike '%cr_dito%') then value else 0 end)::float/100     as creditPosFeeZig
       ,sum(case when ("category" = 'pos' and "obs" ilike '%d_bito%') then value else 0 end)::float/100         as debitPosZig
       ,sum(case when ("category" = 'posTax' and "obs" ilike '%d_bito%') then value else 0 end)::float/100      as debitPosFeeZig
from "lakehouse_prd"."spectrum"."trd_financial_adjusts" fa
where   1=1
    and "isDeleted"='false'
    and "category" in ('posTax','pos')
group by 1,2
  );