#Fetching existing hashes from the database
import pandas as pd
from sqlalchemy import text

def fetch_existing_hashes(engine, table_name):
    query= text(f"""
                SELECT row_hash FROM raw.{table_name};""")
    return pd.read_sql(query, engine)['row_hash'].tolist()
    
    