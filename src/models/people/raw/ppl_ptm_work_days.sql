{{
	config(
		materialized="incremental",
		unique_key="dms_id"
	)
}}

{% set dms_id = 'md5(date || employee_id)' %}

with cte_table as (
    select *
        , {{ dms_id }} as dms_id
        , row_number() over(partition by dms_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_ptm_work_days')}}
    where 1=1
    {{ incremental_partition_where() }}
)
, cte_treated_table as (
    select dms_id
        , employee_id 
        , employee_name
        , job_title_name
        , team_name
        , (split_part(split_part("date", ',', 2), '/', 3) || '-' || split_part(split_part("date", ',', 2), '/', 2) || '-' || trim(split_part(split_part("date", ',', 2), '/', 1)))::date
        , split_part("date", ',', 1) as week_day
        , case shift_appointments when '[]' then 'Não' else 'Sim' end as work_day
        , holiday
        , trim(json_extract_path_text(json_extract_array_element_text(time_cards, 0, true), 'csv_value', true)) as first_reg
        , trim(json_extract_path_text(json_extract_array_element_text(time_cards, 1, true), 'csv_value', true)) as second_reg
        , trim(json_extract_path_text(json_extract_array_element_text(time_cards, 2, true), 'csv_value', true)) as third_reg
        , trim(json_extract_path_text(json_extract_array_element_text(time_cards, 3, true), 'csv_value', true)) as forth_reg
        , trim(json_extract_path_text(json_extract_array_element_text(extra_time, 0, true), 'value', true)) as extra_hour_1
        , trim(json_extract_path_text(json_extract_array_element_text(extra_time, 1, true), 'value', true)) as extra_hour_2
        , trim(replace(replace(replace(split_part(summary, ',', '4') , '\'', ''), ']', ''), '[', '')) as shift_time
        , trim(replace(replace(replace(split_part(summary, ',', '3') , '\'', ''), ']', ''), '[', '')) as interval_time
        , trim(replace(replace(replace(split_part(summary, ',', '1') , '\'', ''), ']', ''), '[', '')) as credit_time
        , trim(replace(replace(replace(split_part(summary, ',', '2') , '\'', ''), ']', ''), '[', '')) as debit_time
        , motive
        , rnk
        , py_timestamp
    {% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
        , coalesce(op, 'I') as op
    {% else %}
        , 'I' as op
    {% endif %}
    from cte_table
    where rnk = 1

    union all

    select 
        md5(date || employee_id::text) as dms_id,
        employee_id::text,
        employee_name,
        job_title_name,
        null::text as team_name,
        (split_part(split_part("date", ',', 2), '/', 3) || '-' || split_part(split_part("date", ',', 2), '/', 2) || '-' || trim(split_part(split_part("date", ',', 2), '/', 1)))::date,
        week_day,
        work_day,
        holiday,
        first_reg,
        second_reg,
        third_reg,
        forth_reg,
        extra_hour_1,
        extra_hour_2,
        shift_time,
        interval_time,
        credit_time,
        debit_time,
        motive,
        0 as rnk,
        getdate() as py_timestamp,
        'U' as op
    from {{ref('ppl_csv_ponto_mais_ajustes_manuais')}}
)
, cte_final as (
    select *
        , row_number() over(partition by dms_id order by rnk asc) as final_rnk
    from cte_treated_table
)
select *
    , case
        when employee_id = 1884783 and "date" < '2022-05-02' then true                                      --pedido Cantana -> Wellington Vieira
        when employee_id = 2039738 and "date" in ('2022-06-25', '2022-07-02', '2022-07-03') then true       --pedido Cantana -> Guilherme Andrade Cavalcante
        when employee_id = 1884745 and "date" in ('2022-07-09', '2022-07-10') then true                     --pedido Cantana -> Fabrizzio Barbieri Pedretti
        when employee_id = 2039753 and "date" in ('2022-07-09') then true                                   --pedido Cantana -> Leandro Pereira Rebelo
        when employee_id = 1884756 and "date" in ('2022-07-02') then true                                   --pedido Cantana -> Sabrhina
        when employee_id = 2040443 and "date" < '2022-07-04' then true                                      --pedido Amanda Carreiro -> Henrique Lemos
        when employee_id = 2164220 and "date" < '2022-05-22' then true                                      --pedido Amanda Carreiro -> Adrielly Regina
        when employee_id = 2100103 and "date" in ('2022-07-06', '2022-07-18') then true                     --pedido Natalia Teodoro -> Rhuan
        when employee_id = 2040447 and "date" >= '2022-08-01' then true                                     --pedido Natalia Teodoro -> Patricia Abrantes
        when employee_id = 2352842 and "date" < '2022-07-21' then true                                      --pedido Natalia Teodoro -> Mayara Gueiros Cheles Andrade
        when employee_id = 2352842 and "date" < '2022-09-21' then true                                      --pedido Fabio Cantana -> Mayara Gueiros Cheles Andrade
        when employee_id = 1884756 and "date" >= '2022-03-21' and "date" < '2022-05-21' then true           --pedido Natalia Teodoro -> Sabrhina
        when employee_id = 1884756 and "date" in (
            '2022-04-22', '2022-05-19', '2022-07-12', '2022-07-13', '2022-07-14',
            '2022-07-15', '2022-07-18', '2022-07-19', '2022-07-20') then true                               --pedido Natalia Teodoro -> Sabrhina
        when employee_id = 2284477 and "date" < '2022-11-08' then true                                      --pedido Natalia Teodoro -> Guilherme Augusto Pereira de Oliveira
        else false
    end as is_deleted
from cte_final
where final_rnk = 1
