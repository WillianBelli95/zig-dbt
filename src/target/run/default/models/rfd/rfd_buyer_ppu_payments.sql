
      delete
    from "lakehouse_prd"."rfd"."rfd_buyer_ppu_payments"
    where (id) in (
        select (id)
        from "rfd_buyer_ppu_payments__dbt_tmp011601435413"
    );

    insert into "lakehouse_prd"."rfd"."rfd_buyer_ppu_payments" ("transactionid", "userid", "creditauthorizationid", "value", "transactiontype", "eventid", "placeid", "id", "isrelativetotip", "dms_timestamp", "op")
    (
       select "transactionid", "userid", "creditauthorizationid", "value", "transactiontype", "eventid", "placeid", "id", "isrelativetotip", "dms_timestamp", "op"
       from "rfd_buyer_ppu_payments__dbt_tmp011601435413"
    );
  