from sqlalchemy import create_engine, text

def load_to_postgresql(df, table_name, engine):
    """
    Append new rows to the PostgreSQL raw table using row_hash.
    """
    if not df.empty:
        df.to_sql(
            name=table_name,
            con=engine,
            if_exists='append',
            index=False,
            schema='raw'
        )
        print(f"{len(df)} new rows loaded into raw.{table_name}")
    else:
        print(f"No new rows for raw.{table_name}")

# def load_to_postgresql(df, table_name, engine, key_columns):
#     """
#     Load dataframe to PostgreSQL with hash-based upsert.
    
#     df: pandas DataFrame
#     table_name: str, table in 'raw' schema
#     engine: SQLAlchemy engine
#     key_columns: list of columns that define the primary key
#     """
#     # 1️⃣ Generate column list
#     columns = df.columns.tolist()
    
#     # 2️⃣ Prepare INSERT INTO ... ON CONFLICT SQL
#     insert_cols = ", ".join(columns)
#     insert_vals = ", ".join([f":{col}" for col in columns])
    
#     # Prepare conflict target (primary key columns)
#     conflict_cols = ", ".join(key_columns)
    
#     # Prepare SET clause for updates
#     update_cols = ", ".join([f"{col} = EXCLUDED.{col}" for col in columns if col not in key_columns])
    
#     sql = f"""
#     INSERT INTO raw.{table_name} ({insert_cols})
#     VALUES ({insert_vals})
#     ON CONFLICT ({conflict_cols})
#     DO UPDATE SET {update_cols};
#     """
    
#     # 3️⃣ Execute for all rows
#     with engine.connect() as conn:
#         conn.execute(text(sql), df.to_dict(orient="records"))
#         conn.commit()
    
#     print(f"{table_name}: {len(df)} rows upserted successfully.")

