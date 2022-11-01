{{
	config(
		materialized="table"
	)
}}

with base_table as (
	select ppl_con_employee_info.id
		, case
			when date_part('day', ppl_ptm_work_days."date") >= 21 then last_day(ppl_ptm_work_days."date") + interval '1 days'
			else date_trunc('month', ppl_ptm_work_days."date")
		end::date date_ref
		, to_char(case
			when date_part('day', ppl_ptm_work_days."date") >= 21 then last_day(ppl_ptm_work_days."date") + interval '1 days'
			else date_trunc('month', ppl_ptm_work_days."date")
		end, 'Month') as month_ref
		, to_char(case
			when date_part('day', ppl_ptm_work_days."date") >= 21 then last_day(ppl_ptm_work_days."date") + interval '1 days'
			else date_trunc('month', ppl_ptm_work_days."date")
		end, 'yyyy') as year_ref
		, min(ppl_ptm_work_days."date") as date_from
		, max(ppl_ptm_work_days."date") as date_to
		, coalesce(sum(trim(split_part(ppl_ptm_work_days.debit_time, ':', 1))::int * 3600 + trim(split_part(ppl_ptm_work_days.debit_time, ':', 2))::int * 60), 0) as horas_debito
		, coalesce(sum(trim(split_part(ppl_ptm_work_days.extra_hour_1, ':', 1))::int * 3600 + trim(split_part(ppl_ptm_work_days.extra_hour_1, ':', 2))::int * 60), 0) as horas_banco
		, coalesce(sum(trim(split_part(ppl_ptm_work_days.extra_hour_2, ':', 1))::int * 3600 + trim(split_part(ppl_ptm_work_days.extra_hour_2, ':', 2))::int * 60), 0) as horas_extras
	from {{ ref('ppl_ptm_employees') }}
	join {{ ref('ppl_ptm_work_days') }} on ppl_ptm_work_days.employee_id = ppl_ptm_employees.id
	join {{ ref('ppl_con_employee_info') }} on ppl_ptm_employees.nis = ppl_con_employee_info.pis
	where 1=1
		and coalesce(ppl_con_employee_info.dismissal_date, current_date::date) > date_ref
		and not ppl_ptm_work_days.is_deleted
	group by 1, 2, 3, 4
)
select id as conveniaid, date_ref, month_ref, year_ref, date_from, date_to
	, horas_banco - horas_debito as saldo_banco_mes
	, horas_extras as saldo_extra_mes
	, 'ponto_mais' as "source"
from base_table
union all
select conveniaid
	, date_ref
	, to_char(date_ref, 'Month') as month_ref
	, to_char(date_ref, 'yyyy') as year_ref
	, (date_trunc('month', date_ref - interval '1 days') + interval '20 days')::date as date_from
	, (date_ref + interval '20 days')::date as date_to
	, case
		when trim(split_part(saldo, ':', 1))::int < 0 then trim(split_part(saldo, ':', 1))::int * 3600 - trim(split_part(saldo, ':', 2))::int * 60 - trim(split_part(saldo, ':', 3))::int
		else trim(split_part(saldo, ':', 1))::int * 3600 + trim(split_part(saldo, ':', 2))::int * 60 + trim(split_part(saldo, ':', 3))::int
	end as saldo_banco_mes
	, case
		when trim(split_part(extra, ':', 1))::int < 0 then trim(split_part(extra, ':', 1))::int * 3600 - trim(split_part(extra, ':', 2))::int * 60 - trim(split_part(extra, ':', 3))::int
		else trim(split_part(extra, ':', 1))::int * 3600 + trim(split_part(extra, ':', 2))::int * 60 + trim(split_part(extra, ':', 3))::int
	end as saldo_extra_mes
	, 'controle_excel' as "source"
from {{ ref('ppl_csv_banco_horas_legado') }}
join {{ ref('ppl_con_employee_info') }} on ppl_csv_banco_horas_legado.conveniaid = ppl_con_employee_info.id
where 1=1
	and (
		date_ref < '2022-04-01'::date
		and coalesce(ppl_con_employee_info.dismissal_date, current_date::date) > date_ref
	)
	or (
		ppl_con_employee_info.id = '77a6f1a7-0a1a-4b52-bfac-f5bdba837344' -- adicionada Mayara Gueiros Cheles Andrade
	)
	or (
		ppl_con_employee_info.id = '2940c759-fccc-4aee-83d2-e5572aac34b1' --adicionada Sabrhina Dyanne Andrade Lopes
		and (date_ref = '2022-04-01' or date_ref = '2022-05-01')
	)
