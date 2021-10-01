
      delete
    from "lakehouse_prd"."rfd"."rfd_buyer_pre_payments"
    where (id) in (
        select (id)
        from "rfd_buyer_pre_payments__dbt_tmp011601390677"
    );

    insert into "lakehouse_prd"."rfd"."rfd_buyer_pre_payments" ("transactionid", "userid", "rechargeid", "value", "transactiontype", "type", "eventid", "placeid", "id", "isrelativetotip", "dms_timestamp", "op")
    (
       select "transactionid", "userid", "rechargeid", "value", "transactiontype", "type", "eventid", "placeid", "id", "isrelativetotip", "dms_timestamp", "op"
       from "rfd_buyer_pre_payments__dbt_tmp011601390677"
    );
  