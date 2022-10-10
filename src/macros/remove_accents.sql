{%- macro remove_accents(column_name) -%}
    translate(trim(upper({{ column_name }})), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
{%- endmacro -%}