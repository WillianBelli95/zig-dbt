{%- macro normalize_null_values(column_name, dtype) -%}
    case {{ column_name }}
        when 'None' then null
        when 'nan' then null
        when 'NaT' then null
        when '' then null
        when 'N/A' then null
        when 'null' then null
        when ' ' then null
    {%- if dtype == 'int' %}
        else {{ column_name }}::float::int
    {%- elif dtype == 'bigint' %}
        else {{ column_name }}::float::bigint
    {%- elif dtype == 'float' %}
        else {{ column_name }}::float
    {%- elif dtype == 'date' %}
        else {{ column_name }}::datetime::date
    {%- elif dtype == 'datetime' %}
        else {{ column_name }}::datetime
    {%- else %}
        else {{ column_name }}
    {%- endif %}
    end
{%- endmacro -%}