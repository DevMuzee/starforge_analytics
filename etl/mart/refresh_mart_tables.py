from sqlalchemy import text

def refresh_mart_tables(engine):
    print("Refreshing mart tables...")
    with engine.begin() as conn:

        print("Dropping and recreating mart.distributor_status")
        #KPI OVERVIEW
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.kpi_overview;

                CREATE TABLE mart.kpi_overview AS
                    WITH stt AS (
                        SELECT
                            SUM(stt_qty) AS total_stt,
                            SUM(stt_qty) FILTER (
                                WHERE DATE_TRUNC('month', calender) = DATE_TRUNC('month', CURRENT_DATE)
                            ) AS total_stt_latest_month
                        FROM raw.raw_stt
                    ),
                    so AS (
                        SELECT 
                            SUM(so_ctn) FILTER(
                                WHERE so_date >= CURRENT_DATE - INTERVAL '3 months'
                            ) AS l3m_so_qty,
                    
                            COUNT(DISTINCT distributor_code) FILTER(
                                WHERE so_date >= CURRENT_DATE - INTERVAL '3 months'
                            ) AS active_distributors
                        FROM raw.raw_so
                    ),
                    pso AS (
                            SELECT SUM(pend_so_ctn) AS pending_so
                            FROM raw.raw_pend_so
                    ),
                    inv AS (
                        SELECT SUM(inv_qty) AS uncnf_invoices
                        FROM raw.raw_uncf_invoices
                    ),
                    clstk AS (
                        SELECT SUM(clstk_qty) AS total_closing_stock
                        FROM raw.raw_clstk
                    )
                    
                SELECT DATE_TRUNC('month', CURRENT_DATE) AS snapshot_month,
                        stt.total_stt,
                        stt.total_stt_latest_month,
                        so.l3m_so_qty,
                        pso.pending_so,
                        inv.uncnf_invoices,
                        clstk.total_closing_stock
                FROM stt
                LEFT JOIN so ON TRUE
                LEFT JOIN pso ON TRUE
                LEFT JOIN inv ON TRUE
                LEFT JOIN clstk ON TRUE;
            """
        ))

        print("Dropping and recreating mart.brand_filtering")
        #Brand Filtering selection
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.dim_brand;
                CREATE TABLE mart.dim_brand AS
                    SELECT DISTINCT brand
                    FROM raw.raw_stt;
            """
        ))

        print("Dropping and recreating mart.distributor_status")
        #Distributor Status table
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.distributor_status;
                CREATE TABLE mart.distributor_status AS
                WITH active AS (
                    SELECT
                        distributor_code,
                        CASE 
                            WHEN MAX(calender) >= CURRENT_DATE - INTERVAL '3 months'
                            THEN 'Active'
                            ELSE 'Inactive'
                        END AS dist_status
                    FROM raw.raw_stt
                    GROUP BY distributor_code
                ),
                so AS (
                    SELECT
                        distributor_code,
                        SUM(so_ctn) AS total_so
                    FROM raw.raw_so
                    GROUP BY distributor_code
                ),
                pso AS (
                    SELECT
                        distributor_code,
                        SUM(pend_so_ctn) AS pending_so
                    FROM raw.raw_pend_so
                    GROUP BY distributor_code
                ),
                stt AS (
                    SELECT
                        distributor_code,
                        SUM(stt_qty) AS stt_latest_month
                    FROM raw.raw_stt
                    GROUP BY distributor_code
                ),
                inv AS (
                    SELECT
                        distributor_code,
                        SUM(inv_qty) AS uncnf_invoices
                    FROM raw.raw_uncf_invoices
                    GROUP BY distributor_code
                ),
                clstk AS (
                    SELECT
                        distributor_code,
                        SUM(clstk_qty) AS total_closing_stock
                    FROM raw.raw_clstk
                    GROUP BY distributor_code
                )
                SELECT
                    d.distributor_area,
                    d.distributor_code,
                    d.distributor_name,
                    COALESCE(a.dist_status, 'Inactive') AS dist_status,
                    COALESCE(so.total_so, 0) AS total_so,
                    COALESCE(stt.stt_latest_month, 0) AS stt_latest_month,
                    COALESCE(pso.pending_so, 0) AS pending_so,
                    COALESCE(inv.uncnf_invoices, 0) AS uncnf_invoices,
                    COALESCE(clstk.total_closing_stock, 0) AS total_closing_stock

                FROM raw.raw_stt d
                LEFT JOIN active a  ON d.distributor_code = a.distributor_code
                LEFT JOIN so        ON d.distributor_code = so.distributor_code
                LEFT JOIN stt       ON d.distributor_code = stt.distributor_code
                LEFT JOIN pso       ON d.distributor_code = pso.distributor_code
                LEFT JOIN inv       ON d.distributor_code = inv.distributor_code
                LEFT JOIN clstk     ON d.distributor_code = clstk.distributor_code

                GROUP BY
                    d.distributor_area,
                    d.distributor_code,
                    d.distributor_name,
                    a.dist_status,
                    so.total_so,
                    stt.stt_latest_month,
                    pso.pending_so,
                    inv.uncnf_invoices,
                    clstk.total_closing_stock;
            """
        ))

        print("Dropping and recreating mart.stt_trend")
        # STT TREND
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.l3m_stt_trend;
                CREATE TABLE mart.l3m_stt_trend AS
                SELECT
                    brand,
                    DATE_TRUNC('month', month_year) AS month,
                    TO_CHAR(month_year, 'month') AS month_name,
                    SUM(stt_qty) AS stt_qty
                FROM raw.raw_l3m_stt
                GROUP BY
                    brand,
                    DATE_TRUNC('month', month_year),
                    TO_CHAR(month_year, 'month');
            """
        ))

        print("Dropping and recreating mart.brand_performance")
        #Brand Performance
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.brand_performance;
                CREATE TABLE mart.brand_performance AS
                WITH so AS (
                    SELECT 
                        brand,
                        SUM(so_ctn) AS total_so
                    FROM raw.raw_so 
                    GROUP BY brand
                ),
                stt AS (
                    SELECT 
                        brand,
                        SUM(stt_qty) AS total_stt
                    FROM raw.raw_stt
                    GROUP BY brand 
                )
                SELECT 
                    COALESCE(stt.brand, so.brand) AS brand,
                    COALESCE(so.total_so, 0) AS total_so,
                    COALESCE(stt.total_stt, 0) AS total_stt
                FROM so
                FULL OUTER JOIN stt
                    ON so.brand= stt.brand;
            """
        ))

        print("Dropping and recreating mart.area_performance")
        # DISTRIBUTOR AREA MAP
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.area_performance;
                CREATE TABLE mart.area_performance AS
                WITH so AS (
                    SELECT 
                        distributor_area,
                        SUM(so_ctn) AS total_so
                    FROM raw.raw_so 
                    GROUP BY distributor_area
                ),
                stt AS (
                    SELECT 
                        distributor_area,
                        SUM(stt_qty) AS total_stt
                    FROM raw.raw_stt
                    GROUP BY distributor_area
                )
                SELECT 
                    COALESCE(stt.distributor_area, so.distributor_area) AS dist_area,
                    COALESCE(so.total_so, 0) AS total_so,
                    COALESCE(stt.total_stt, 0) AS total_stt
                FROM so
                LEFT OUTER JOIN stt
                    ON so.distributor_area = stt.distributor_area;
            """
        ))

        print("Dropping and recreating mart.subcategory_performance")
        #SUBCATEGORY ANALYSIS
        conn.execute(text(
            """
                DROP TABLE IF EXISTS mart.subcategory_performance;
                CREATE TABLE mart.subcategory_performance AS

                WITH stt AS (
                    SELECT 
                        subcategory,
                        SUM(stt_qty) AS total_stt
                    FROM raw.raw_stt
                    GROUP BY subcategory
                )

                SELECT 
                    stt.subcategory,
                    COALESCE(stt.total_stt, 0) AS total_stt
                FROM stt;
            """
        ))
        
    print("Mart tables refreshed successfully.")