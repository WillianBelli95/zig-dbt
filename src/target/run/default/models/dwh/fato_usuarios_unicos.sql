
      delete
    from "lakehouse_prd"."dwh"."fato_usuarios_unicos"
    where (sk_fato_usuarios_unicos) in (
        select (sk_fato_usuarios_unicos)
        from "fato_usuarios_unicos__dbt_tmp132651339605"
    );

    insert into "lakehouse_prd"."dwh"."fato_usuarios_unicos" ("sk_fato_usuarios_unicos", "sk_date", "nm_clientes_unicos")
    (
       select "sk_fato_usuarios_unicos", "sk_date", "nm_clientes_unicos"
       from "fato_usuarios_unicos__dbt_tmp132651339605"
    );
  