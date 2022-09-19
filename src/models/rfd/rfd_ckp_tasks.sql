{{
	config(
		materialized="incremental",
		unique_key="clickup_id",
        enabled=false
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by clickup_id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_ckp_tasks')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select clickup_id
    , custom_id
    , "name"
    , text_content
    , "description"
    , orderindex::float as orderindex
    , case date_created
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        else date_created::datetime end as date_created
    , case date_updated
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        else date_updated::datetime end as date_updated
    , case date_closed
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        else date_closed::datetime end as date_closed
    , case archived when 'True' then true else false end as archived
    , case parent when 'None' then null else parent end as parent
    , case "priority" when 'nan' then null else "priority" end as "priority"
    , case due_date
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        else due_date::datetime end as due_date
    , case "start_date"
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        else "start_date"::datetime end as "start_date"
    , case points when 'nan' then null else points::float end as points
    , case time_estimate when 'nan' then null else time_estimate::float end as time_estimate
    , team_id
    , "url"
    , permission_level
    , status_status
    , status_color
    , status_type
    , case status_orderindex when 'nan' then null else status_orderindex::int end as status_orderindex
    , creator_id
    , creator_username
    , creator_color
    , creator_email
    , case creator_profilepicture when 'None' then null else creator_profilepicture end as creator_profilepicture
    , list_id
    , list_name
    , case list_access when 'True' then true else false end as list_access
    , project_id
    , project_name
    , case project_hidden when 'True' then true else false end as project_hidden
    , case project_access when 'True' then true else false end as project_access
    , folder_id
    , folder_name
    , case folder_hidden when 'True' then true else false end as folder_hidden
    , case folder_access when 'True' then true else false end as folder_access
    , space_id
    , case time_spent when 'nan' then null else time_spent::float end as time_spent
    , case priority_id when 'nan' then null else priority_id::int end as priority_id
    , case priority_priority when 'nan' then null else priority_priority end as priority_priority
    , case priority_color when 'nan' then null else priority_color end as priority_color
    , case priority_orderindex when 'nan' then null else priority_orderindex::int end as priority_orderindex
    , dms_timestamp
from cte_table
where rnk = 1
