{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_arn_extrato' -%} 

select *
from {{source(source_schema, source_table)}}