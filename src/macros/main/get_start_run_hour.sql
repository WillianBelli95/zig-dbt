{% macro get_start_run_hour() %}

    {% set get_start_run_hour_query %}
        select date_part(hour, '{{ run_started_at }}'::datetime)
    {% endset %}

    {% set exec_results = run_query(get_start_run_hour_query) %}

    {% if execute %}
        {% set exec_result_list = exec_results.columns[0].values() %}
    {% else %}
        {% set exec_result_list = [1] %}
    {% endif %}}

    {{ return(exec_result_list[0]) }}

{% endmacro %}