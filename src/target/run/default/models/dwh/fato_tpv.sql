
      delete
    from "lakehouse_prd"."dwh"."fato_tpv"
    where (sk_fato_tpv) in (
        select (sk_fato_tpv)
        from "fato_tpv__dbt_tmp102656770271"
    );

    insert into "lakehouse_prd"."dwh"."fato_tpv" ("sk_fato_tpv", "sk_date", "sk_event", "sk_org", "sk_place", "fl_ishouse", "nm_tpv")
    (
       select "sk_fato_tpv", "sk_date", "sk_event", "sk_org", "sk_place", "fl_ishouse", "nm_tpv"
       from "fato_tpv__dbt_tmp102656770271"
    );
  