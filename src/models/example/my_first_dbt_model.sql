-- Options are view and table
{{ config(materialized='table') }}


SELECT COUNT(*), affiliation_id FROM affiliations_events GROUP BY affiliation_id
