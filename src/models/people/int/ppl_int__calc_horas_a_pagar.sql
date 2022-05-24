{{
	config(
		materialized="table"
	)
}}

select conveniaid
	, date_ref
	, saldo_banco_acum_ult_4_meses
	, saldo_banco_M4
	, saldo_banco_mes
	, saldo_extra_mes
	, case
		when saldo_banco_acum_ult_4_meses >= 0 and saldo_banco_M4 >= 0 and saldo_banco_mes < 0 then saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes
		when saldo_banco_acum_ult_4_meses >= 0 and saldo_banco_M4 >= 0 then saldo_banco_M4 + saldo_extra_mes
		when saldo_banco_acum_ult_4_meses + saldo_extra_mes > 0 and saldo_banco_mes < 0 then saldo_banco_acum_ult_4_meses + saldo_extra_mes + saldo_banco_mes
		when saldo_banco_acum_ult_4_meses + saldo_extra_mes > 0 then saldo_banco_acum_ult_4_meses + saldo_extra_mes
		else 0
	end as horas_a_pagar
from {{ ref('ppl_int__calc_banco_horas') }}
