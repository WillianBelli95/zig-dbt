{{
	config(
		materialized="table"
	)
}}

{%- set fields = [
    'nome_completo',
    'primeiro_nome',
    'aniversario',
    'genero',
	'email',
	'celular'
] -%}

with cte_table as (
	select distinct documento
	from {{ ref('data_int__users_union') }}
	where documento is not null
)
select
	cte_table.documento
	, zig_users.cd_users as cd_zig
	, net_users.cd_users as cd_net
	, bal_users.cd_users as cd_bal
    {%- for field in fields %}
	, coalesce(bal_users.{{ field }}, net_users.{{ field }}, zig_users.{{ field }}) as {{ field }}
    {%- endfor %}
from cte_table
left join {{ ref('data_int__users_union') }} as zig_users on cte_table.documento = zig_users.documento and zig_users.sistema = 'zig'
left join {{ ref('data_int__users_union') }} as net_users on cte_table.documento = net_users.documento and net_users.sistema = 'net'
left join {{ ref('data_int__users_union') }} as bal_users on cte_table.documento = bal_users.documento and bal_users.sistema = 'bal'
