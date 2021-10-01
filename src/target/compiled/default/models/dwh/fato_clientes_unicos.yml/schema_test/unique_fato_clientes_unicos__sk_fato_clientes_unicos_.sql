
    
    

select
    "sk_fato_clientes_unicos",
    count(*) as n_records

from "lakehouse_prd"."dwh"."fato_clientes_unicos"
where "sk_fato_clientes_unicos" is not null
group by "sk_fato_clientes_unicos"
having count(*) > 1


