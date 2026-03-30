import hashlib

def generate_row_hash(df, hash_columns):
    def hash_row(row):
        row_string = "||".join(str(row[col]) for col in hash_columns)
        return hashlib.md5(row_string.encode("utf-8")).hexdigest()

    df["row_hash"] = df.apply(hash_row, axis=1)
    return df




# def generate_row_hash(df, hash_columns):
#     df[hash_columns] = df[hash_columns].astype(str).fillna("NULL")

#     df["row_hash"] = df[hash_columns].agg("|".join, axis=1).apply(
#         lambda x: hashlib.md5(x.encode("utf-8")).hexdigest()
#     )

#     return df




