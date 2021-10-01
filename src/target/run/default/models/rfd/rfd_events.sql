
      delete
    from "lakehouse_prd"."rfd"."rfd_events"
    where (id) in (
        select (id)
        from "rfd_events__dbt_tmp011653822160"
    );

    insert into "lakehouse_prd"."rfd"."rfd_events" ("id", "createdat", "updatedat", "createdby", "isdeleted", "name", "placeid", "status", "beginat", "endat", "transactionscount", "financialclosingid", "offlinekey", "description", "isclosing", "dms_timestamp", "op")
    (
       select "id", "createdat", "updatedat", "createdby", "isdeleted", "name", "placeid", "status", "beginat", "endat", "transactionscount", "financialclosingid", "offlinekey", "description", "isclosing", "dms_timestamp", "op"
       from "rfd_events__dbt_tmp011653822160"
    );
  