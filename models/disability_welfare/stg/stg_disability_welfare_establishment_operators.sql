select
    * exclude (observed_on, reported_legal_entity_number),
    cast(observed_on as date) as observed_on,
    {{ valid_legal_entity_number('reported_legal_entity_number') }} as legal_entity_number
from {{ ref('raw_disability_welfare_establishment_operators') }}
