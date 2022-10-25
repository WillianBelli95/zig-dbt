{{
    config(
        enabled=true
    )
}}
with cte_feriado as
(
  SELECT 1 as mes, 1 as dia, 1 as feriado_nacional, 'Confraternização Universal' as feriado
    UNION
    SELECT 4, 21, 1, 'Tiradentes'
    UNION
    SELECT 5, 1, 1, 'Dia do Trabalhador'
    UNION
    SELECT 9, 7, 1, 'Independência'
    UNION
    SELECT 10, 12, 1, 'Nossa Senhora Aparecida'
    UNION
    SELECT 11, 2, 1, 'Finados'
    UNION
    SELECT 11, 15, 1, 'Proclamação da República'
    UNION
    SELECT 12, 25, 1, 'Natal'
)
,
cte_calendar as (
    select
        "date",
        date_part(day, "date") as dia,
        date_part(month, "date") as mes,
        date_part(year, "date") as ano,
        date_part(dayofweek, "date") as dia_da_semana_indice,
        case when date_part(dayofweek, "date") = 0 then 'Domingo'
             when date_part(dayofweek, "date") = 1 then 'Segunda-Feira'
             when date_part(dayofweek, "date") = 2 then 'Terça-Feira'
             when date_part(dayofweek, "date") = 3 then 'Quarta-Feira'
             when date_part(dayofweek, "date") = 4 then 'Quinta-Feira'
             when date_part(dayofweek, "date") = 5 then 'Sexta-Feira'
             when date_part(dayofweek, "date") = 6 then 'Sábado'
        end as dia_da_semana,
        case when date_part(dayofweek, "date") = 0 then dateadd(day, -6, "date")::date  || ' até ' || "date"
             when date_part(dayofweek, "date") = 1 then "date" || ' até ' || dateadd(day, 6, "date")::date
             when date_part(dayofweek, "date") = 2 then dateadd(day, -1, "date")::date  || ' até ' || dateadd(day, 5, "date")::date
             when date_part(dayofweek, "date") = 3 then dateadd(day, -2, "date")::date  || ' até ' || dateadd(day, 4, "date")::date
             when date_part(dayofweek, "date") = 4 then dateadd(day, -3, "date")::date  || ' até ' || dateadd(day, 3, "date")::date
             when date_part(dayofweek, "date") = 5 then dateadd(day, -4, "date")::date  || ' até ' || dateadd(day, 2, "date")::date
             when date_part(dayofweek, "date") = 6 then dateadd(day, -5, "date")::date  || ' até ' || dateadd(day, 1, "date")::date
        end as intervalo_semana,
        case when date_part(dayofweek, "date") in (0,6) then '1' else '0' end as flag_fim_de_semana,
        case when date_part(dayofweek, "date") in (0,6) then 'Sim' else 'Não' end as fim_de_semana,
        cte_feriado.feriado,
        date_trunc('week', "date")::date as segunda_ref,
     case when "date" >= (date_part(year, "date")  || '-01-01')::date and "date" <= (date_part(year, "date") || '-03-31')::date then '1° Trimestre'
          when "date" >= (date_part(year, "date")  || '-04-01')::date and "date" <= (date_part(year, "date") || '-06-30')::date then '2° Trimestre'
          when "date" >= (date_part(year, "date")  || '-07-01')::date and "date" <= (date_part(year, "date") || '-09-30')::date then '3° Trimestre'
          when "date" >= (date_part(year, "date")  || '-10-01')::date and "date" <= (date_part(year, "date") || '-12-31')::date then '4° Trimestre'
     end as trimestre,
     case when "date" >= (date_part(year, "date")  || '-01-01')::date and "date" <= (date_part(year, "date") || '-03-31')::date then '1° Tri'
          when "date" >= (date_part(year, "date")  || '-04-01')::date and "date" <= (date_part(year, "date") || '-06-30')::date then '2° Tri'
          when "date" >= (date_part(year, "date")  || '-07-01')::date and "date" <= (date_part(year, "date") || '-09-30')::date then '3° Tri'
          when "date" >= (date_part(year, "date")  || '-10-01')::date and "date" <= (date_part(year, "date") || '-12-31')::date then '4° Tri'
     end as trimestre_abreviado
    FROM
        (select ('2016-01-01' + num)::date as "date" from {{ref('data_int__zero_to_n')}})
    left join
        cte_feriado
    on
        cte_feriado.dia = date_part(day, "date") and cte_feriado.mes =  date_part(month, "date")
    order by
        "date" asc
)
,
 cte_pascoa as
