
      delete
    from "lakehouse_prd"."dwh"."fato_checkins"
    where (sk_fato_checkins) in (
        select (sk_fato_checkins)
        from "fato_checkins__dbt_tmp110150579570"
    );

    insert into "lakehouse_prd"."dwh"."fato_checkins" ("sk_fato_checkins", "sk_date", "sk_org", "sk_place", "sk_event", "nm_checkins")
    (
       select "sk_fato_checkins", "sk_date", "sk_org", "sk_place", "sk_event", "nm_checkins"
       from "fato_checkins__dbt_tmp110150579570"
    );
  