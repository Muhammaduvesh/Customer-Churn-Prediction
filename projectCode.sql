use data_churn;
select * from data limit 10;

-- Identify churned data
WITH Churneddata AS (
    SELECT *
    FROM data
    WHERE Churn = 'Yes'
),

-- Cohort: Define cohort based on first tenure month (assumed entry month = tenure 1)
CustomerCohorts AS (
    SELECT 
        customerID,
        MIN(tenure) AS cohort_month
    FROM data
    GROUP BY customerID
),

-- Retention Tracking by Cohort
RetentionTable AS (
    SELECT 
        c.customerID,
        cc.cohort_month,
        c.tenure,
        (c.tenure - cc.cohort_month) AS tenure_offset
    FROM data c
    JOIN CustomerCohorts cc ON c.customerID = cc.customerID
)

-- Final: You can now aggregate this
SELECT 
    cohort_month,
    tenure_offset,
    COUNT(DISTINCT customerID) AS data_retained
FROM RetentionTable
GROUP BY cohort_month, tenure_offset
ORDER BY cohort_month, tenure_offset;
