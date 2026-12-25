{# NDB オープンデータ 処方薬の都道府県別の数量。1 行 = 品目 × 都道府県 #}

select * from read_parquet('.queria/drugs_prescriptions_by_prefecture.parquet')
