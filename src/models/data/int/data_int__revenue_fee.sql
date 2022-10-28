with cte_fee as (
     select fncsc.codevento,
    fncsc.codcontrato,
    fncsc.codservico,
    fncsc.servico,
    fncsc.tipocobrancaservico,
    fncsc.valorreferencia,
    fncsc.valorinicial,
    fncsc.valorfinal,
    fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico as chave,
    fncsc.dms_timestamp,
    --row_number
    cast (case
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '14AdquirenciaTaxa Antecipacao' ,
        '39Antecipação de recebíveisPercentual' ,
        '54AntecipaçãoPercentual'
    ) then '% de antecipação'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '48Taxa SegmentadaPercentual',
        '13Recarga AntecipadaTaxa Administracao',
        '1Percentual de Remuneração Sem AdquirênciaPercentual',
        '36Percentual de Remuneração Sem AdquirênciaPercentual',
        '41Taxa de AdministraçãoPercentual',
        '47Taxa ÚnicaPercentual',
        '50Taxa SistemaPercentual'
     ) then 'Fee'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '61ResíduoTaxa sobre Resíduo',
        '6Saldo ResidualPercentual'
     ) then '% Retido'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '16Cartão Mifare PersonalizadoValor Unitario NetPDV Comodado (CARTÃO)',
        '16Cartão Mifare PersonalizadoValor Unitario NetPDV Comodado (PULSEIRA)',
        '63Comodato TagTag Comodato: Qtd Tags Previstas (Pré-Pago)',
        '63Comodato TagTag Comodato: Valor (Pré-Pago)',
        '63Comodato TagTag Comodato: Valor Devolução (Pré-Pago)',
        '9Cartão Mifare DefaultQtd NetPDV Comodato(PULSEIRA)',
        '9Cartão Mifare DefaultValor Unitario NetPDV Comodato (PULSEIRA)'
     ) then 'Ativação'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '66OperadoresDiaria Operacao (Head) - Responsavel: Cliente'
     ) then 'Head'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '18Alimentação EquipeValor Consultor',
        '18Alimentação EquipeValor Supervisor'
     ) then 'Logistica, Alimentação'
      when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '52Mínimo GarantidoValor'
     ) then 'Minimo Garantido'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '13Recarga AntecipadaTaxa Reembolso',
        '14AdquirenciaQtd Dias Num Logico',
        '14AdquirenciaTaxa Parcelamento',
        '62ReembolsoReembolso Físico - Taxa PIX:',
        '62ReembolsoReembolso Físico - Taxa TED/DOC:',
        '62ReembolsoReembolso Online - Taxa:'
     ) then 'NA'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '25Emissão de Nota FiscalValor',
        '75Nota Fiscal EmitidaValor'
    ) then 'NF Gerada'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '61ResíduoValidade Recarga (Dias)',
        '6Saldo ResidualQtd Dias Carencia'
    ) then 'Residuo Retido'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '8Setup de equipamentosValor Setup SmartPOS'
    ) then 'Setup'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '11Equipe técnicaValor Supervisor',
        '66OperadoresDiaria Operacao (Supervisor) - Responsavel: Cliente'
    ) then 'Supevisor'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '57AppPercentual'
    ) then  'Taxa App'
   when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '14AdquirenciaTaxa Credito',
        '48Taxa SegmentadaTaxa Credito',
        '60Recarga AntecipadaTaxa Crédito'
    ) then 'Taxa de Crédito (%)'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '14AdquirenciaTaxa Debito',
        '48Taxa SegmentadaTaxa Débito'
    ) then 'Taxa de Débito (%)'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '45PIX OnlinePercentual',
        '46PIX EquipamentoPercentual',
        '48Taxa SegmentadaTaxa PIX',
        '60Recarga AntecipadaTaxa PIX'
    ) then  'Taxa Pix (%)'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '51Tags AtivadasValor Tag Ativada'
    ) then  'Unidade Por Conta Casshless'
     when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '11Equipe técnicaPercentual Equipe Tecnica',
        '11Equipe técnicaValor Tecnico Diaria',
        '66OperadoresDiaria Operacao (Consultor) - Responsavel: Cliente',
        '66OperadoresDiaria Operacao (Técnico) - Responsavel: Cliente'
    ) then 'Valor Operador'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '23Impressão na CozinhaValor',
        '2Locação POSPercentual',
        '37Locação de terminal de impressãoValor',
        '3Locação POS com AdquirênciaPercentual',
        '4Locação POS MENSALPercentual',
        '52Mínimo GarantidoValor (Por Máquina)',
        '56Aluguel MáquinaValor por Máquina (Cobrança Diário)',
        '56Aluguel MáquinaValor por Máquina (Cobrança Mensal)',
        '5Locação POS com Adquirência MENSALPercentual'
    ) then 'Valor Un.'
    when  fncsc.codservico || fncsc.servico || fncsc.tipocobrancaservico in (
        '10Pulseira MifareQtd - Tecido - Comodato',
        '10Pulseira MifareQtd - Tecido - Venda',
        '10Pulseira MifareValor - Tecido - Comodato',
        '10Pulseira MifareValor - Tecido - Venda',
        '16Cartão Mifare PersonalizadoQtd NetPDV Comodado (CARTÃO)',
        '16Cartão Mifare PersonalizadoQtd NetPDV Comodado (PULSEIRA)',
        '64Venda TagQuantidade Tag Vendida (Personalizado)',
        '64Venda TagValor Tag Vendida (Personalizado)'
    ) then 'Venda de Cartões'
    Else 'VALIDAR'
    end as varchar(max)) as de_para_net_cobranças,
    row_number () over (partition by codevento, servico, tipocobrancaservico order by dms_timestamp desc) as rnk
from finance.fin_net_configuracoes_servicos_contratados fncsc
where fncsc.codevento in (select distinct codevento
from finance.fin_net_faturamento_forma_pagamento
group by codevento
having sum(valor)>0)
group by fncsc.codevento,
    fncsc.codcontrato,
    fncsc.codservico,
    fncsc.servico,
    fncsc.tipocobrancaservico,
    fncsc.valorreferencia,
    fncsc.valorinicial,
    fncsc.valorfinal,
    fncsc.codservico,
    fncsc.servico,
    fncsc.tipocobrancaservico,
    fncsc.dms_timestamp
)
SELECT *
FROM
(
  SELECT *
  FROM cte_fee where rnk = 1 
)
PIVOT
(
  sum(valorreferencia)
  FOR de_para_net_cobranças IN (
    'Taxa de Crédito (%)',
    '% de antecipação',
    'Taxa de Débito (%)',
    'Taxa App',
    'Taxa Pix (%)',
    'Fee',
     -- verificar esses abaixo
    '% Retido',
    'Venda de Cartões',
    'Supevisor',
    'Residuo Retido',
    'NF Gerada',
    'Unidade Por Conta Casshless',
    'Valor Un.',
    'Ativação',
    'Minimo Garantido',
    'VALIDAR',
    'Logistica, Alimentação',
    'Setup',
    'NA',
    'Valor Operador',
    'Head'
     )
)