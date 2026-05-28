-- ============================================================
-- FILE 05: Phân Tích Theo Khu Vực
-- Câu hỏi: Khu vực nào đang perform tốt? Khu vực nào cần chú ý?
-- Skills: GROUP BY, JOIN, ROUND, CASE WHEN, ORDER BY
-- ============================================================


-- ─── QUERY 1: Tổng quan hiệu suất theo khu vực ──────────────

SELECT
    region,
    COUNT(*)                                                         AS total_deals,
    COUNT(CASE WHEN status = 'Completed' THEN 1 END)                 AS completed_deals,
    COUNT(CASE WHEN status = 'Cancelled' THEN 1 END)                 AS cancelled_deals,
    ROUND(
        COUNT(CASE WHEN status = 'Completed' THEN 1 END) * 100.0 / COUNT(*), 1
    )                                                                AS completion_rate_pct,
    ROUND(SUM(CASE WHEN status = 'Completed' THEN revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN status = 'Completed' THEN revenue END), 0)   AS avg_deal_value,
    COUNT(DISTINCT employee_id)                                      AS num_employees
FROM transactions
GROUP BY region
ORDER BY total_revenue DESC;


-- ─── QUERY 2: Khu vực × loại bất động sản ──────────────────
-- Ma trận: khu vực nào bán tốt loại nào?

SELECT
    region,
    property_type,
    COUNT(CASE WHEN status='Completed' THEN 1 END)                  AS completed_deals,
    ROUND(SUM(CASE WHEN status='Completed' THEN revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN status='Completed' THEN revenue END), 0)    AS avg_value
FROM transactions
GROUP BY region, property_type
ORDER BY region, total_revenue DESC;


-- ─── QUERY 3: Xu hướng doanh thu theo khu vực qua các tháng ─

SELECT
    region,
    strftime('%Y-%m', transaction_date) AS year_month,
    ROUND(SUM(CASE WHEN status='Completed' THEN revenue ELSE 0 END), 0) AS monthly_revenue,
    COUNT(CASE WHEN status='Completed' THEN 1 END)                   AS completed_deals
FROM transactions
GROUP BY region, strftime('%Y-%m', transaction_date)
ORDER BY region, year_month;


-- ─── QUERY 4: Revenue Share % theo khu vực ──────────────────
-- Mỗi khu vực chiếm bao nhiêu % tổng doanh thu?

SELECT
    region,
    ROUND(SUM(CASE WHEN status='Completed' THEN revenue ELSE 0 END), 0) AS region_revenue,
    ROUND(
        SUM(CASE WHEN status='Completed' THEN revenue ELSE 0 END) * 100.0
        / SUM(SUM(CASE WHEN status='Completed' THEN revenue ELSE 0 END)) OVER (), 1
    )                                                                AS revenue_share_pct
FROM transactions
GROUP BY region
ORDER BY region_revenue DESC;
