
      delete
    from "lakehouse_prd"."rfd"."rfd_transactions"
    where (id) in (
        select (id)
        from "rfd_transactions__dbt_tmp011638061434"
    );

    insert into "lakehouse_prd"."rfd"."rfd_transactions" ("id", "offlineid", "createdby", "createdat", "updatedat", "isdeleted", "tip", "placeid", "eventid", "date", "sellerid", "sellerdevice", "obs", "isrefunded", "refundedby", "refundobs", "refundedat", "numbering", "relativerefundedtransaction", "type", "groupid", "lasttransferid", "fromgrabandgo", "source", "dms_timestamp", "op")
    (
       select "id", "offlineid", "createdby", "createdat", "updatedat", "isdeleted", "tip", "placeid", "eventid", "date", "sellerid", "sellerdevice", "obs", "isrefunded", "refundedby", "refundobs", "refundedat", "numbering", "relativerefundedtransaction", "type", "groupid", "lasttransferid", "fromgrabandgo", "source", "dms_timestamp", "op"
       from "rfd_transactions__dbt_tmp011638061434"
    );
  