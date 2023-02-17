{{
    config(
        enabled=true,
        materialized="incremental",
        unique_id="dbt_id"
    )
}}
{%set dbt_id = "md5(id)"%}

with cte_table as (
    select
        *,
        {{dbt_id}} as dbt_id,
        row_number() over(partition by {{dbt_id}} order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_zen_tickets') }}
    where 1=1
    {{ incremental_partition_where() }}
)


        select  
            {{normalize_null_values('id','bigint') }} as ticket_id, 
            {{normalize_null_values('external_id','') }} as external_id,
            json_extract_path_text("via", 'channel',  true) as channel, 
            {{normalize_null_values("replace(created_at, 'Z', '')",'datetime') }} as created_at, 
            {{normalize_null_values("replace(updated_at, 'Z', '')",'datetime') }} as updated_at, 
            {{normalize_null_values("type", '')}} as "type", 
            {{normalize_null_values("subject", '')}} as "subject", 
            {{normalize_null_values("priority", '')}} as priority, 
            {{normalize_null_values("status", '')}} as "status", 
            {{normalize_null_values("recipient", '')}} as "recipient",
            {{normalize_null_values('requester_id','bigint') }} as requester_id,
            {{normalize_null_values('submitter_id','bigint') }} as submitter_id,
            {{normalize_null_values('assignee_id','bigint') }} as assignee_id,   
            {{normalize_null_values('organization_id','bigint') }} as organization_id,   
            {{normalize_null_values('group_id','bigint') }} as group_id,
            /*{{normalize_null_values('collaborator_ids','bigint') }} as collaborator_ids,*/
            /*{{normalize_null_values('follower_ids','bigint') }} as follower_ids,*/
            {{normalize_null_values('problem_id','bigint') }} as problem_id,                                                                                                   
            case when "has_incidents" = 'True' then true else false end as "has_incidents", 
            case when "is_public" = 'True' then true else false end as "is_public", 
            json_extract_path_text("satisfaction_rating", 'score',  true) as satisfaction_rating,
            {{normalize_null_values('custom_status_id','bigint') }} as custom_status_id,   
            {{normalize_null_values('ticket_form_id','bigint') }} as ticket_form_id,   
            {{normalize_null_values('brand_id','bigint') }} as brand_id,                                         
            case when "allow_channelback" = 'True' then true else false end as "allow_channelback", 
            case when "allow_attachments" = 'True' then true else false end as "allow_attachments", 
            {{normalize_null_values('deleted_ticket_form_id','bigint') }} as deleted_ticket_form_id            


        from cte_table
            where rnk = 1



            



