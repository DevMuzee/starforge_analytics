													---1. KPI Overview Creation.
DROP TABLE IF EXISTS mart.kpi_overview;

CREATE TABLE mart.kpi_overview AS

	--CTE for stt
	WITH stt AS (
		SELECT
			brand,
	        SUM(stt_qty) AS total_stt,
	        SUM(stt_qty) FILTER (
	            WHERE DATE_TRUNC('month', calender) = DATE_TRUNC('month', CURRENT_DATE)
	        ) AS total_stt_latest_month
	    FROM raw.raw_stt
		GROUP BY brand
	),
	
	--CTE for so
	so AS (
		SELECT 
			brand,	
			SUM(so_ctn) AS so_qty,
			COUNT(DISTINCT distributor_code) FILTER(
				WHERE so_date >= CURRENT_DATE - INTERVAL '3 months'
			) AS active_distributors
		FROM raw.raw_so
		GROUP BY brand
	),
	
	--CTE for pso
	pso AS (
			SELECT 
				brand,
				SUM(pend_so_ctn) AS pending_so
			FROM raw.raw_pend_so
			GROUP BY brand
	),
	
	--CTE for uncf_inv
	inv AS (
		SELECT 
			brand,
			SUM(inv_qty) AS uncnf_invoices
		FROM raw.raw_uncf_invoices
		GROUP BY brand
	),
	--CTE for clstk
	clstk AS (
		SELECT 
			brand,
			SUM(clstk_qty) AS total_closing_stock
		FROM raw.raw_clstk
		GROUP BY brand
	)
	
SELECT DATE_TRUNC('month', CURRENT_DATE) AS snapshot_month,
		COALESCE(stt.brand, so.brand, pso.brand, inv.brand, clstk.brand) AS brand,
		so.so_qty,
		pso.pending_so,
		stt.total_stt,
		stt.total_stt_latest_month,
		inv.uncnf_invoices,
		clstk.total_closing_stock
FROM stt
FULL OUTER JOIN so   ON stt.brand = so.brand
FULL OUTER JOIN pso  ON COALESCE(stt.brand, so.brand) = pso.brand
FULL OUTER JOIN inv  ON COALESCE(stt.brand, so.brand) = inv.brand
FULL OUTER JOIN clstk ON COALESCE(stt.brand, so.brand) = clstk.brand
ORDER BY so_qty DESC;

SELECT *
FROM kpi_overview;

-- SELECT table_name
-- FROM INFORMATION_SCHEMA.tables
-- WHERE table_schema = 'raw';

SET search_path TO mart;



									---2. Brand filtering selection
DROP TABLE IF EXISTS mart.dim_brand;
CREATE TABLE mart.dim_brand AS
	SELECT DISTINCT brand
	FROM raw.raw_stt;



									---3. Distributor Status Table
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

SET search_path TO mart;

-----Top distributors 

DROP TABLE IF EXISTS top_distributors;
CREATE TABLE mart.top_distributors AS
SELECT *
FROM distributor_status
ORDER BY total_so DESC
LIMIT 10;

SELECT *
FROM top_distributors;

											---4. STT TREND (TIME SERIES)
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

SELECT *
FROM l3m_stt_trend;

											---5. BRAND PERFORMANCE OVERVIEW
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

SELECT *
FROM brand_performance;

											---6. DISTRIBUTOR AREA MAP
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

SELECT *
FROM mart.area_performance;	
												---7. SUBCATEGORY ANALYSIS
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

SELECT *
FROM mart.subcategory_performance;



						---------------------------------------------------Action pane category--------------------------------------------------

						
											
											---8. DISTRIBUTOR CONVERSION
DROP TABLE IF EXISTS mart.distributor_conversion;

CREATE TABLE mart.distributor_conversion AS 
WITH distributor_conversion AS(
	SELECT
	t.brand,
	o.distributor_name, 
	o.distributor_code,
	o.distributor_area,
	SUM(o.so_ctn) AS total_so,
	SUM(t.stt_qty) AS total_stt,
	ROUND(
			(SUM(t.stt_qty)::NUMERIC /
			NULLIF(SUM(o.so_ctn), 0)) * 100, 
			2
	) AS sell_through_pct

	FROM raw.raw_stt AS t
	LEFT JOIN raw.raw_so AS o
		ON t.distributor_code = o.distributor_code
	GROUP BY 
		t.brand,
		o.distributor_name, 
		o.distributor_code,
		o.distributor_area
)

SELECT *
FROM distributor_conversion
WHERE total_so IS NOT NULL
ORDER BY sell_through_pct DESC
LIMIT 15;

SELECT *
FROM distributor_conversion;

										---9. SALES DISTRIBUTION BY AREA
										
DROP TABLE IF EXISTS mart.sales_distribution_by_area;

CREATE TABLE mart.sales_distribution_by_area AS
WITH sales_distribution_by_area AS(
	SELECT
	    distributor_area,
	    SUM(stt_qty) AS total_stt,
	    ROUND(
	        (SUM(stt_qty)::numeric /
	        SUM(SUM(stt_qty)) OVER()) * 100,
	        2
	    ) AS area_contribution_pct
	FROM raw.raw_stt
	GROUP BY distributor_area
)

SELECT *
FROM sales_distribution_by_area;

SELECT *
FROM sales_distribution_by_area


										---9. RECENT SELL THROUGH RATE
										
DROP TABLE IF EXISTS mart.recent_sell_through_rate;
CREATE TABLE mart.recent_sell_through_rate AS 
WITH daily_agg AS (
    SELECT
		t.brand,
        t.calender,
        SUM(t.stt_qty) AS daily_stt,
        COALESCE(SUM(s.so_ctn),0) AS daily_so
    FROM raw.raw_stt t
    LEFT JOIN raw.raw_so s
        ON t.distributor_code = s.distributor_code
        AND t.brand = s.brand
        AND t.calender = s.so_date
    GROUP BY t.brand, t.calender
)
SELECT
	brand,
    calender,
    daily_stt,
    daily_so,
    ROUND((daily_stt::numeric / NULLIF(daily_so,0)) * 100,2) AS sell_through_pct
FROM daily_agg
ORDER BY brand, calender;

-- SELECT *
-- FROM recent_sell_through_rate
-- WHERE brand= 'INDOMIE';