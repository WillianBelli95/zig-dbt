{{
    config(
        enabled=true
    )
}}



with cte_table as (
	select
		*,
		row_number() over(partition by task_id order by py_timestamp desc) as rnk
	from {{ source('spectrum', 'lnd_ckp_task_history')}}
	--where task_id = '23t7gkq'
)
, cte_numbers as (
             select num from {{ ref('data_int__zero_to_n')}} where num < 150 
)
, cte_final as (
	select
		task_id,
     --   json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'current_status', true), cte_numbers.num::int), 'status', true) as current_status,
		json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'status_history', true), cte_numbers.num::int), 'status', true) as status,
		json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'status_history', true), cte_numbers.num::int), 'color', true) as color,
		json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'status_history', true), cte_numbers.num::int), 'total_time', 'by_minute', true) as total_time_by_minute,
		json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'status_history', true), cte_numbers.num::int), 'total_time', 'since', true) as total_time_since,
		json_extract_path_text(JSON_EXTRACT_ARRAY_ELEMENT_TEXT(json_extract_path_text(json_status, 'status_history', true), cte_numbers.num::int), 'orderindex', true) as orderindex
	from cte_table
	cross join cte_numbers
	where 1=1
		and rnk = 1
		and cte_numbers.num < JSON_ARRAY_LENGTH(json_extract_path_text(json_status, 'status_history', true))
)
, cte_tabela_1 as (
	select *,
	lead(total_time_since, 1) over(partition by task_id order by total_time_since asc) as lead_1_total_time_since
from cte_final
)


, cte_datas as (
select task_id
  --  ,current_status 
	,status
	,orderindex
	,color
	,total_time_by_minute
	,((timestamp 'epoch' + ("total_time_since"::bigint)/1000 * interval '1 second') - interval  '3 hours')::date  as actual_date
	,((timestamp 'epoch' + ("lead_1_total_time_since"::bigint)/1000 * interval '1 second') - interval  '3 hours')::Date as previous_date 

	
from cte_tabela_1	
)

, cte_metabase_calendario as (select * from metabase.calendario where feriado is not  null
)

, cte_date_diff as (
select *
		, (DATEDIFF('day', actual_date, previous_date ))
  -(DATEDIFF('week',actual_date, previous_date ) * 2)
  -(CASE WHEN DATE_PART(dow, actual_date) = 0 THEN 1 ELSE 0 END)
  -(CASE WHEN DATE_PART(dow, previous_date ) = 6 THEN 1 ELSE 0 END) as days_diff
  
 from cte_datas 
)

select * 
		,days_diff -  COALESCE((SELECT COUNT(1) FROM cte_metabase_calendario WHERE cte_metabase_calendario.date BETWEEN previous_date AND actual_date), 0) as date_diff_wo_holiday


from cte_date_diff 

