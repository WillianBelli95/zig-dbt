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
            "id" as ticket_id, 
            "external_id", 
            json_extract_path_text("via", 'channel',  true) as channel, 
            {{normalize_null_values('created_at','datetime') }} as created_at, 
            {{normalize_null_values('updated_at','datetime') }} as updated_at, 
            "type", 
            "subject", 
            "priority", 
            "status", 
            "recipient", 
            "requester_id", 
            "submitter_id", 
            "assignee_id", 
            "organization_id", 
            "group_id", 
            "collaborator_ids", 
            "follower_ids", 
            "problem_id",
            "has_incidents", 
            "is_public", 
            json_extract_path_text("satisfaction_rating", 'score',  true) as satisfaction_rating,
            "custom_status_id", 
            "ticket_form_id", 
            "brand_id", 
            "allow_channelback", 
            "allow_attachments", 
            "deleted_ticket_form_id"


        from cte_table
            where rnk = 1



            



