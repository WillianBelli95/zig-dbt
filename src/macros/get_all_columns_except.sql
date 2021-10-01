{% macro get_all_columns_except(table_schema, table_name, except_columns_list) %}

    {% set columns_to_return_query %}
        select listagg(column_name, ', ') within group (order by column_name)
        from 
        (
            select  
                a.attname::varchar as column_name, typname::varchar as data_type
            from
                pg_type t, 
                pg_attribute a,
                pg_class c,
                pg_namespace ns,
                (select top 1 1 from {{ table_schema }}.{{ table_name }})
            where 
                t.oid=a.atttypid
                and a.attrelid = c.oid
                and c.relnamespace = ns.oid
                and typname NOT IN ('oid','xid','tid','cid')
                and attname not in ('deletexid', 'insertxid')
                and trim(relname) = '{{ table_name }}'
                and ns.nspname = '{{ table_schema }}'
        )
        where
            {% for col in except_columns_list %}
                {% if loop.first %}
                    column_name <> '{{ col }}'
                {% else %}
                    or column_name <> '{{ col }}'
                {% endif %}
            {% endfor %}
    {% endset %}

    {{ log(columns_to_return_query, True) }}

    {% set exec_results = run_query(columns_to_return_query) %}

    {{ log(exec_results, True) }}

    {% if execute %}
        {% set exec_result_list = exec_results.columns[0].values() %}
    {% else %}
        {% set exec_result_list = ['*'] %}
    {% endif %}}

    {{ return(exec_result_list[0]) }}

{% endmacro %}}