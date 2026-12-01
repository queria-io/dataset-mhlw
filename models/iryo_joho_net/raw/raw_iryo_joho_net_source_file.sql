{{ config(materialized='table') }}

{{ source_file_raw('iryo_joho_net') }}
