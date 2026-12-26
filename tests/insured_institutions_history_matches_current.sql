-- 最新の一覧の医療機関コードは、名称の同じ、続いている期間（listed_to が NULL）をちょうど 1 つ持つ
SELECT coalesce(h.medical_institution_code, i.medical_institution_code) AS medical_institution_code
FROM (
    SELECT medical_institution_code, any_value(name) AS name, count(*) AS periods
    FROM {{ ref('insured_institutions_history') }}
    WHERE listed_to IS NULL
    GROUP BY medical_institution_code
) AS h
FULL JOIN {{ ref('insured_institutions') }} AS i USING (medical_institution_code)
WHERE h.name IS DISTINCT FROM i.name OR h.periods <> 1
