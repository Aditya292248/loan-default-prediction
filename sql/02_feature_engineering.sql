-- 02_feature_engineering.sql
-- Engineer features from base loans; export to data/features.parquet.
-- Run with cwd = project root. Notebooks execute this automatically if features.parquet is missing.

COPY (
    WITH base AS (
        SELECT
            CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END AS is_default,
            loan_amnt, term, int_rate, installment, grade, sub_grade,
            emp_length, home_ownership, annual_inc, verification_status,
            purpose, addr_state, dti, delinq_2yrs, earliest_cr_line, inq_last_6mths,
            open_acc, pub_rec, revol_bal, revol_util, total_acc, application_type, loan_status
        FROM 'data/accepted_2007_to_2018Q4.csv'
        WHERE loan_status IN ('Fully Paid', 'Charged Off')
    ),
    with_derived AS (
        SELECT *, 
            EXTRACT(YEAR FROM current_date) - EXTRACT(YEAR FROM strptime(earliest_cr_line, '%b-%Y')) AS credit_history_years,
            CAST(TRIM(REPLACE(term, ' months', '')) AS INT) AS term_months,
            CASE WHEN emp_length IS NULL OR TRIM(COALESCE(emp_length, '')) = '' THEN -1
                 WHEN TRIM(emp_length) = '< 1 year' THEN 0 WHEN TRIM(emp_length) = '10+ years' THEN 10
                 ELSE CAST(REGEXP_EXTRACT(emp_length, '([0-9]+)') AS INT) END AS emp_length_num,
            COALESCE(CAST(REPLACE(REPLACE(CAST(revol_util AS VARCHAR), '%', ''), ' ', '') AS DOUBLE), 0) AS revol_util_clean,
            CAST(REPLACE(CAST(int_rate AS VARCHAR), '%', '') AS DOUBLE) AS int_rate_clean,
            AVG(is_default) OVER (PARTITION BY grade) AS grade_default_rate,
            AVG(is_default) OVER (PARTITION BY purpose) AS purpose_default_rate,
            AVG(is_default) OVER (PARTITION BY addr_state) AS state_default_rate,
            CASE WHEN dti < 10 THEN 'low' WHEN dti < 20 THEN 'medium' WHEN dti < 30 THEN 'high' ELSE 'very_high' END AS dti_bucket,
            loan_amnt / NULLIF(annual_inc, 0) AS loan_to_income
        FROM base
    )
    SELECT * FROM with_derived
) TO 'data/features.parquet' (FORMAT PARQUET);
