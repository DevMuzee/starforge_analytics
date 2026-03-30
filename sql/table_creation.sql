

CREATE TABLE raw_stt(
	stt_id SERIAL PRIMARY KEY,
	brand VARCHAR(20) NOT NULL,
	distributor_name TEXT,
	distributor_code INT,
	salesman_name VARCHAR(100),
	salesman_code INT,
	distributor_area VARCHAR(30),
	item_code INT,
	subcategory VARCHAR(40),
	stt_measure TEXT CHECK (stt_measure = '4-STD'),
	calender DATE,
	stt_qty INT
	
);

CREATE TABLE raw_uncf_invoices(
	invoices_id SERIAL PRIMARY KEY,
	brand VARCHAR(20) NOT NULL,
	distributor_code INT,
	distributor_name TEXT,
	salesman_name VARCHAR(100),
	unconfirmed_invoices INT,
	inv_qty INT,
	month_year DATE	
);

CREATE TABLE raw_clstk(
	clstk_id SERIAL PRIMARY KEY,
	brand VARCHAR(20) NOT NULL,
	distributor_name TEXT,
	distributor_code INT,
	salesman_name VARCHAR(100),
	salesman_code INT,
	distributor_area VARCHAR(30),
	item_code INT,
	subcategory VARCHAR(40),
	stt_measure TEXT CHECK (stt_measure = '1-CL/STK'),
	calender DATE,
	valuess INT
	
);

CREATE TABLE raw_so(
	so_id SERIAL PRIMARY KEY,
	brand VARCHAR(20) NOT NULL,
	distributor_area VARCHAR(50),
	distributor_name TEXT,
	distributor_code INT,
	subcategory VARCHAR(40),
	so_ctn INT
	
);

CREATE TABLE raw_pend_so(
	pend_so_id SERIAL PRIMARY KEY,
	brand VARCHAR(20) NOT NULL,
	distributor_code INT,
	distributor_name TEXT,
	subcategory VARCHAR(40),
	pend_so_ctn INT
	
);

CREATE TABLE raw.raw_l3m_stt(
	brand VARCHAR(20) NOT NULL,
	distributor_name TEXT,
	distributor_code INT,
	subcategory VARCHAR(40),
	stt_qty INT,
	month_year DATE
);

SET search_path TO raw;

SELECT *
FROM raw_pend_so;

SELECT *
FROM raw_clstk;

SELECT *
FROM public.raw_so;

SELECT SUM(stt_qty)
FROM raw_stt;

SELECT *
FROM raw_l3m_stt;

SELECT *
FROM raw.raw_uncf_invoices;

-- ALTERING COLUMN AND ADDING row_hash

-- ALTER TABLE raw_uncf_invoices
-- ADD COLUMN sub_category VARCHAR(30);

ALTER TABLE raw_l3m_stt
ADD COLUMN row_hash TEXT UNIQUE;

-- ALTER TABLE raw_pend_so
-- ADD COLUMN row_hash TEXT UNIQUE;

-- ALTER TABLE raw_so
-- ADD COLUMN row_hash TEXT UNIQUE;

-- ALTER TABLE raw_stt
-- ADD COLUMN row_hash TEXT UNIQUE;

-- ALTER TABLE raw_uncf_invoices
-- ADD COLUMN row_hash TEXT UNIQUE;

-- ALTER TABLE raw_clstk
-- RENAME COLUMN stt_qty TO clstk_qty;

-- ALTER TABLE raw_so
-- ADD COLUMN so_date DATE;

TRUNCATE TABLE raw_pend_so RESTART IDENTITY;
TRUNCATE TABLE raw_stt RESTART IDENTITY;
TRUNCATE TABLE raw_clstk RESTART IDENTITY;
TRUNCATE TABLE raw.raw_so RESTART IDENTITY;
TRUNCATE TABLE raw_uncf_invoices RESTART IDENTITY;
TRUNCATE TABLE raw_l3m_stt RESTART IDENTITY;


--Setting schema for my raw table
CREATE SCHEMA raw;
CREATE SCHEMA mart;

--Altering and moving table into the schema
ALTER TABLE raw_so SET SCHEMA raw;
ALTER TABLE raw_stt SET SCHEMA raw;
ALTER TABLE raw_pend_so SET SCHEMA raw;
ALTER TABLE raw_clstk SET SCHEMA raw;
ALTER TABLE raw_uncf_invoices SET SCHEMA raw;
ALTER TABLE raw_l3m_stt SET SCHEMA raw;

SET search_path TO raw;
