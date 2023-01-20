{%- macro normalize_column_name(column_name) -%}
    regexp_replace(translate(replace(lower(trim({{ column_name }})), ' ', '_'), 'áéíóúààìòùäëïöüâêîôûãõñç', 'aeiouaeiouaeiouaeiouaonc'), '[^a-z0-9_]', '', 1, 'ip')
{%- endmacro -%}