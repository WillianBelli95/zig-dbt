{% macro is_column_present(nm_schema, table_name, column_name) %}

    {% set get_exec_query %}
        select count(1)
        from SVV_EXTERNAL_COLUMNS
        where schemaname = '{{ nm_schema }}'
            and tablename = '{{ table_name }}'
            and columnname = '{{ column_name }}'
    {% endset %}

    {% set exec_results = run_query(get_exec_query) %}
    
    {% if execute %}
        {% set exec_result_list = exec_results.columns[0].values() %}
    {% else %}
        {% set exec_result_list = [0] %}
    {% endif %}}

    {{ return(exec_result_list[0]) }}

{% endmacro %}