# Adaptive CVOPT for Approximate Query Processing

This project evaluates three sampling strategies for Approximate Query Processing (AQP) on the **NYC Yellow Taxi** dataset:

- **Bernoulli Sampling**
- **CVOPT Sampling**
- **Adaptive CVOPT (improved method)**

The goal is to develop our own Adaptive CVOPT method and compare accuracy, error behavior, and performance across these sampling strategies.

## Dataset

**NYC Yellow Taxi Trip Data — January 2025 (~1.1M rows)**  
Download from the official NYC TLC website:  
https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page

After downloading the **Parquet** file:

1. Move it into the directory:  
   `adaptive-cvopt/python/`
2. Run `data_to_csv.py` to convert the Parquet file into CSV format for PostgreSQL ingestion.

## How to Reproduce the Experiments

After converting the dataset to CSV, open **pgAdmin** and execute all SQL files in the following order (each in its own tab):

1. **drop.sql**
2. **schema.sql**
3. Import the CSV data file into the trips table.  
    - enable headers
    - set escape to "
4. **exact_baseline.sql**
5. **bernoulli_baseline.sql**
6. **cvopt_baseline.sql**
7. **adaptive_cvopt.sql**
8. **compare_payment.sql**
9. **performance.sql** 
    - Individually select and execute each query in the file

## Outputs

- All SQL outputs were manually exported from pgAdmin to CSV files and stored under:  
  **`results/error`** and **`results/speed`**
- Each Python comparison script generates its corresponding plot from the CSV results.  
  Output plot images are also saved inside **`results/plots`**.

## Contributors

- **Cameron Estridge**
- **Nathan Hafley**
- **Hayden Ernst**
