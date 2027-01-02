select
    observed_on,
    service_code,
    service_type,
    establishment_number,
    name,
    address,
    corporate_name,
    legal_entity_number,
    source_url,
    source_sha256
from {{ ref('stg_disability_welfare_establishment_operators') }}
