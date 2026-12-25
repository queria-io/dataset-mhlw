{# NDB オープンデータ 処方薬の性・年齢階級別の数量。1 行 = 品目 × 性 × 年齢階級 #}

select * from read_parquet('.queria/drugs_prescriptions_by_sex_and_age.parquet')
