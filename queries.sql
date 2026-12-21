-- KPI summary: analytical completion is not the same as approval.
SELECT COUNT(*) AS total_tests,
 COUNT(completed_at) AS completed,
 SUM(CASE WHEN status='OOS' THEN 1 ELSE 0 END) AS oos,
 ROUND(AVG(julianday(completed_at)-julianday(received_at)),2) AS mean_turnaround_days
FROM linked_results WHERE received_at <= :as_of AND (completed_at IS NULL OR completed_at <= :as_of);

-- Rates by product, with explicit denominators and a CTE.
WITH grouped AS (
 SELECT product,COUNT(*) AS total,COUNT(completed_at) AS completed,
 SUM(CASE WHEN status='OOS' THEN 1 ELSE 0 END) AS oos
 FROM linked_results WHERE received_at <= :as_of AND (completed_at IS NULL OR completed_at <= :as_of) GROUP BY product
)
SELECT product,total,completed,oos,ROUND(100.0*oos/NULLIF(completed,0),1) AS oos_pct
FROM grouped ORDER BY oos_pct DESC;

-- Overdue tests as at the reporting date.
SELECT batch_code,sample_id,test_name,due_at,
 CAST(julianday(:as_of)-julianday(due_at) AS INTEGER) AS days_overdue
FROM linked_results WHERE received_at<=:as_of AND due_at<:as_of
 AND (completed_at IS NULL OR completed_at>:as_of)
ORDER BY days_overdue DESC;

-- HAVING detects batches with at least one recorded OOS result.
SELECT batch_code,COUNT(*) AS test_count,
 SUM(CASE WHEN status='OOS' THEN 1 ELSE 0 END) AS oos
FROM linked_results WHERE received_at<=:as_of AND (completed_at IS NULL OR completed_at<=:as_of) GROUP BY batch_code
HAVING SUM(CASE WHEN status='OOS' THEN 1 ELSE 0 END)>0;
