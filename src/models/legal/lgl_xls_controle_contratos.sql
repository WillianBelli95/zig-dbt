{{
	config(
		materialized="table",
        enabled=false
	)
}}

with cte_table as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_controle_contratos')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in ( date_part(day, getdate() + interval '1 days'), date_part(day, getdate()) )
        {% else %}
            and partition_2::int in ( date_part(day, getdate() + interval '1 days'), date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% endif %}
    {% endif %}
)
select original_table.polo
    , original_table.tipo
    , original_table.nome
    , original_table.status
    , original_table.comercial_reponsavel
    , original_table.categoria
    , original_table.endereco
    , original_table.cidade
    , original_table.estado
    , original_table.pre_pos
    , original_table.contrato_status
    , case original_table.data_de_assinatura
        when 'NaT' then null
        when 'nan' then null
        when '' then null
        when null then null
        when 'N/A' then null
        when 'None' then null
        else original_table.data_de_assinatura::date end as data_de_assinatura
    , case original_table.vigencia_meses
        when 'NaT' then null
        when 'nan' then null
        when '' then null
        when null then null
        when 'N/A' then null
        when 'None' then null
        else original_table.vigencia_meses::float::int end as vigencia_meses
    , original_table.aditivo
    , original_table.obs
    , original_table.py_timestamp
from {{source('spectrum','lnd_xls_controle_contratos')}} as original_table
where original_table.py_timestamp = (select py_timestamp from cte_table)
