def filter_new_row_hash(df, existing_hashes):
    return df[~df["row_hash"].isin(existing_hashes)]



# def filter_new_row_hash(df, existing_hashes):
    
#     if not existing_hashes:
#         return df

#     return df[~df['row_hash'].isin(existing_hashes)]


