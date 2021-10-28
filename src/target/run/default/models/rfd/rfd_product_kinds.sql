
      

  create  table
    "lakehouse_prd"."rfd"."rfd_product_kinds"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_product_kinds"

    

)
select id
    , masterkind
    , "name"
    , dms_timestamp
    , 'I' as op
from cte_table
where rnk = 1
  );
  