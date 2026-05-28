-- ============================================================
-- FILE 02: KPI Tổng Quan (KPI Overview)
-- Câu hỏi: Hiệu suất kinh doanh tổng thể ra sao?
-- Skills: SELECT, WHERE, GROUP BY, SUM, COUNT, ROUND, CASE WHEN
-- ============================================================


-- ─── QUERY 1: Tổng quan toàn bộ 12 tháng ───────────────────
-- Doanh thu, số giao dịch, giá trị trung bình theo từng tháng

SELECT
    strftime('%Y-%m', transaction_date) AS year_month,
    COUNT(*)                            AS total_transactions,
    COUNT(CASE WHEN status = 'Completed'  THEN 1 END) AS completed,
    COUNT(CASE WHEN status = 'Cancelled'  THEN 1 END) AS cancelled,
    COUNT(CASE WHEN status = 'Pending'    THEN 1 END) AS pending,
    ROUND(SUM(CASE WHEN status = 'Completed' THEN revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN status = 'Completed' THEN revenue END), 0)        AS avg_deal_value
FROM transactions
GROUP BY strftime('%Y-%m', transaction_date)
ORDER BY year_month;


-- ─── QUERY 2: KPI theo loại bất động sản ───────────────────
-- Loại nào đóng góp doanh thu nhiều nhất?

SELECT
    property_type,
    COUNT(*)                                                        AS total_deals,
    COUNT(CASE WHEN status = 'Completed' THEN 1 END)               AS completed_deals,
    ROUND(
        COUNT(CASE WHEN status = 'Completed' THEN 1 END) * 100.0 / COUNT(*), 1
    )                                                               AS completion_rate_pct,
    ROUND(SUM(CASE WHEN status = 'Completed' THEN revenue ELSE 0 END), 0) AS total_revenue,
    ROUND(AVG(CASE WHEN status = 'Completed' THEN revenue END), 0) AS avg_deal_value
FROM transactions
GROUP BY property_type
ORDER BY total_revenue DESC;


-- ─── QUERY 3: Top KPI Cards (dùng cho summary slide/report) ─
-- Trả về 1 dòng tổng hợp toàn bộ dataset

SELECT
    COUNT(*)                                                         AS total_transactions,
    COUNT(CASE WHEN status = 'Completed' THEN 1 END)                AS completed_transactions,
    ROUND(
        COUNT(CASE WHEN status = 'Completed' THEN 1 END) * 100.0 / COUNT(*), 1
    )                                                                AS overall_completion_rate_pct,
    ROUND(SUM(CASE WHEN status = 'Completed' THEN revenue ELSE 0 END), 0) AS total_revenue_million,
    ROUND(AVG(CASE WHEN status = 'Completed' THEN revenue END), 0)  AS avg_deal_value_million,
    COUNT(DISTINCT employee_id)                                      AS active_employees,
    COUNT(DISTINCT region)                                           AS regions_covered
FROM transactions;


-- ─── QUERY 4: Phân loại hiệu suất từng giao dịch ──────────
-- Gán nhãn High / Mid / Low value deal

SELECT
    t.transaction_id,
    e.employee_name,
    t.region,
    t.property_type,
    t.revenue,
    t.status,
    CASE
        WHEN t.revenue >= 4000 THEN 'High Value'
        WHEN t.revenue >= 2000 THEN 'Mid Value'
        ELSE                        'Low Value'
    END AS deal_tier,
    strftime('%Y-%m', t.transaction_date) AS year_month
FROM transactions t
JOIN employees e ON t.employee_id = e.employee_id
ORDER BY t.revenue DESC;
