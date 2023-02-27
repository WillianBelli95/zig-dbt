{%- macro normalize_null_values(column_name, dtype) -%}
    case {{ column_name }}
        when 'None' then null
        when 'nan' then null
        when 'NaT' then null
        when '' then null
        when 'N/A' then null
        when 'null' then null
        when '"null"' then null
        when ' ' then null
        when '-' then null
        when '"' then null
        when '"N/A"' then null
    {%- if dtype == 'int' %}
        else nullif(regexp_replace({{ column_name }}, '[^0-9.-]', '', 1, 'ip'), '')
    end::float::int
    {%- elif dtype == 'bigint' %}
        else nullif(regexp_replace({{ column_name }}, '[^0-9.-]', '', 1, 'ip'), '')
    end::float::bigint
    {%- elif dtype == 'float' %}
        else nullif(regexp_replace({{ column_name }}, '[^0-9.-]', '', 1, 'ip'), '')
    end::float
    {%- elif dtype == 'date' %}
        else {{ column_name }}
    end::datetime::date
    {%- elif dtype == 'datetime' %}
        else {{ column_name }}
    end::datetime
    {%- else %}
        else {{ column_name }}
    end
    {%- endif %}
{%- endmacro -%}