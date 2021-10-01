
      delete
    from "lakehouse_prd"."rfd"."rfd_device_event_activities"
    where (id) in (
        select (id)
        from "rfd_device_event_activities__dbt_tmp011705469751"
    );

    insert into "lakehouse_prd"."rfd"."rfd_device_event_activities" ("id", "isdeleted", "createdat", "createdby", "deviceid", "eventid", "lastactivity", "hasfinishedactivity", "employeeid", "dms_timestamp", "op")
    (
       select "id", "isdeleted", "createdat", "createdby", "deviceid", "eventid", "lastactivity", "hasfinishedactivity", "employeeid", "dms_timestamp", "op"
       from "rfd_device_event_activities__dbt_tmp011705469751"
    );
  