
      delete
    from "lakehouse_prd"."rfd"."rfd_users"
    where (id) in (
        select (id)
        from "rfd_users__dbt_tmp011654804451"
    );

    insert into "lakehouse_prd"."rfd"."rfd_users" ("id", "createdby", "createdat", "updatedat", "isdeleted", "isforeign", "cpf", "email", "resetpasstoken", "phone", "birthdate", "gender", "isblocked", "isblockedfromapp", "hassetupcomplete", "setupcompletedat", "name", "avatar", "hasreceivedfirstcardbonus", "ppulimit", "iswaitingforcpfdata", "greeting", "blockedreason", "dms_timestamp", "op")
    (
       select "id", "createdby", "createdat", "updatedat", "isdeleted", "isforeign", "cpf", "email", "resetpasstoken", "phone", "birthdate", "gender", "isblocked", "isblockedfromapp", "hassetupcomplete", "setupcompletedat", "name", "avatar", "hasreceivedfirstcardbonus", "ppulimit", "iswaitingforcpfdata", "greeting", "blockedreason", "dms_timestamp", "op"
       from "rfd_users__dbt_tmp011654804451"
    );
  