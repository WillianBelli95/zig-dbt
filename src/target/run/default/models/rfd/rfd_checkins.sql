
      delete
    from "lakehouse_prd"."rfd"."rfd_checkins"
    where (id) in (
        select (id)
        from "rfd_checkins__dbt_tmp011638621665"
    );

    insert into "lakehouse_prd"."rfd"."rfd_checkins" ("id", "userid", "placeid", "eventid", "firstinteraction", "firstinteractionby", "lastinteraction", "lastinteractionby", "checkouttime", "checkoutby", "dms_timestamp", "op")
    (
       select "id", "userid", "placeid", "eventid", "firstinteraction", "firstinteractionby", "lastinteraction", "lastinteractionby", "checkouttime", "checkoutby", "dms_timestamp", "op"
       from "rfd_checkins__dbt_tmp011638621665"
    );
  