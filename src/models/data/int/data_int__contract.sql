{{
    config(
        enabled=true
    )
}}
with cte_revenue as (
select distinct finance.fin_net_contratos.codevento,
data.data_int__revenue.ano_semana,
finance.fin_net_contratos.codcontrato,
finance.fin_net_contratos.codcliente,
data_int__revenue.de_para_netPDV_Agrupamento,
cliente,
documentocliente,
representantelegal,
emailrepresentantelegal,
telefonerepresentantelegal,
representantecomercial,
emailrepresentantecomercial,
telefonerepresentantecomercial,
representantefinanceiro,
emailrepresentantefinanceiro,
telefonerepresentantefinanceiro,
representanteoperacional,
emailrepresentanteoperacional,
telefonerepresentanteoperacional,
codsituacaocontrato,
situacaocontrato,
iniciocontrato,
terminocontrato,
finance.fin_net_contratos.evento,
tipoevento,
finance.fin_net_contratos.ufevento,
municipioevento,
paisevento,
modelo,
finance.fin_net_contratos.tipoadquirencia,
tipooperacaoevento,
eventofazreembolso,
reembolsoevento,
reembolsoonline,
reembolsopaypal,
reembolsoformulario,
finder,
observacoes,
informacoesoperacionais,
informacoesfinanceiro,
banco,
codbanco,
tipoconta,
agencia,
conta,
digito,
documentoconta,
razaosocialconta,
chavepix,
repasseautomatico,
modulocontrato,
periodicidadefaturamento,
produto,
sum (data.data_int__revenue.valor) as total	
from finance.fin_net_contratos
full join data.data_int__revenue
on finance.fin_net_contratos.codevento = data.data_int__revenue.codevento
group by
finance.fin_net_contratos.codevento,
finance.fin_net_contratos.codcontrato,
finance.fin_net_contratos.codcliente,
cliente,
documentocliente,
representantelegal,
emailrepresentantelegal,
telefonerepresentantelegal,
representantecomercial,
emailrepresentantecomercial,
telefonerepresentantecomercial,
representantefinanceiro,
emailrepresentantefinanceiro,
telefonerepresentantefinanceiro,
representanteoperacional,
emailrepresentanteoperacional,
telefonerepresentanteoperacional,
codsituacaocontrato,
situacaocontrato,
iniciocontrato,
terminocontrato,
finance.fin_net_contratos.evento,
tipoevento,
finance.fin_net_contratos.ufevento,
municipioevento,
paisevento,
modelo,
finance.fin_net_contratos.tipoadquirencia,
tipooperacaoevento,
eventofazreembolso,
reembolsoevento,
reembolsoonline,
reembolsopaypal,
reembolsoformulario,
finder,
observacoes,
informacoesoperacionais,
informacoesfinanceiro,
banco,
codbanco,
tipoconta,
agencia,
conta,
digito,
documentoconta,
razaosocialconta,
chavepix,
repasseautomatico,
modulocontrato,
periodicidadefaturamento,
produto,
data.data_int__revenue.ano_semana,
data.data_int__revenue.formapagamento,
data_int__revenue.de_para_netPDV_Agrupamento
order by cliente, ano_semana
)
, cte_fat as (
select *
from cte_revenue
pivot (
sum(total) for de_para_netPDV_Agrupamento in
    ('TPV Credito',
    'TPV Debito',
    'TPV Pix',
    'Credito avulso',
    'Debito avulso',
    'Pix avulso',
    'TPV Dinheiro',
    'Adq Cliente',
    'Outros'
     ))
    
), cte_taxas as (
select	  
      cte_fat.codevento,
      cte_fat.codcontrato,
      cte_fat.ano_semana,
      sum("taxa de crédito (%)") as "taxa_de_credito",
      sum("% de antecipação") as "% de antecipação",
      sum("Taxa de Débito (%)") as "Taxa de Débito (%)",   
	  sum("Taxa App") as "Taxa App" ,  
	  sum("Taxa Pix (%)") as "Taxa Pix (%)",
	  sum("Fee") as "Fee"
from
	  cte_fat
left join
	  data.data_int__revenue_fee
on
	  cte_fat.codevento = data.data_int__revenue_fee.codevento
and
	 cte_fat.codcontrato = data.data_int__revenue_fee.codcontrato

group by
      cte_fat.codevento,
      cte_fat.codcontrato,      
      cte_fat.ano_semana
      
), cte_calculo_fat_fee as (
      select cte_fat.* ,
      cte_taxas."taxa_de_credito",
    round((coalesce(cte_fat."TPV Credito",0) + coalesce (cte_fat."Credito avulso",0))    
    * (cte_taxas."taxa_de_credito"/100.00),2) as valor_cartao_credito , 
    
    /* cte_taxas."taxa_de_credito",
    round((coalesce(cte_fat."TPV Credito",0) + coalesce (cte_fat."Credito avulso",0))    
    * (cte_taxas."taxa_de_credito"/100.00),2) as valor_taxa_antecipacao ,          
    */
    
    cte_taxas."Taxa de Débito (%)",
    round((coalesce(cte_fat."TPV Debito",0) + coalesce (cte_fat."Debito avulso",0))    
    * (cte_taxas."Taxa de Débito (%)"/100.00),2) as valor_cartao_debito ,
    
     /* cte_taxas."taxa_de_credito",
    round((coalesce(cte_fat."TPV Credito",0) + coalesce (cte_fat."Credito avulso",0))    
    * (cte_taxas."taxa_de_credito"/100.00),2) as valor_taxa_appzig ,          
    */
    
    cte_taxas."Taxa Pix (%)",
    round((coalesce(cte_fat."TPV Pix",0) + coalesce (cte_fat."Pix avulso",0))    
    * (cte_taxas."Taxa Pix (%)"/100.00),2) as valor_taxa_pix, 
    
    
    cte_taxas."Fee",
    round((coalesce("TPV Credito",0) +
    coalesce("TPV Debito",0)+ 
    coalesce("TPV Pix",0) + 
    --coalesce("Credito avulso",0) +
    --coalesce("Debito avulso",0) +
    --coalesce("Pix avulso",0) +
    coalesce("TPV Dinheiro",0) +
    coalesce("Adq Cliente",0) +
    coalesce("Outros",0)) * (cte_taxas."Fee"/100.00) ,2) as valor_fee
   
   /*
    
    cte_fat."TPV Debito" * cte_taxas."Taxa de Débito (%)" as valor_cartao_debito, 
    cte_fat."TPV Pix" * cte_taxas."Taxa Pix (%)" as valor_Pix,
    cte_fat."Credito avulso" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    cte_fat."Debito avulso" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    cte_fat."Pix avulso" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    cte_fat."TPV Dinheiro" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    cte_fat."Adq Cliente" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    cte_fat."Outros" * cte_taxas."taxa_de_credito" as valor_cartao_credito,
    */
      from cte_fat    
      join cte_taxas
   on
	  cte_fat.codevento = cte_taxas.codevento
and
	 cte_fat.codcontrato = cte_taxas.codcontrato
and  cte_fat.ano_semana = cte_taxas.ano_semana
 
      --where
	 -- cte_fat.codevento = 12934
--and	 
		--cte_fat.ano_semana = '2022 - 10 - 41' 
)
select *
from cte_calculo_fat_fee