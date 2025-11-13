import duckdb

con = duckdb.connect(database='data_to_csv.duckdb')

con.execute("""
COPY (
  SELECT *
  FROM read_parquet('yellow_tripdata_2025-01.parquet')
)
TO 'yellow_tripdata_2025-01.csv'
(FORMAT CSV, HEADER, DATEFORMAT '%Y-%m-%d %H:%M:%S');
""")

con.close()
print("Export complete — yellow_tripdata_2025-01.csv created!")
