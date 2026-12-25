{# NDB オープンデータ 処方薬の品目と総計。1 行 = 剤形の区分 × 外来・入院の別 × 医薬品コード #}

select * from read_parquet('.queria/drugs_prescriptions.parquet')
