
  
    grant usage on schema finance to group finance;
    grant select on all tables in schema finance to group finance;
    alter default privileges in schema finance
        grant select on tables to group finance;
  
    grant usage on schema rfd to group finance;
    grant select on all tables in schema rfd to group finance;
    alter default privileges in schema rfd
        grant select on tables to group finance;
  
