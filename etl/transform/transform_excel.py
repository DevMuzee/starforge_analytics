def apply_column_contract(df, allowed_columns):
    """
    Filters the DataFrame to only include allowed columns.
    """

    existing_columns= set(df.columns)
    allowed_columns= set(allowed_columns)

    filtered_columns= df[list(existing_columns & allowed_columns)]

    ignored_columns = existing_columns - allowed_columns
    if ignored_columns:
        print(f"Ignored columns: {ignored_columns}")
        
    return filtered_columns
