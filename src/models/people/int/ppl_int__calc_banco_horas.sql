{{
	config(
		materialized="table"
	)
}}

select conveniaid
	, date_ref
	, saldo_extra_mes
	, saldo_banco_mes
	, coalesce(sum(case when saldo_banco_mes < 0 then 0 else saldo_banco_mes end) over(
			partition by conveniaid
			order by date_ref asc
			rows between 4 preceding and 4 preceding
	), 0) as saldo_banco_M4
	--, coalesce(sum(case when saldo_banco_mes < 0 then 0 else saldo_banco_mes end) over(
	, coalesce(sum(saldo_banco_mes) over(
			partition by conveniaid
			order by date_ref asc
			rows between 4 preceding and 1 preceding
	), 0) as saldo_banco_acum_ult_4_meses
from {{ ref('ppl_saldo_horas_mes') }}
group by 1,2,3,4