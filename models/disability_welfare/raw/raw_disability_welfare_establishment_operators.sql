select *
from read_json(
    '.queria/disability_welfare_establishment_operators.ndjson',
    format='newline_delimited',
    columns={
        'observed_on': 'VARCHAR',
        'service_code': 'VARCHAR',
        'service_type': 'VARCHAR',
        'establishment_number': 'VARCHAR',
        'name': 'VARCHAR',
        'address': 'VARCHAR',
        'corporate_name': 'VARCHAR',
        'reported_legal_entity_number': 'VARCHAR',
        'source_url': 'VARCHAR',
        'source_sha256': 'VARCHAR'
    }
)
