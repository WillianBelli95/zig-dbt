
      delete
    from "lakehouse_prd"."dev"."dev_users"
    where (id) in (
        select (id)
        from "dev_users__dbt_tmp165928878000"
    );

    insert into "lakehouse_prd"."dev"."dev_users" ("id", "createdby", "createdat", "updatedat", "isdeleted", "isforeign", "cpf", "email", "resetpasstoken", "phone", "birthdate", "gender", "isblocked", "isblockedfromapp", "hassetupcomplete", "setupcompletedat", "name", "avatar", "hasreceivedfirstcardbonus", "ppulimit", "iswaitingforcpfdata", "greeting", "blockedreason", "dms_timestamp", "op")
    (
       select "id", "createdby", "createdat", "updatedat", "isdeleted", "isforeign", "cpf", "email", "resetpasstoken", "phone", "birthdate", "gender", "isblocked", "isblockedfromapp", "hassetupcomplete", "setupcompletedat", "name", "avatar", "hasreceivedfirstcardbonus", "ppulimit", "iswaitingforcpfdata", "greeting", "blockedreason", "dms_timestamp", "op"
       from "dev_users__dbt_tmp165928878000"
    );
  