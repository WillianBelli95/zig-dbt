{{
	config(
		materialized="table"
	)
}}

select ppl_con_employee_info.id
	, ppl_int__calc_horas_a_pagar.date_ref
	, case to_char(ppl_int__calc_horas_a_pagar.date_ref, 'Month')
		when 'January' then 'Janeiro'
		when 'February' then 'Fevereiro'
		when 'March' then 'Março'
		when 'April' then 'Abril'
		when 'May' then 'Maio'
		when 'June' then 'Junho'
		when 'July' then 'Julho'
		when 'August' then 'Agosto'
		when 'September' then 'Setembro'
		when 'October' then 'Outubro'
		when 'November' then 'Novembro'
		when 'December' then 'Dezembro'
		else to_char(ppl_int__calc_horas_a_pagar.date_ref, 'Month')
	end as mes_ref
	, ppl_con_employee_info.full_name
	, ppl_con_employee_info.department_id
	, ppl_con_employee_info.department_name
    , {{ normalize_int_to_HHMM('saldo_banco_mes') }} as saldo_banco_mes
	, {{ normalize_int_to_HHMM('saldo_banco_M4') }} as saldo_banco_4o_mes
    , {{ normalize_int_to_HHMM('saldo_banco_acum_ult_4_meses') }} as saldo_banco_total
	, {{ normalize_int_to_HHMM('saldo_extra_mes') }} as saldo_extra_mes
	, case 
        when horas_a_pagar < 0 then '00:00'
        else {{ normalize_int_to_HHMM('horas_a_pagar') }}
    end as horas_a_pagar
	, case
        when horas_a_pagar < 0 then fn.aes_encrypt('0.0', 'pplConEmployeeInfoSalary123456@#')
        else fn.aes_encrypt(round((ppl_int__calc_horas_a_pagar.horas_a_pagar::float / 3600) * (fn.aes_decrypt(ppl_int__salary_history.salary, 'pplConEmployeeInfoSalary123456@#')::float/220) * 1.8, 2)::text, 'pplConEmployeeInfoSalary123456@#')
    end as valor_a_pagar
from {{ ref('ppl_int__calc_horas_a_pagar') }}
join {{ ref('ppl_con_employee_info') }}
	on ppl_int__calc_horas_a_pagar.conveniaid = ppl_con_employee_info.id
	and ppl_int__calc_horas_a_pagar.date_ref >= date_trunc('month', ppl_con_employee_info.hiring_date)
	and ppl_int__calc_horas_a_pagar.date_ref <= coalesce(ppl_con_employee_info.dismissal_date, current_date::date)
join {{ ref('ppl_int__salary_history') }}
	on ppl_con_employee_info.id = ppl_int__salary_history.id
	and ppl_int__salary_history."from_date" <= ppl_int__calc_horas_a_pagar.date_ref + interval '25 days'
	and coalesce(ppl_int__salary_history."to_date", ppl_int__calc_horas_a_pagar.date_ref + interval '25 days') >= ppl_int__calc_horas_a_pagar.date_ref + interval '25 days'
where 1=1
	and ppl_con_employee_info.id <> 'd118a829-fe74-45d4-b386-e1e95d011676'

union all

select ppl_con_employee_info.id
	, ppl_glue_horas_a_pagar.date_ref
	, case to_char(ppl_glue_horas_a_pagar.date_ref, 'Month')
		when 'January' then 'Janeiro'
		when 'February' then 'Fevereiro'
		when 'March' then 'Março'
		when 'April' then 'Abril'
		when 'May' then 'Maio'
		when 'June' then 'Junho'
		when 'July' then 'Julho'
		when 'August' then 'Agosto'
		when 'September' then 'Setembro'
		when 'October' then 'Outubro'
		when 'November' then 'Novembro'
		when 'December' then 'Dezembro'
		else to_char(ppl_glue_horas_a_pagar.date_ref, 'Month')
	end as mes_ref
	, ppl_con_employee_info.full_name
	, ppl_con_employee_info.department_id
	, ppl_con_employee_info.department_name
    , {{ normalize_int_to_HHMM('saldo_banco_mes') }} as saldo_banco_mes
	, {{ normalize_int_to_HHMM(0) }} as saldo_banco_4o_mes
    , {{ normalize_int_to_HHMM('saldo_banco_horas') }} as saldo_banco_total
	, {{ normalize_int_to_HHMM('saldo_extra_mes') }} as saldo_extra_mes
	, case 
        when horas_a_pagar < 0 then '00:00'
        else {{ normalize_int_to_HHMM('horas_a_pagar') }}
    end as horas_a_pagar
	, case
        when horas_a_pagar < 0 then fn.aes_encrypt('0.0', 'pplConEmployeeInfoSalary123456@#')
        else fn.aes_encrypt(round((ppl_glue_horas_a_pagar.horas_a_pagar::float / 3600) * (fn.aes_decrypt(ppl_int__salary_history.salary, 'pplConEmployeeInfoSalary123456@#')::float/220) * 1.8, 2)::text, 'pplConEmployeeInfoSalary123456@#')
    end as valor_a_pagar
from {{ ref('ppl_glue_horas_a_pagar') }}
join {{ ref('ppl_con_employee_info') }}
	on ppl_glue_horas_a_pagar.conveniaid = ppl_con_employee_info.id
	and ppl_glue_horas_a_pagar.date_ref >= date_trunc('month', ppl_con_employee_info.hiring_date)
	and ppl_glue_horas_a_pagar.date_ref <= coalesce(ppl_con_employee_info.dismissal_date, current_date::date)
join {{ ref('ppl_int__salary_history') }}
	on ppl_con_employee_info.id = ppl_int__salary_history.id
	and ppl_int__salary_history."from_date" <= ppl_glue_horas_a_pagar.date_ref + interval '25 days'
	and coalesce(ppl_int__salary_history."to_date", ppl_glue_horas_a_pagar.date_ref + interval '25 days') >= ppl_glue_horas_a_pagar.date_ref + interval '25 days'
where 1=1
	and ppl_con_employee_info.id = 'd118a829-fe74-45d4-b386-e1e95d011676'
