{{
    config(
        enabled=true,
        materialized='table',
        tags=["daily"]
    )
}}

with cte_table as (
	select userid
		, max(recency) as recency
		, sum(frequency) as frequency
		, sum(value) as value
	from {{ref('data_int__rfv_12m_summary')}}
	join {{ref('rfd_users')}} on data_int__rfv_12m_summary.userid = rfd_users.id
	where not rfd_users.isforeign
		and not rfd_users.isdeleted
	group by 1
),
cte_row_numbers as (
	select *
		, row_number() over(order by recency desc) as rec_desc
		, row_number() over(order by recency asc) as rec_asc
		, row_number() over(order by frequency desc) as freq_desc
		, row_number() over(order by frequency asc) as freq_asc
		, row_number() over(order by (value::float / frequency) desc) as val_desc
		, row_number() over(order by (value::float / frequency) asc) as val_asc
	from cte_table
)
select *
	, case
			when rec_asc::float / (rec_asc + rec_desc - 1)::float < 0.25 then 'Q1'
			when rec_asc::float / (rec_asc + rec_desc - 1)::float < 0.50 then 'Q2'
			when rec_asc::float / (rec_asc + rec_desc - 1)::float < 0.75 then 'Q3'
			else 'Q4'
	end as recency_quarters
	, case
			when freq_asc::float / (freq_asc + freq_desc - 1)::float < 0.25 then 'Q1'
			when freq_asc::float / (freq_asc + freq_desc - 1)::float < 0.50 then 'Q2'
			when freq_asc::float / (freq_asc + freq_desc - 1)::float < 0.75 then 'Q3'
			else 'Q4'
	end as frequency_quarters
	, case
			when val_asc::float / (val_asc + val_desc - 1)::float < 0.25 then 'Q1'
			when val_asc::float / (val_asc + val_desc - 1)::float < 0.50 then 'Q2'
			when val_asc::float / (val_asc + val_desc - 1)::float < 0.75 then 'Q3'
			else 'Q4'
	end as value_quarters
from cte_row_numbers