-- 01_base_filter.sql
-- Base table: only Fully Paid and Charged Off loans, pre-loan features only.
-- Use: CREATE VIEW base_loans AS (<this query>) or use as CTE in 02_feature_engineering.sql

SELECT
    -- Binary target (Fully Paid = 0, Charged Off = 1)
    CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END AS is_default,
    -- Pre-loan features only (no post-disbursement leakage)
    loan_amnt,
    term,
    int_rate,
    installment,
    grade,
    sub_grade,
    emp_length,
    home_ownership,
    annual_inc,
    verification_status,
    purpose,
    addr_state,
    dti,
    delinq_2yrs,
    earliest_cr_line,
    inq_last_6mths,
    open_acc,
    pub_rec,
    revol_bal,
    revol_util,
    total_acc,
    application_type,
    -- Keep loan_status for reference in EDA (drop before modeling)
    loan_status
FROM 'data/accepted_2007_to_2018Q4.csv'
WHERE loan_status IN ('Fully Paid', 'Charged Off');
