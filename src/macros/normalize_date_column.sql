{%- macro normalize_date_column(column_name) -%}
case
    when position('-' in {{ column_name }}) = 5 and length({{ column_name }}) >= 10 then left({{ column_name }}, 10)
    when position('/' in {{ column_name }}) > 0 and length({{ column_name }}) >= 6 and coalesce(nullif(split_part({{ column_name }}, '/', 2), ''), '99')::int < 13
        then
            right('20' || split_part({{ column_name }}, '/', 3), 4) || '-' ||
            right('00' || split_part({{ column_name }}, '/', 2), 2) || '-' ||
            right('00' || split_part({{ column_name }}, '/', 1), 2)
    else null
end::date
{%- endmacro -%}