# -*- coding: utf-8 -*-
"""
Created on Tue Aug  9 23:37:57 2022

@author: diogo
"""

from dbtmetabase.models.interface import MetabaseInterface, DbtInterface

# Instantiate Metabase interface
metabase = MetabaseInterface(
    host='metabase.zigpay.com.br',
    user='dadostech@zigpay.com.br',
    password='a123b456c7@',
    database='Lakehouse'
)


schemas = ['rfd', 'finance', 'data', 'legal', 'logistic', 'metabase', 'operation', 'people', 'sales']
for schema in schemas:
    # schema = schemas[0]
    # Instantiate dbt interface
    dbt = DbtInterface(
        manifest_path='../src/target/manifest.json',
        database='lakehouse_prd',
        schema=schema,
    )

    # Load models
    dbt_models, aliases = dbt.read_models()

    # Parse exposures from Metabase into dbt schema yml
    metabase.client.extract_exposures(
        models=dbt_models,
        output_path='../src/models/metabase/exposures/',
        output_name=schema + '_exposures',
    )

    # Propagate models to Metabase
    # metabase.client.export_models(
    #     database=metabase.database,
    #     models=dbt_models,
    #     aliases=aliases,
    # )
