-- ============================================================
-- FILE 03: Variance Analysis — Actual vs Target
-- Câu hỏi: Tháng nào/nhân viên nào đang dưới target? Bao nhiêu?
-- Skills: JOIN, GROUP BY, CTE, CASE WHEN, ROUND, Subquery
-- NOTE: Đây là phân tích cốt lõi — tái hiện lại bài toán thực
--       tế tại CRE: phát hiện 3 tháng liên tiếp tụt target
-- ============================================================


-- ─── QUERY 1: Variance toàn đội theo từng tháng ─────────────
-- Actual revenue vs. Target revenue cho toàn team

WITH monthly_actual AS (
    SELECT
        strftime('%Y-%m', transaction_date) AS year_month,
        ROUND(SUM(CASE WHEN status = 'Completed' THEN revenue ELSE 0 END), 0) AS actual_revenue
    FROM transactions
    GROUP BY strftime('%Y-%m', transaction_date)
),
monthly_target AS (
    SELECT
        year_month,
        ROUND(SUM(target_revenue), 0) AS total_target
    FROM monthly_targets
    GROUP BY year_month
)
SELECT
    a.year_month,
    a.actual_revenue,
    t.total_target,
    ROUND(a.actual_revenue - t.total_target, 0)                    AS variance_abs,
    ROUND((a.actual_revenue - t.total_target) * 100.0 / t.total_target, 1) AS variance_pct,
    CASE
        WHEN a.actual_revenue >= t.total_target THEN '✅ On Track'
        WHEN (a.actual_revenue - t.total_target) * 100.0 / t.total_target >= -10 THEN '⚠️ Below (<10%)'
        ELSE '🔴 Miss (>10%)'
    END AS status_flag
FROM monthly_actual a
JOIN monthly_target t ON a.year_month = t.year_month
ORDER BY a.year_month;


-- ─── QUERY 2: Phát hiện chuỗi tháng liên tiếp dưới target ──
-- Đây chính là insight quan trọng: tìm ra 3 tháng liên tiếp
-- tụt target — tương tự phát hiện tôi đã làm tại CRE

WITH monthly_variance AS (
    SELECT
        strftime('%Y-%m', t.transaction_date) AS year_month,
        SUM(CASE WHEN t.status = 'Completed' THEN t.revenue ELSE 0 END) AS actual,
        tgt.total_target
    FROM transactions t
    JOIN (
        SELECT year_month, SUM(target_revenue) AS total_target
        FROM monthly_targets
        GROUP BY year_month
    ) tgt ON strftime('%Y-%m', t.transaction_date) = tgt.year_month
    GROUP BY strftime('%Y-%m', t.transaction_date)
),
flagged AS (
    SELECT
        year_month,
        actual,
        total_target,
        CASE WHEN actual < total_target THEN 1 ELSE 0 END AS below_target
    FROM monthly_variance
)
SELECT
    year_month,
    ROUND(actual, 0)       AS actual_revenue,
    ROUND(total_target, 0) AS target_revenue,
    ROUND((actual - total_target) * 100.0 / total_target, 1) AS variance_pct,
    below_target,
    CASE WHEN below_target = 1 THEN '⚠️ Dưới target' ELSE '✅ Đạt target' END AS note
FROM flagged
ORDER BY year_month;
-- → Kết quả sẽ thấy T2/2025, T3/2025, T4/2025 liên tiếp dưới target


-- ─── QUERY 3: Variance theo từng nhân viên từng tháng ───────
-- Drill down: ai đang kéo team xuống?

SELECT
    mt.year_month,
    e.employee_name,
    e.region,
    ROUND(COALESCE(
        SUM(CASE WHEN t.status = 'Completed' THEN t.revenue ELSE 0 END), 0
    ), 0)                                                          AS actual_revenue,
    ROUND(mt.target_revenue, 0)                                    AS target_revenue,
    ROUND(COALESCE(
        SUM(CASE WHEN t.status = 'Completed' THEN t.revenue ELSE 0 END), 0
    ) - mt.target_revenue, 0)                                      AS variance_abs,
    ROUND((COALESCE(
        SUM(CASE WHEN t.status = 'Completed' THEN t.revenue ELSE 0 END), 0
    ) - mt.target_revenue) * 100.0 / mt.target_revenue, 1)        AS variance_pct,
    CASE
        WHEN COALESCE(SUM(CASE WHEN t.status='Completed' THEN t.revenue END),0)
             >= mt.target_revenue THEN '✅'
        ELSE '🔴'
    END AS hit_target
FROM monthly_targets mt
JOIN employees e ON mt.employee_id = e.employee_id
LEFT JOIN transactions t
    ON t.employee_id = mt.employee_id
    AND strftime('%Y-%m', t.transaction_date) = mt.year_month
GROUP BY mt.year_month, mt.employee_id
ORDER BY mt.year_month, variance_pct ASC;


-- ─── QUERY 4: Summary — Tỷ lệ đạt target theo nhân viên ────
-- Trong 12 tháng, mỗi người đạt target bao nhiêu tháng?

WITH emp_monthly AS (
    SELECT
        mt.employee_id,
        mt.year_month,
        mt.target_revenue,
        COALESCE(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS actual
    FROM monthly_targets mt
    LEFT JOIN transactions t
        ON t.employee_id = mt.employee_id
        AND strftime('%Y-%m', t.transaction_date) = mt.year_month
    GROUP BY mt.employee_id, mt.year_month
)
SELECT
    e.employee_name,
    e.region,
    COUNT(*)                                                  AS total_months,
    SUM(CASE WHEN em.actual >= em.target_revenue THEN 1 ELSE 0 END) AS months_on_target,
    ROUND(
        SUM(CASE WHEN em.actual >= em.target_revenue THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 0
    )                                                         AS target_hit_rate_pct,
    ROUND(SUM(em.actual), 0)                                  AS total_actual_revenue,
    ROUND(SUM(em.target_revenue), 0)                          AS total_target_revenue
FROM emp_monthly em
JOIN employees e ON em.employee_id = e.employee_id
GROUP BY em.employee_id
ORDER BY target_hit_rate_pct DESC;
