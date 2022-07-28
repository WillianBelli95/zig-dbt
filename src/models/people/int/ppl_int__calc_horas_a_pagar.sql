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
			when saldo_banco_acum_ult_4_meses < 0
			and saldo_extra_mes + saldo_banco_M4 + saldo_banco_acum_ult_4_meses + coalesce(lag(saldo_extra_mes, 1) over(partition by conveniaid order by date_ref asc), 0) > 0
				then
					case
						when -(saldo_banco_acum_ult_4_meses + coalesce(lag(saldo_extra_mes, 1) over(partition by conveniaid order by date_ref asc), 0)) > 0
							then -(saldo_banco_acum_ult_4_meses + coalesce(lag(saldo_extra_mes, 1) over(partition by conveniaid order by date_ref asc), 0))
						else 0
					end
			when saldo_banco_acum_ult_4_meses < 0 and saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes > 0
				then saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes
			when saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes < 0
				then saldo_banco_M4 + saldo_extra_mes
			else 0
		end as horas_acum_ult_4_meses_ajuste_futuro
		, case
				when saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes < 0 then saldo_banco_M4 + saldo_extra_mes + saldo_banco_mes
				else 0
		end as horas_M4_ajuste_futuro	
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
		, case
				when coalesce(lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0) >= 0 then horas_M4_ajuste_futuro + coalesce(lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0)
				else case
							when saldo_banco_M4 + horas_M4_ajuste_futuro + coalesce(lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0) >= 0 then 0
							else saldo_banco_M4 + horas_M4_ajuste_futuro + coalesce(lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc), 0)
				end
		end as horas_M4_ajuste_futuro
	from cte_ajustes_calc
)
, cte_M4_ajustado as (
	select conveniaid
		, date_ref
		, saldo_banco_acum_ult_4_meses
		, case 
				when lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc) < 0 and lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc) + saldo_banco_M4 < 0 then 0
				when lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc) < 0 then lag(horas_M4_ajuste_futuro, 1) over(partition by conveniaid order by date_ref asc) + saldo_banco_M4
				else saldo_banco_M4
		end as saldo_banco_M4
		, saldo_banco_mes
		, saldo_extra_mes
		, horas_ajuste_futuro
		, horas_acum_ult_4_meses_ajuste_futuro
		, horas_M4_ajuste_futuro
	from cte_ajustes_aplic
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
from cte_M4_ajustado
order by date_ref asc
