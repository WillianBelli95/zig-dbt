{%- macro normalize_int_to_HHMM(int_column) -%}
    case
        when ({{ int_column }}::float/3600) < 10 and ({{ int_column }}::float/3600) >= 0 then '0' || ({{ int_column }}/3600)::text
        when ({{ int_column }}::float/3600) < 0 and ({{ int_column }}::float/3600) > -10 then '-0' || (-{{ int_column }}/3600)::text
        when ({{ int_column }}::float/3600) <= -10 then ({{ int_column }}/3600)::text
        else ({{ int_column }}/3600)::text
    end || ':' || case
        when ({{ int_column }}%3600/60) < 10 and ({{ int_column }}%3600/60) >= 0 then '0' || ({{ int_column }}%3600/60)::text
        when ({{ int_column }}%3600/60) < 0 and ({{ int_column }}%3600/60) > -10 then '0' || (-{{ int_column }}%3600/60)::text
        when ({{ int_column }}%3600/60) <= -10 then (-{{ int_column }}%3600/60)::text
        else ({{ int_column }}%3600/60)::text
    end
{%- endmacro -%}