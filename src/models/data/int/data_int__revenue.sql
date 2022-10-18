with cte_faturamento as (
select 
	   ffp.codcontrato,
       ffp.codevento,       
       ffp.formapagamento,
       ffp.codsessao,
       ffp.origem,
       metabase.calendario.ano || ' - ' || metabase.calendario.semana as ano_semana ,
       ffp.datareferencia,
       fnc.tipoadquirencia,
       fnc.ufevento,
       fnc.evento,
       sum(ffp.valor)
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
    metabase.calendario.semana,
    fnc.tipoadquirencia,
    fnc.ufevento, 
    fnc.evento
having sum(ffp.valor) > 0
 
union all

select 
	null as codcontrato,
	fnca.codigoevento,
	fnca.formapagamento,
	fnca.codsessao,
    null as origem,	
    metabase.calendario.ano || ' - ' || metabase.calendario.semana as ano_semana ,
	fnca.datareferencia , 
	null as tipoadquirencia,      
    null as ufevento,
    fnca.evento, 	
    sum(fnca.valor)
from finance.fin_net_conferencia_adquirencia fnca
left join metabase.calendario
on fnca.datareferencia = metabase.calendario.date  
where  1 = 1
and fnca.operacao = 'VENDA AVULSA'
group by
	fnca.codigoevento,
	fnca.formapagamento,
    fnca.codsessao	
	metabase.calendario.ano,
	metabase.calendario.semana ,
	fnca.datareferencia ,
 	fnca.evento 	
	)	
select *
from cte_faturamento