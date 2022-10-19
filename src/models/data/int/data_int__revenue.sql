with cte_faturamento as (
select
	   ffp.codcontrato,
       ffp.codevento,
       ffp.formapagamento,
       ffp.codsessao,
       ffp.origem,
       metabase.calendario.ano || ' - ' ||metabase.calendario.mes || ' - ' || metabase.calendario.semana as ano_semana,
       ffp.datareferencia,
       fnc.tipoadquirencia,
       fnc.ufevento,
       fnc.evento,
       'venda_fat' as tipo_faturamento,
       sum(ffp.valor) as valor
from finance.fin_net_faturamento_forma_pagamento ffp
left join finance.fin_net_contratos fnc
    on fnc.codevento = ffp.codevento
left join metabase.calendario
	on ffp.datareferencia = metabase.calendario."date"
	where 1 = 1
    and ffp.formapagamento <> 'Cartão Mifare'
    and considerafaturamento = 1
group by ffp.codcontrato,
    ffp.codevento,
    ffp.formapagamento,
    ffp.codsessao, ffp.origem,
    ffp.datareferencia,
    metabase.calendario.ano,
    metabase.calendario.mes,
    metabase.calendario.semana,
    fnc.tipoadquirencia,
    fnc.ufevento,
    fnc.evento
having sum(ffp.valor) > 0
union all
select
	null as codcontrato,
	fnca.codigoevento as codevento,
	fnca.formapagamento,
	fnca.codsessao,
    null as origem,	
    metabase.calendario.ano || ' - ' ||metabase.calendario.mes || ' - ' || metabase.calendario.semana as ano_semana,
	fnca.datareferencia ,
	null as tipoadquirencia,
    null as ufevento,
    fnca.evento,
    'venda_avulsa' as tipo_faturamento,	
    sum(fnca.valor) as valor
from finance.fin_net_conferencia_adquirencia fnca
left join metabase.calendario
on fnca.datareferencia = metabase.calendario.date
where  1 = 1
and fnca.operacao = 'VENDA AVULSA'
group by
	fnca.codigoevento,
	fnca.formapagamento,
    fnca.codsessao,
	metabase.calendario.ano,
    metabase.calendario.mes,
	metabase.calendario.semana ,
	fnca.datareferencia ,
 	fnca.evento
	)
	
	
select
    cte_faturamento.codcontrato,
    cte_faturamento.codevento,
    cte_faturamento.formapagamento,
    cte_faturamento.codsessao,
    cte_faturamento.origem,
    cte_faturamento.ano_semana,
    cte_faturamento.datareferencia,
    cte_faturamento.tipoadquirencia,
    cte_faturamento.ufevento,
    cte_faturamento.evento,
    cte_faturamento.tipo_faturamento,    
    cte_faturamento.valor,
      case
	    when cte_faturamento.formapagamento in (
	    'Cartão Cred./Deb.',
		'Cielo Crédito',
		'Cielo Débito',
		'Crédito GetNet',
		'Crédito PagNet',
		'Débito GetNet',
		'Débito PagNet',
		'Na Praia',
		'Pagamento Online',
		'Pago no Local com Cartão',
		'PIC PAY') then  'Adq Cliente'
	   
	    when cte_faturamento.formapagamento in ('Cartao Credito')
	    then 'TPV Credito'
	   
	    when cte_faturamento.formapagamento in ('Cartao Debito')
	    then 'TPV Debito'
	   
	     when cte_faturamento.formapagamento in ('Dinheiro' ,'Efectivo')
	    then 'TPV Dinheiro'
	   
	     when cte_faturamento.formapagamento in ('PIX')
	    then 'TPV Pix'
	   
	     when cte_faturamento.formapagamento in ('Voucher', 'Voucher Promotor')
	    then 'Voucher'
	    else cte_faturamento.formapagamento
    end  as de_para_netPDV_Agrupamento
from
		cte_faturamento