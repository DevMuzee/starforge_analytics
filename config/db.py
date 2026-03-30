import os
from sqlalchemy import create_engine
from dotenv import load_dotenv

# Load environment variables from .env
load_dotenv()

def get_engine():
    """
        Create and return a SQLAlchemy engine using environment variables.
    """
    user = os.getenv('PG_USER')
    password = os.getenv('PG_PASSWORD')
    host = os.getenv('PG_HOST')
    port = os.getenv('PG_PORT')
    db_name = os.getenv('PG_DBNAME')

    if not all([user, password, host, port, db_name]):
        raise ValueError("Missing database environment variables.")

    database_url = f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db_name}"
    engine = create_engine(database_url)
    return engine
