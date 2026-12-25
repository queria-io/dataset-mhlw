{# 薬価基準収載品目リストの生データ。drugs.py が 4 つの Excel を 1 つにまとめた、1 行 = 1 品目 #}

select * from read_parquet('.queria/drugs_price_list.parquet')
