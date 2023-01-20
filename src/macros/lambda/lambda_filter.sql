{% macro lambda_filter(column_name, column_table_alias) %}

    {% set materialized = config.require('materialized') %}
    {% set filter_time = var('lambda_split', run_started_at) %}

    {% if materialized == 'view' %}
        {% set get_last_exec_timestamp %}
            select max({{ column_name }}) from {{ ref(this.name ~ '__historical') }}
        {% endset %}

        {% set exec_results = run_query(get_last_exec_timestamp) %}

        {% if execute %}
            {% set filter_time = exec_results.columns[0].values()[0] %}
        {% else %}
            {% set filter_time = run_started_at %}
        {% endif %}

        and {{column_table_alias}}{{ column_name }} >= '{{ filter_time }}'::datetime

    {% elif is_incremental() %}

        and {{column_table_alias}}{{ column_name }} >= (select max({{ column_name }}) from {{ this }})
        and {{column_table_alias}}{{ column_name }} < '{{ filter_time }}'::datetime

    {% else %}

        and {{column_table_alias}}{{ column_name }} < '{{ filter_time }}'::datetime

    {% endif %}

{% endmacro %}