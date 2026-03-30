import pandas as pd

def extract_excel(file_path: str, sheet_name: str) -> pd.DataFrame:
    """
    Extracts data from an Excel file and returns it as a pandas DataFrame.

    Args:
        file_path (str): The path to the Excel file.
        sheet_name (str): The name of the sheet to extract data from.

    Returns:
        pd.DataFrame: DataFrame containing the extracted data.
    """
    try:
        df = pd.read_excel(file_path, sheet_name=sheet_name)
        df.columns= df.columns.str.lower().str.strip()
        return df
    except Exception as e:
        print(f"An error occurred while extracting data from Excel: {e}")
        raise
