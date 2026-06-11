# 🏠 Real Estate SQL Analysis

> Phân tích hiệu suất kinh doanh bất động sản bằng SQL — KPI, Variance, Ranking, Customer Source

---

## 📌 Giới Thiệu

Dự án này sử dụng SQL (SQLite) để phân tích toàn diện dữ liệu bán hàng bất động sản, trả lời các câu hỏi kinh doanh quan trọng:

- Hiệu suất tổng thể theo tháng/quý ra sao?
- Nhân viên nào đang dẫn đầu? Ai cần cải thiện?
- Khu vực nào đóng góp doanh thu cao nhất?
- Khách hàng đến từ kênh nào?
- Biến động doanh thu so với kỳ trước như thế nào?

---

## 🗃️ Dataset

| Thông tin | Chi tiết |
|---|---|
| Số giao dịch | 500 |
| Số nhân viên | 6 sales rep |
| Số khu vực | 4 (HCM, Hà Nội, Đà Nẵng, Cần Thơ) |
| Thời gian | 12 tháng |
| Công cụ | SQLite |

**Bảng chính:**
- `transactions` — dữ liệu giao dịch (revenue, status, date, property_type, region)
- `employees` — thông tin nhân viên kinh doanh

---

## 📂 Cấu Trúc File

```
real_estate_sql_analysis/
├── 01_create_tables.sql       # Tạo bảng và import dữ liệu
├── 02_kpi_overview.sql        # KPI tổng quan theo tháng & loại BĐS
├── 03_variance_analysis.sql   # Phân tích biến động so kỳ trước
├── 04_employee_ranking.sql    # Xếp hạng hiệu suất nhân viên
├── 05_region_analysis.sql     # Phân tích theo khu vực địa lý
├── 06_customer_source.sql     # Phân tích nguồn khách hàng
└── README.md
```

---

## 🔍 Nội Dung Phân Tích

### 📊 File 02 — KPI Overview
Phân tích hiệu suất tổng thể theo tháng và loại bất động sản.

**SQL Skills:** `SELECT`, `GROUP BY`, `SUM`, `COUNT`, `ROUND`, `CASE WHEN`, `strftime`

**Câu hỏi trả lời:**
- Tổng doanh thu, số giao dịch hoàn thành/hủy/pending mỗi tháng
- Loại BĐS nào có Completion Rate và doanh thu cao nhất?
- KPI tổng hợp toàn dataset (1 dòng summary)
- Phân loại giao dịch: High / Mid / Low Value

---

### 📉 File 03 — Variance Analysis
So sánh doanh thu tháng này vs tháng trước.

**SQL Skills:** `LAG()`, `Window Functions`, `CTE`, `CASE WHEN`

---

### 🏆 File 04 — Employee Ranking
Xếp hạng nhân viên theo doanh thu và tỷ lệ chốt deal.

**SQL Skills:** `RANK()`, `DENSE_RANK()`, `JOIN`, `GROUP BY`

---

### 🗺️ File 05 — Region Analysis
Phân tích hiệu suất theo từng khu vực địa lý.

**SQL Skills:** `GROUP BY`, `ORDER BY`, `Aggregation Functions`

---

### 👥 File 06 — Customer Source
Xác định kênh khách hàng đóng góp doanh thu nhiều nhất.

**SQL Skills:** `GROUP BY`, `CASE WHEN`, `Percentage Calculation`

---

## 💡 KPIs Nổi Bật

| Chỉ số | Giá trị |
|---|---|
| Tổng giao dịch | 500 |
| Win Rate tổng thể | 45% |
| Doanh thu khu vực #1 (HCM) | 117 tỷ VNĐ |
| Số khu vực | 4 |

---

## 🛠️ Công Nghệ

- **SQL:** SQLite
- **Kỹ thuật:** Window Functions, CTE, JOIN, Aggregation, CASE WHEN
- **Môi trường:** DB Browser for SQLite / DBeaver

---

## 📬 Liên Hệ

- 📧 Email: ttanh92tcv@gmail.com
- 🐙 GitHub: [github.com/AnhTruong111](https://github.com/AnhTruong111)
