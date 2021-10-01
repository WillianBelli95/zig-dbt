
      delete
    from "lakehouse_prd"."rfd"."rfd_buyer_post_payments"
    where (id) in (
        select (id)
        from "rfd_buyer_post_payments__dbt_tmp011601406336"
    );

    insert into "lakehouse_prd"."rfd"."rfd_buyer_post_payments" ("transactionid", "userid", "postpaymentid", "paid", "transactiontype", "value", "paidbyapp", "placeid", "eventid", "id", "isrelativetotip", "discountintentionofflineid", "isbonus", "dms_timestamp", "op")
    (
       select "transactionid", "userid", "postpaymentid", "paid", "transactiontype", "value", "paidbyapp", "placeid", "eventid", "id", "isrelativetotip", "discountintentionofflineid", "isbonus", "dms_timestamp", "op"
       from "rfd_buyer_post_payments__dbt_tmp011601406336"
    );
  