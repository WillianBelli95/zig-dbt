{% macro get_exec_hour() %}

    {% set get_exec_hour_query %}
        select date_part(hour, getdate())
    {% endset %}

    {% set exec_results = run_query(get_exec_hour_query) %}

    {% if execute %}
        {% set exec_result_list = exec_results.columns[0].values() %}
    {% else %}
        {% set exec_result_list = [1] %}
    {% endif %}}

    {{ return(exec_result_list[0]) }}

{% endmacro %}