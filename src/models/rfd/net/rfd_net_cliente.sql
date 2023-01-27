{{
    config(
        materialized='view',
        unique_key='intcodigocliente',
        bind=False,
        tags=["netpdv"]
    )
}}

{{
    lambda_union(
        historical_relation=ref(this.name ~ '__historical'),
        model_sql=rfd_net_cliente__sql()
    )
}}