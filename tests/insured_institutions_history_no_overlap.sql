-- 1 つの医療機関コードの期間は重ならない
SELECT medical_institution_code
FROM (
    SELECT medical_institution_code, listed_from, listed_to,
        lead(listed_from) OVER (PARTITION BY medical_institution_code ORDER BY listed_from) AS next_from
    FROM {{ ref('insured_institutions_history') }}
)
WHERE listed_to <= listed_from OR (next_from IS NOT NULL AND (listed_to IS NULL OR next_from < listed_to))
