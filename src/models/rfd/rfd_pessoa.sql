{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="pessoa_id"
	)
}}

with cte_file as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_net_pessoa')}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
, cte_table as (
    select pessoa_id::float::int as pessoa_id
        , case vchdocumento
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchdocumento end as "vchdocumento"
        , case vchtelefone
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchtelefone end as "vchtelefone"
        , case vchnome
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchnome end as "vchnome"
        , case sdtnascimento
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else sdtnascimento::date end as "sdtnascimento"
        , case vchnomemae
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchnomemae end as "vchnomemae"
        , case chrsexo
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else chrsexo end as "chrsexo"
        , case vchsigno
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchsigno end as "vchsigno"
        , case vchrenda
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchrenda end as "vchrenda"
        , case vchestadocivil
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchestadocivil end as "vchestadocivil"
        , case vchcodcbo
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchcodcbo end as "vchcodcbo"
        , case vchdesccbo
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchdesccbo end as "vchdesccbo"
        , case vchcodescolaridade
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchcodescolaridade end as "vchcodescolaridade"
        , case vchdescescolaridade
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchdescescolaridade end as "vchdescescolaridade"
        , case vchlogradouro
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchlogradouro end as "vchlogradouro"
        , case vchnumero
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchnumero end as "vchnumero"
        , case vchcomplemento
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchcomplemento end as "vchcomplemento"
        , case vchbairro
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchbairro end as "vchbairro"
        , case vchcidade
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchcidade end as "vchcidade"
        , case chrsiglauf
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else chrsiglauf end as "chrsiglauf"
        , case vchcep
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchcep end as "vchcep"
        , case sntdddfone1
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else sntdddfone1 end as "sntdddfone1"
        , case vchfone1
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchfone1 end as "vchfone1"
        , case sntdddfone2
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else sntdddfone2 end as "sntdddfone2"
        , case vchfone2
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchfone2 end as "vchfone2"
        , case vchemail1
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchemail1 end as "vchemail1"
        , case vchemail2
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchemail2 end as "vchemail2"
        , case vchtipodocumento
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else vchtipodocumento end as "vchtipodocumento"
        , py_timestamp
        , row_number() over(partition by pessoa_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_pessoa')}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
        and py_timestamp = (select py_timestamp from cte_file)
)
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
