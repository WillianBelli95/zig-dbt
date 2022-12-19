{% test expect_date_count_to_be_equal(
    table_origin, date_column_origin, value_column_origin,
    model, date_column_destination, value_column_destination,
    acquirer, days_count
) %}

with cte_original as (
	select
		{{ date_column_origin }}::date as "date",
		count(1) as count_original,
		round(sum({{ value_column_origin }}), 2) as value_original
	from {{ ref(table_origin) }}
	where {{ date_column_origin }} >= current_date - interval '{{ days_count }} days'
	group by 1
)
, cte_destination as (	
	select
		acquirer,
		{{ date_column_destination }}::date as "date",
		count(1) as count_destination,
		round(sum(integration_value), 2) as value_destination
	from {{ model }}
	where 1=1
		and acquirer = '{{ acquirer }}'
		and {{ date_column_destination }} is not null
		and {{ date_column_destination }} >= current_date - interval '{{ days_count }} days'
	group by 1, 2
)
select '{{ model }}' as table_origin,
	*
from cte_destination
full outer join cte_original using("date")
where 1=1
	and (count_original <> count_destination
	or value_original <> value_destination)
{% endtest %}
