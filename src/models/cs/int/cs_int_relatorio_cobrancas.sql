{{
    config(
        enabled=true
    )
}}



with cte_table as (select
	rfd.rfd_zig_locations."name" as Polo
	,rfd.rfd_places."name" as Casa
	,coalesce(rfd.rfd_financial_charges."name", 'Sem título') as Titulo
--,rfd_financial_charge_configs."recurrence" as Recorrencia
	,case rfd_financial_charge_configs."recurrence"
	when 'event' then 'evento'
	when 'monthly' then 'mensal'
	end as Recorrencia
	,rfd_financial_charge_configs."validsince" as Começo_Cobranca
	,rfd_financial_charge_configs."validuntil" as Fim_Cobranca
	,rfd_financial_charge_configs."value"::float/100 as Valor
--,rfd.rfd_financial_charges."category" as Categoria
	,case rfd_financial_charges."category" 
	when 'equipmentsRental' then 'Aluguel_de_Equipamentos'
	when 'wifiAssistance' then 'Assistencia_Wifi' 
	end as Categoria,
	'Titulo' as Tipo,
	rfd_financial_charges."createdby" as createdby
	from {{ref('rfd_places')}}
join {{ref('rfd_zig_locations')}} on rfd_places.ziglocationid = rfd_zig_locations.id
join {{ref('rfd_financial_charges')}} on rfd_places.id = rfd_financial_charges.placeid
join {{ref('rfd_financial_charge_configs')}} on rfd.rfd_financial_charges.configid = rfd_financial_charge_configs.id
where not rfd.rfd_places.isdeleted and not rfd.rfd_zig_locations.isdeleted and not rfd.rfd_financial_charges.isdeleted 

union all
select
	rfd.rfd_zig_locations.name 
	,rfd.rfd_places.name 
	,rfd.rfd_financial_adjusts.obs 
	,'Ajuste' 
	,rfd.rfd_financial_adjusts."date"  
	,null
	,rfd.rfd_financial_adjusts.value::float/100
	--,rfd.rfd_financial_adjusts."category"
	,case rfd.rfd_financial_adjusts."category"
	when 'balanceAdjustment' then 'ajuste_saldo'
	when 'zigDevicePurchase' then 'compra_dispositivo_zig'
	when 'paymentsTax' then 'pagamentos_imposto'
	when 'withdraw' then 'retirar'
	when 'zigFee' then 'taxa_zig'
	when 'reimbursements' then 'reembolso'
	when 'systemSetup' then 'configuracao_sistema'
	when 'generalZigMachineTax' then 'imposto_geral_sobre_maquinazig'
	when 'bonifications' then 'bonificacao'
	when 'wifiAssistance' then 'Assistencia_Wifi'
	when 'equipmentsPurchase' then 'compra_equipamentos'
	when 'notUsedRecharges' then 'recargas_nao_usadas'
	when 'cardActivations' then 'ativacao_de_cartao'
	when 'totenRental' then 'aluguel_totem'
	when 'genericOperationsFee' then 'taxa_operacoes'
	when 'posTax' then 'imposto_pos'
	when 'operatorFee' then 'taxa_operador'
	when 'payments' then 'pagamentos'
	when 'genericServices' then 'servicos_genericos'
	when 'equipmentsMaintenance' then 'manutencao_equipamento'
	when 'anticipationFee' then 'taxa_atencipacao'
	when 'equipmentsRental' then 'aluguel_equipamentos'
	when 'expiredRecharges' then 'recargas_expiradas'
	when 'generalZigMachineTPV' then 'maquina_zig_geralTPV'
	when 'totemFee' then 'taxa_totem'
	when 'advanceFee' then 'taxa_adiantamento'
	end as Categoria,
	'Ajustes', 
	rfd_financial_adjusts."createdby" as createdby
	From {{ref('rfd_financial_adjusts')}} 
join {{ref('rfd_places')}} on rfd.rfd_places.id = rfd.rfd_financial_adjusts.placeid
join {{ref('rfd_zig_locations')}} on rfd.rfd_zig_locations.id = rfd.rfd_places.ziglocationid
where not rfd.rfd_financial_adjusts.isdeleted


)


select cte_table.*,
        coalesce(coalesce(rfd_admins.name, rfd_employees.name),cte_table.createdby) as name

        
from cte_table
left join {{ ref('rfd_admins')}}
on rfd_admins.id = cte_table.createdby
left join {{ ref('rfd_employees')}}
on rfd_employees.id = cte_table.createdby
                where 1=1 