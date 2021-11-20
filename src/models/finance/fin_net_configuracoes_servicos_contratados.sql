select *
from {{source('spectrum','lnd_net_configuracoes_servicos_contratados')}}
where (partition_0 + '-' + partition_1 + '-' + partition_2)::date = (
    select max((partition_0 + '-' + partition_1 + '-' + partition_2)::date) from {{source('spectrum','lnd_net_configuracoes_servicos_contratados')}}
    )
