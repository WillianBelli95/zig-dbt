{{

	config(
		materialized="table",
    enabled=false
	)
}}


with stage_name as(
select distinct deal_stage_id as stage_id
       ,deal_stage_name as stage_name
       ,(case
            when deal_stage_name = 'Lead cadastrado' then 1
            when deal_stage_name = 'Primeiro contato realizado' then 2
            when deal_stage_name = 'Reunião realizada' then 3
            when deal_stage_name = 'Viabilidade cadastrada' then 4
            when deal_stage_name = 'Viabilidade em ajuste' then 5
            when deal_stage_name = 'Viabilidade aprovada' then 6
            when deal_stage_name = 'Proposta enviada' then 7
            when deal_stage_name = 'Proposta aprovada' then 8
            when deal_stage_name = 'Info. de pipe preenchidas' then 9
            when deal_stage_name = 'Contrato enviado' then 10
            when deal_stage_name = 'Cliente fechado' then 11 else 12 end) as ordem
from {{ ref('sal_rds_deals') }} deals
where deal_stage_name not in ('Apresentação','Identificação do interesse')
order by 3
),


 cte_table as (
select *
from {{ ref('sal_rds_deals') }} deals
cross join stage_name
),

cte_min_date_deal as
(
    select  dealid
        ,deal_stage_name
        ,min(updated_at) as mindt
        ,row_number() over (partition by dealid  order by min(updated_at), deal_stage_name desc) as orders
from {{ ref('sal_rds_deal_history') }} deals_history
where deal_stage_name in ('Proposta aprovada', 'Info. de pipe preenchidas', 'Contrato enviado', 'Cliente fechado')
group by dealid,deal_stage_name
order by dealid, min(updated_at),deal_stage_name
),

cte_fim_de_funil as (
    select cte.id                as id
         , cte.name              as name
         , cte.organization_name as organização
         , cte.amount_montly     as valor_mensal
         , cte.amount_unique     as valor_unico
         , cte.created_at        as created_at
         , cte.user_name         as executivo
         , cte.deal_stage_id     as deal_stage_id
         , cte.deal_stage_name   as stage_name_atual
         , cte.deal_source_name  as deal_source_name
         , cte.tipo_negocio      as tipo_negocio
         , cte.uf                as uf
         , cte.publico_por_dia   as publico_por_dia
         , cte.tipold            as tipo_lead
         , cte.pais              as pais
         , cte.tipo_solucao      as tipo_solucao
         , cte.stage_id          as stage_id
         , cte.stage_name        as stage_historico
         , cte.ordem             as ordem_stage
         , deals_history.updated_at  as dataconversao
    from cte_table cte
             left join {{ ref('sal_rds_deal_history') }}  deals_history on deals_history.dealid = cte.id and
                                                       deals_history.deal_stage_id = cte.stage_id
             left join cte_min_date_deal on cte_min_date_deal.dealid = cte.id and
                                            cte_min_date_deal.deal_stage_name = cte.stage_name
    where dataconversao <> 0
      and cte_min_date_deal.orders = 1
    union all
    select cte.id                
         , cte.name              
         , cte.organization_name 
         , cte.amount_montly     
         , cte.amount_unique     
         , cte.created_at        
         , cte.user_name         
         , cte.deal_stage_id     
         , cte.deal_stage_name   
         , cte.deal_source_name  
         , cte.tipo_negocio      
         , cte.uf                
         , cte.publico_por_dia   
         , cte.tipold            
         , cte.pais              
         , cte.tipo_solucao      
         , cte.stage_id          
         , cte.stage_name        
         , cte.ordem             
         , deals_history.updated_at          
    from cte_table cte
             left join {{ ref('sal_rds_deal_history') }}  deals_history on deals_history.dealid = cte.id and
                                                       deals_history.deal_stage_id = cte.stage_id
    where deals_history.updated_at <> 0
      and cte.deal_stage_name = 'Cliente perdido / declinado'
      and cte.stage_name = 'Cliente perdido / declinado'
    group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
    order by 1
),

cte_table_2 as
(
SELECT   CAST(dataconversao AS DATE) as dtconversao,
          pais,
           sum(
                   case
                       when stage_historico in
                            ('Proposta aprovada', 'Info. de pipe preenchidas', 'Contrato enviado', 'Cliente fechado') then 1 else 0 end) as fimdefunil,
           sum(
                   case
                       when stage_historico in
                            ('Proposta aprovada', 'Info. de pipe preenchidas', 'Contrato enviado', 'Cliente fechado','Cliente perdido / declinado') then 1 else 0 end) as totalfechados


    FROM cte_fim_de_funil
    where 1=1
    group by 1,2
    order by 1
)
select dtconversao
      ,pais
      , cast(fimdefunil as float)/cast(totalfechados as float) as conversao
from cte_table_2
where fimdefunil <> 0 and
      totalfechados <> 0
group by 1,2,3
order by 1


