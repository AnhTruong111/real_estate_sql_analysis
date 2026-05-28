-- ============================================================
-- FILE 06: Phân Tích Nguồn Khách Hàng
-- Câu hỏi: Kênh nào mang lại khách hiệu quả nhất?
-- Skills: JOIN, GROUP BY, ROUND, CASE WHEN, CTE, Subquery
-- ============================================================


-- ─── QUERY 1: Hiệu suất theo nguồn khách hàng ───────────────
-- Referral vs Facebook Ads vs Zalo vs Walk-in vs Email

SELECT
    c.customer_source,
    COUNT(DISTINCT t.customer_id)                                    AS unique_customers,
    COUNT(*)                                                         AS total_deals,
    COUNT(CASE WHEN t.status='Completed' THEN 1 END)                 AS completed_deals,
    ROUND(
        COUNT(CASE WHEN t.status='Completed' THEN 1 END) * 100.0 / COUNT(*), 1
    )                                                                AS conversion_rate_pct,
    ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN t.status='Completed' THEN t.revenue END), 0) AS avg_deal_value
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
GROUP BY c.customer_source
ORDER BY total_revenue DESC;


-- ─── QUERY 2: Individual vs Corporate ───────────────────────
-- Khách cá nhân vs doanh nghiệp — ai mang về doanh thu nhiều hơn?

SELECT
    c.customer_type,
    COUNT(DISTINCT t.customer_id)                                    AS unique_customers,
    COUNT(CASE WHEN t.status='Completed' THEN 1 END)                 AS completed_deals,
    ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN t.status='Completed' THEN t.revenue END), 0) AS avg_deal_value,
    ROUND(
        SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END) * 100.0
        / SUM(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END)) OVER (), 1
    )                                                                AS revenue_share_pct
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
GROUP BY c.customer_type
ORDER BY total_revenue DESC;


-- ─── QUERY 3: Nguồn khách × Khu vực ────────────────────────
-- Kênh nào hiệu quả ở khu vực nào?

SELECT
    t.region,
    c.customer_source,
    COUNT(CASE WHEN t.status='Completed' THEN 1 END)                 AS completed_deals,
    ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS total_revenue
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
GROUP BY t.region, c.customer_source
ORDER BY t.region, total_revenue DESC;


-- ─── QUERY 4: Nguồn khách × Loại BĐS ───────────────────────
-- Khách từ kênh nào thường mua loại BĐS nào?

SELECT
    c.customer_source,
    t.property_type,
    COUNT(CASE WHEN t.status='Completed' THEN 1 END)                 AS completed_deals,
    ROUND(AVG(CASE WHEN t.status='Completed' THEN t.revenue END), 0) AS avg_deal_value
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
GROUP BY c.customer_source, t.property_type
ORDER BY c.customer_source, completed_deals DESC;


-- ─── QUERY 5: Nhân viên hiệu quả nhất theo từng kênh ────────
-- Ai là "chuyên gia" chốt khách từ nguồn Referral / Facebook Ads?

WITH source_perf AS (
    SELECT
        c.customer_source,
        e.employee_name,
        COUNT(CASE WHEN t.status='Completed' THEN 1 END)              AS completed_deals,
        ROUND(SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END), 0) AS revenue,
        RANK() OVER (
            PARTITION BY c.customer_source
            ORDER BY SUM(CASE WHEN t.status='Completed' THEN t.revenue ELSE 0 END) DESC
        )                                                             AS rank_in_source
    FROM transactions t
    JOIN customers c ON t.customer_id = c.customer_id
    JOIN employees e ON t.employee_id = e.employee_id
    GROUP BY c.customer_source, t.employee_id
)
SELECT
    customer_source,
    employee_name,
    completed_deals,
    revenue,
    rank_in_source
FROM source_perf
WHERE rank_in_source <= 2          -- Top 2 per channel
ORDER BY customer_source, rank_in_source;
