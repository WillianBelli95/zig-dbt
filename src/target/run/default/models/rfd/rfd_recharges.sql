
      delete
    from "lakehouse_prd"."rfd"."rfd_recharges"
    where (id) in (
        select (id)
        from "rfd_recharges__dbt_tmp011601435413"
    );

    insert into "lakehouse_prd"."rfd"."rfd_recharges" ("id", "offlineid", "createdat", "createdby", "isdeleted", "bonustype", "date", "isexpired", "expiresat", "paymentmethod", "reason", "rechargescope", "refundobs", "placeid", "eventid", "isrefunded", "refundedat", "refundedby", "relativeto", "totalvalue", "transactionid", "type", "usedvalue", "authorid", "userid", "validplaces", "innovaroid", "dms_timestamp", "op")
    (
       select "id", "offlineid", "createdat", "createdby", "isdeleted", "bonustype", "date", "isexpired", "expiresat", "paymentmethod", "reason", "rechargescope", "refundobs", "placeid", "eventid", "isrefunded", "refundedat", "refundedby", "relativeto", "totalvalue", "transactionid", "type", "usedvalue", "authorid", "userid", "validplaces", "innovaroid", "dms_timestamp", "op"
       from "rfd_recharges__dbt_tmp011601435413"
    );
  