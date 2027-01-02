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
from {{ ref('stg_long_term_care_establishment_operators') }}
