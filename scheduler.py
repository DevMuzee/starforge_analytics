import time
from run_pipeline import run_pipeline

if __name__ == "__main__":
    while True:
        print("Starting ETL run...")
        run_pipeline()
        print("Sleeping for 30 minutes...\n")
        time.sleep(1800)  # Sleep for 1800 seconds (30 minutes) before next run