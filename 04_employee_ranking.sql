-- ============================================================
-- FILE 04: Xếp Hạng Hiệu Suất Nhân Viên
-- Câu hỏi: Ai là top performer? Ai cần hỗ trợ?
-- Skills: JOIN, GROUP BY, RANK() Window Function, CTE, CASE WHEN
-- ============================================================


-- ─── QUERY 1: Xếp hạng nhân viên theo tổng doanh thu ────────

SELECT
    RANK() OVER (ORDER BY SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END) DESC) AS rank_overall,
    e.employee_name,
    e.region,
    COUNT(*)                                                          AS total_deals,
    COUNT(CASE WHEN t.status = 'Completed' THEN 1 END)               AS completed_deals,
    ROUND(
        COUNT(CASE WHEN t.status='Completed' THEN 1 END) * 100.0 / COUNT(*), 1
    )                                                                 AS completion_rate_pct,
    ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN t.status='Completed' THEN t.revenue END), 0) AS avg_deal_value
FROM transactions t
JOIN employees e ON t.employee_id = e.employee_id
GROUP BY t.employee_id
ORDER BY total_revenue DESC;


-- ─── QUERY 2: Xếp hạng theo từng khu vực ───────────────────
-- Rank trong nội bộ từng region

SELECT
    e.region,
    e.employee_name,
    RANK() OVER (
        PARTITION BY e.region
        ORDER BY SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END) DESC
    )                                                                AS rank_in_region,
    ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue,
    COUNT(CASE WHEN t.status='Completed' THEN 1 END)                AS completed_deals
FROM transactions t
JOIN employees e ON t.employee_id = e.employee_id
GROUP BY t.employee_id
ORDER BY e.region, rank_in_region;


-- ─── QUERY 3: Phân loại nhân viên theo kinh nghiệm ──────────
-- Senior (>12 tháng) vs Junior (<= 12 tháng) — ai perform tốt hơn?

WITH emp_perf AS (
    SELECT
        e.employee_id,
        e.employee_name,
        e.join_date,
        e.region,
        ROUND(
            julianday('2025-08-31') - julianday(e.join_date)
        ) / 30 AS months_experience,
        COUNT(CASE WHEN t.status='Completed' THEN 1 END)               AS completed_deals,
        COUNT(*)                                                        AS total_deals,
        ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue,
        ROUND(
            COUNT(CASE WHEN t.status='Completed' THEN 1 END) * 100.0 / COUNT(*), 1
        )                                                               AS completion_rate_pct
    FROM employees e
    JOIN transactions t ON e.employee_id = t.employee_id
    GROUP BY e.employee_id
)
SELECT
    employee_name,
    region,
    ROUND(months_experience, 0) AS months_experience,
    CASE
        WHEN months_experience > 12 THEN 'Senior (>12 tháng)'
        ELSE 'Junior (≤12 tháng)'
    END                          AS experience_tier,
    completed_deals,
    completion_rate_pct,
    total_revenue
FROM emp_perf
ORDER BY months_experience DESC;


-- ─── QUERY 4: Month-over-Month growth từng nhân viên ────────
-- Ai đang tăng trưởng? Ai đang giảm?

WITH monthly_rev AS (
    SELECT
        e.employee_name,
        strftime('%Y-%m', t.transaction_date) AS year_month,
        ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS revenue
    FROM transactions t
    JOIN employees e ON t.employee_id = e.employee_id
    GROUP BY e.employee_id, strftime('%Y-%m', t.transaction_date)
),
with_prev AS (
    SELECT
        employee_name,
        year_month,
        revenue,
        LAG(revenue) OVER (PARTITION BY employee_name ORDER BY year_month) AS prev_month_revenue
    FROM monthly_rev
)
SELECT
    employee_name,
    year_month,
    revenue,
    prev_month_revenue,
    CASE
        WHEN prev_month_revenue IS NULL THEN NULL
        ELSE ROUND((revenue - prev_month_revenue) * 100.0 / prev_month_revenue, 1)
    END AS mom_growth_pct,
    CASE
        WHEN prev_month_revenue IS NULL THEN 'First Month'
        WHEN revenue > prev_month_revenue THEN '↑ Growing'
        WHEN revenue = prev_month_revenue THEN '→ Flat'
        ELSE '↓ Declining'
    END AS trend
FROM with_prev
ORDER BY employee_name, year_month;
