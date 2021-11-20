select *
from {{source('spectrum','lnd_net_contratos')}}
where (partition_0 + '-' + partition_1 + '-' + partition_2)::date = (
    select max((partition_0 + '-' + partition_1 + '-' + partition_2)::date) from {{source('spectrum','lnd_net_contratos')}}
    )
