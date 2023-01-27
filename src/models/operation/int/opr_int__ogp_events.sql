with cte_pipe as (
select 
		*,
		row_number() over(partition by cod_contrato order by modified desc) as rnk		
from
		{{ref('sal_lst_pipe_eventos')}}
where
		cod_contrato is not null
)

,pipe_final as (
select
		*
from
		cte_pipe
where
		rnk = 1
)
,cte_int as (
select
		opr_csv_ogp_events.*,
		fin_net_contratos.codcontrato as contrato,
		coalesce
				(pipe_final.qtd_de_dias_de_evento, opr_csv_aux_ogp_events.dias_evento) as dias_evento,
		coalesce
				(pipe_final.publico_por_dia, opr_csv_aux_ogp_events.publico_estimado) as publico_dia,
		coalesce
				(pipe_final.qtd_de_smartpos, opr_csv_aux_ogp_events.terminais) as qtd_smart_pos
from
		{{ref('opr_csv_ogp_events')}}
left join
		{{ref('fin_net_contratos')}}
on
		fin_net_contratos.codevento::text = opr_csv_ogp_events.place_id::text
left join 
		pipe_final
on
		fin_net_contratos.codcontrato = pipe_final.cod_contrato
left join
		{{ref('opr_csv_aux_ogp_events')}}
on
		opr_csv_aux_ogp_events.codcontrato::text = fin_net_contratos.codcontrato::text
--where
		--cte_pipe.rnk = 1
order by
		event_slug
)
,cte_last_value as (
select 
		event_name,
		place_id,
		event_slug,
		contrato,
		coalesce(
				dias_evento, last_value(dias_evento ignore nulls) over (partition by event_slug order by dias_evento asc rows unbounded preceding)) as dias_evento,
		coalesce(
				publico_dia, last_value(publico_dia ignore nulls) over (partition by event_slug order by publico_dia asc rows unbounded preceding)) as publico_dia,
		coalesce(
				qtd_smart_pos, last_value(qtd_smart_pos ignore nulls) over (partition by event_slug order by qtd_smart_pos asc rows unbounded preceding)) as qtd_smart_pos
from
		cte_int
)
,slug_maxes as (
select
		event_slug,
		max(dias_evento) as dias_evento,
		max(publico_dia) as publico_dia,
		max(qtd_smart_pos) as qtd_smart_pos
from
		cte_last_value
		group by 1
)
select
		event_name,
		place_id,
		cte_last_value.event_slug,
		contrato,
		slug_maxes.dias_evento,
		slug_maxes.publico_dia,
		slug_maxes.qtd_smart_pos
from
		cte_last_value
join
		slug_maxes
on
		slug_maxes.event_slug = cte_last_value.event_slug
order by 
		event_slug