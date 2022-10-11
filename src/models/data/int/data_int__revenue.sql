select ffp.codcontrato,
       ffp.codevento,
       ffp.formapagamento,
       ffp.codsessao,
       ffp.origem,
       ffp.datareferencia,
       fnc.tipoadquirencia,
       fnc.ufevento,
       fnc.evento,
       sum(ffp.valor)
from finance.fin_net_faturamento_forma_pagamento ffp
left join finance.fin_net_contratos fnc
    on fnc.codevento = ffp.codevento
where 1 = 1
    --and ffp.datareferencia between '2022-09-19' and '2022-09-25'
    and ffp.formapagamento <> 'Cartão Mifare' 
    and considerafaturamento = 1
group by ffp.codcontrato,
    ffp.codevento,
    ffp.formapagamento, 
    ffp.codsessao, ffp.origem, 
    ffp.datareferencia,
    fnc.tipoadquirencia,
    fnc.ufevento, 
    fnc.evento
having sum(ffp.valor) > 0