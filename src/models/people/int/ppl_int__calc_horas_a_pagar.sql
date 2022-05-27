{{
	config(
		materialized="table"
	)
}}

/*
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
*/

with cte_ajustes_calc as (
	select conveniaid
		, date_ref
		, saldo_banco_acum_ult_4_meses
		, saldo_banco_M4
		, saldo_banco_mes
		, saldo_extra_mes
		, case
			when saldo_banco_mes < 0 and saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes >= 0 then -saldo_banco_mes
			else 0
		end as horas_ajuste_futuro
		, case
			when saldo_banco_acum_ult_4_meses < 0 and saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes > 0 then saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes
			else 0
		end as horas_acum_ult_4_meses_ajuste_futuro	
	from {{ ref('ppl_int__calc_banco_horas') }}
)
, cte_ajustes_aplic as (
	select conveniaid
		, date_ref
		, saldo_banco_acum_ult_4_meses
			+ coalesce(lag(horas_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_ajuste_futuro, 2) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_ajuste_futuro, 3) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_ajuste_futuro, 4) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_acum_ult_4_meses_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_acum_ult_4_meses_ajuste_futuro, 2) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_acum_ult_4_meses_ajuste_futuro, 3) over(partition by conveniaid order by date_ref asc), 0)
			+ coalesce(lag(horas_acum_ult_4_meses_ajuste_futuro, 4) over(partition by conveniaid order by date_ref asc), 0)
		as saldo_banco_acum_ult_4_meses
		, saldo_banco_M4
		, saldo_banco_mes
		, saldo_extra_mes
		, horas_ajuste_futuro
		, horas_acum_ult_4_meses_ajuste_futuro
	from cte_ajustes_calc
)
select *
	, case
		when saldo_banco_acum_ult_4_meses >= 0 and saldo_banco_M4 >= 0 and saldo_banco_mes < 0 and saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes >= 0 then saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes
		when saldo_banco_acum_ult_4_meses >= 0 and saldo_banco_M4 >= 0 and saldo_banco_mes < 0 and saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes < 0 then 0
		when saldo_banco_acum_ult_4_meses >= 0 and saldo_banco_M4 >= 0 then saldo_banco_M4 + saldo_extra_mes
		when saldo_banco_acum_ult_4_meses + saldo_extra_mes > 0 and saldo_banco_mes < 0 then saldo_banco_acum_ult_4_meses + saldo_extra_mes + saldo_banco_mes
		when saldo_banco_acum_ult_4_meses + saldo_extra_mes > 0 then saldo_banco_acum_ult_4_meses + saldo_extra_mes
		else 0
	end as horas_a_pagar
from cte_ajustes_aplic
