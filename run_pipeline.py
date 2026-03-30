def run_pipeline():
    import yaml
    from config.db import get_engine
    from etl.extract.extract_excel import extract_excel
    from etl.transform.transform_excel import apply_column_contract
    from etl.loader.load_excel import load_to_postgresql
    from etl.transform.hash_generator import generate_row_hash
    from etl.transform.incremental_filter import filter_new_row_hash
    from etl.utils.db_helpers import fetch_existing_hashes
    from etl.mart.refresh_mart_tables import refresh_mart_tables

    # Initialize database engine
    engine = get_engine()

    # Load column contracts
    with open('config/column_contracts.yaml') as file:
        contracts = yaml.safe_load(file)

    #Process each sheet as per contracts
    for sheet, config in contracts.items():
        print(f"Processing sheet: {sheet}")

        #1. Extract
        df= extract_excel('data/raw_source.xlsx', sheet)

        #2. Transform (Column selection & cleaning)
        df= apply_column_contract(df, config['columns'])

        #3. Generate row hashes for incremental detection
        df_hashed= generate_row_hash(df, config['hash_columns'])

        #4. Fetch existing hashes from the database
        existing_hashes= fetch_existing_hashes(engine, table_name=config['table'])

        #5. Filter only new or changed rows
        df_filtered= filter_new_row_hash(df_hashed, existing_hashes)

        #6. Load incrementally to PostgreSQL
        if not df_filtered.empty:
            load_to_postgresql(df=df_filtered, table_name=config['table'], engine=engine)
            print(f"{sheet}: {len(df_filtered)} new rows loaded")
        else:
            print(f"{sheet}: no new data")

    # Run RAW MART REFRESH AFTER TABLE LOADS
    print("Refreshing mart tables...")
    refresh_mart_tables(engine)

    print("Pipeline execution completed.")
