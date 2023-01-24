{{
    config(
        materialized='view',
        unique_key='codevento',
        bind=False
    )
}}

{{
    lambda_union(
        historical_relation=ref(this.name ~ '__historical'),
        model_sql=fin_net_contratos__sql()
    )
}}