(
   SELECT 1 as indice, 4 as mes, 14 as dia
   UNION
   SELECT 2, 4, 03
    UNION
   SELECT 3, 3, 23
    UNION
   SELECT 4, 4, 11
   UNION
   SELECT 5, 3, 31
   UNION
   SELECT 6, 4, 18
   UNION
   SELECT 7, 4, 08
   UNION
   SELECT 8, 3, 28
   UNION
   SELECT 9, 4, 16
    UNION
   SELECT 10, 4, 05
   UNION
   SELECT 11, 3, 25
   UNION
   SELECT 12, 4, 13
   UNION
   SELECT 13, 4, 02
   UNION
   SELECT 14, 3, 22
   UNION
   SELECT 15, 4, 10
   UNION
   SELECT 16, 3, 30
   UNION
   SELECT 17, 4, 17
   UNION
   SELECT 18, 4, 07
   UNION
   SELECT 19, 3, 27
)
,
cte_pascoa_calendar as (
select distinct CASE WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 0 THEN DATEADD(DAY, 7, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 1 THEN DATEADD(DAY, 6, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 2 THEN DATEADD(DAY, 5, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 3 THEN DATEADD(DAY, 4, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 4 THEN DATEADD(DAY, 3, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 4 THEN DATEADD(DAY, 2, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
                     WHEN DATE_PART(DAYOFWEEK, (cte_calendar.ano || '-' || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::date) = 6 THEN DATEADD(DAY, 1, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE)
        END AS DATE_PASCOA,
        DATE_PART(DAYOFWEEK, (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE) AS DIA_DA_SEMANA,
        (cte_calendar.ano ||  '-' ||  cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE AS "DATE"
from
        cte_pascoa
left join
        cte_calendar
on
        (cte_calendar.ano ||  '-'  || cte_pascoa.MES ||  '-' || cte_pascoa.DIA)::DATE = cte_calendar.date
where
        indice = (select MOD(cte_calendar.ano,19)+1)
)
,
cte_pascoa_calendar_date as (
select
        date_pascoa,
        'Pascoa' as Feriado,
        cte_pascoa_calendar.date_pascoa::DATE as date
from
        cte_pascoa_calendar
union
select
        date_pascoa,
        'Corpus Christi' as Feriado,
        dateadd(day, 60, cte_pascoa_calendar.date_pascoa::DATE) as date
from
        cte_pascoa_calendar
union
select
        date_pascoa,
        'Sexta-Feira Santa' as Feriado,
        dateadd(day, -2, cte_pascoa_calendar.date_pascoa::DATE) as date
from
        cte_pascoa_calendar
union
select
        date_pascoa,
        'Terça-Feira Carnaval' as Feriado,
        dateadd(day, -47, cte_pascoa_calendar.date_pascoa::DATE) as date
from
        cte_pascoa_calendar
union
select
        date_pascoa,
        'Segunda-Feira Carnaval' as Feriado,
        dateadd(day, -48, cte_pascoa_calendar.date_pascoa::DATE) as date
from
        cte_pascoa_calendar
)
select
     cte_calendar."date",
     right('00' || dia, 2) as dia,
     right('00' || mes, 2) as mes,
     ano::text as ano,
     dia_da_semana_indice,
     cte_calendar.dia_da_semana,
     intervalo_semana,
     fim_de_semana,
     flag_fim_de_semana,
     isnull(cte_calendar.feriado, cte_pascoa_calendar_date.feriado) as feriado,
     trimestre,
     trimestre_abreviado,
    case
        when dense_rank() over (partition by ano || mes order by ano || mes || replace(segunda_ref, '-', '')) > 5 then 1
        else dense_rank() over (partition by ano || mes order by ano || mes || replace(segunda_ref, '-', ''))
    end as semana,
    row_number() over (partition by ano order by ano, mes, dia) as semana_financeiro
FROM
    cte_calendar
left join
    cte_pascoa_calendar
on
    cte_calendar."date" = cte_pascoa_calendar.date_pascoa::DATE
left join
    cte_pascoa_calendar_date
on
    cte_calendar."date" = cte_pascoa_calendar_date.date::DATE
order by
    "date"
