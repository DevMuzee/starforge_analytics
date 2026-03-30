
--Setting schema to mart
SET search_path TO mart;

-- kpi overview
SELECT *
FROM kpi_overview
WHERE brand= 'power_oil';

--Brand filtering
SELECT *
FROM dim_brand;

--Dist status table
SELECT *
FROM distributor_status
WHERE dist_status = 'Active'
ORDER BY total_so DESC
LIMIT 10;

--L3M STT trend analysis
SELECT *
FROM l3m_stt_trend
WHERE brand= 'HYPO';

--Brand Performances
SELECT *
FROM brand_performance;

--Area wise performances
SELECT *
FROM area_performance;

--Subcategory analysis
SELECT *
FROM subcategory_performance;

SET search_path TO raw;
TRUNCATE TABLE raw_clstk RESTART IDENTITY;
TRUNCATE TABLE raw_so RESTART IDENTITY;
TRUNCATE TABLE raw_pend_so RESTART IDENTITY;
TRUNCATE TABLE raw_stt RESTART IDENTITY;
TRUNCATE TABLE raw_l3m_stt RESTART IDENTITY;
TRUNCATE TABLE raw_uncf_invoices RESTART IDENTITY;


SET search_path TO raw;

SELECT SUM(so_ctn)
FROM raw_so
WHERE brand= 'DANO-CP';

SELECT *
FROM raw_stt;

SELECT SUM(so_ctn)
FROM raw_so
WHERE brand= 'INDOMIE' and so_date = '2026-02-02';