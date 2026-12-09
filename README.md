# 🪣 Leaky Bucket: Revenue Leakage and Customer Intelligence

An end-to-end analysis of about **99K real e-commerce orders** using **Python, MySQL and Power BI**, built to answer two business questions:

1. 💸 **Where is revenue silently escaping?**
2. 🔁 **Do operational failures, such as late delivery, stop customers from coming back?**

![Python](https://img.shields.io/badge/Python-pandas-3776AB?logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-SQL-4479A1?logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

---

## 🎯 Key Findings

| 📌 Area | 🔎 Finding |
|---|---|
| 💸 Revenue leakage | **R$269.7K (1.68% of R$16.01M)** lost to canceled and unavailable orders |
| 🚚 Shipping | Freight equals **16.57%** of product sales |
| 🔁 Retention | Only **3.12%** of 93,357 customers ever bought a second time |
| ⚠️ At-risk customers | **13,739 high-value customers (14.7%)** bought once and went quiet, holding **R$4.23M** in past spend |
| ⏱️ Delivery impact | Late first orders repeat at **2.54%** vs **3.04%** for on-time orders, a gap of 0.50 points (about 38 lost repeat buyers, roughly R$6.1K) |

📄 The full write-up is in [REPORT.md](REPORT.md).

---

## 📊 Dashboard

### Page 1: Executive Leakage
![Executive leakage](dashboard/screenshots/page1_leakage.png)

### Page 2: Customer Segments
![Customer segments](dashboard/screenshots/page2_segments.png)

### Page 3: Late Delivery to Churn
![Late delivery to churn](dashboard/screenshots/page3_late_delivery.png)

### 🚨 Rescue List (High-Value At Risk segment selected)
![Rescue list](dashboard/screenshots/rescue_list.png)

---

## 🛠️ Tools and Skills

| Tool | How it was used |
|---|---|
| 🐍 **Python** (pandas, SQLAlchemy) | Loading, cleaning, exploring and RFM scoring |
| 🗄️ **MySQL** | Multi-table joins, CTEs, window functions and views |
| 📈 **Power BI** | 3-page dashboard with DAX measures, slicers and segment analysis |

---

## 📁 Project Structure

```
leaky-bucket/
├── python/
│   ├── 00_explore_orders.py          # first look at the data
│   ├── 01_load_data_to_mysql.py      # loads the 9 CSV files into MySQL
│   ├── 02_python_analysis.py         # leakage, late rate, repeat-buyer numbers
│   ├── 03_rfm_segmentation.py        # RFM scores and customer segments
│   └── 04_export_for_powerbi.py      # exports tables for the dashboard
├── sql/
│   └── analysis_queries.sql          # views and 11 business questions
├── dashboard/
│   ├── leaky_bucket.pbix
│   └── screenshots/
├── REPORT.md
└── README.md
```

---

## 🔬 Method

| Step | Tool | What was done |
|---|---|---|
| 1️⃣ Load | Python | Read the 9 Olist CSV files and wrote them to MySQL |
| 2️⃣ Explore | Python | Order statuses, lost revenue, freight share, late rate, repeat-buyer rate |
| 3️⃣ Analyze | SQL | Revenue lost by status, payment mismatches, sellers and categories, cohorts, late delivery vs repeat purchase |
| 4️⃣ Segment | Python | RFM scoring into 7 customer segments, including a rescue list |
| 5️⃣ Visualize | Power BI | Three pages: leakage, customer segments, late delivery to churn |

---

## 👥 Customer Segments

| Segment | Customers | Share | Meaning |
|---|---|---|---|
| 🆕 New Customers | 36,224 | 38.8% | One purchase, very recent |
| 💤 Lost | 22,488 | 24.1% | One purchase, long ago, low value |
| 👀 Needs Attention | 18,105 | 19.4% | Everyone else |
| 🚨 High-Value At Risk | 13,739 | 14.7% | One big purchase, then silence (the rescue list) |
| 🏆 Champions | 1,209 | 1.3% | Repeat buyers who bought recently |
| 📉 Repeat But Fading | 988 | 1.1% | Repeat buyers who went quiet |
| 💙 Loyal | 604 | 0.6% | Repeat buyers, fairly recent |

---

## ✅ Recommendations

| # | Action | Why | Priority |
|---|---|---|---|
| 1 | 🎁 Run win-back offers for High-Value At Risk customers | 13,739 valuable customers (R$4.23M past spend) have gone quiet | 🔴 High |
| 2 | 📦 Sync seller stock to cut unavailable orders | 609 orders (R$126.5K) failed this way | 🔴 High |
| 3 | 🔁 Add a second-purchase incentive after the first delivery | 97% of customers never return | 🔴 High |
| 4 | ⏱️ Make delivery promises more realistic, and review late sellers and regions first | Late orders repeat less and get worse reviews | 🟡 Medium |
| 5 | 🔍 Monitor orders stuck in "shipped" or "processing" | About R$315K could turn into leakage | 🟡 Medium |

---

## ⚠️ Limitations

- 📅 The dataset ends in 2018, so "recent" is measured from the last order date in the data.
- 🔗 Late delivery is *linked to* lower repeat purchases. This analysis does not prove it is the cause.
- 📦 Customer behavior uses delivered orders only, and the lost-revenue estimate uses the average order value.

---

## ▶️ How to Run

1. Download the **Olist Brazilian E-Commerce Public Dataset** from Kaggle and place the CSVs in a `Data/` folder.
2. Create a MySQL database:
   ```sql
   CREATE DATABASE olist;
   ```
3. Install the libraries:
   ```
   pip install pandas sqlalchemy pymysql cryptography
   ```
4. In each Python script, replace `YOUR_PASSWORD` with your own MySQL password.
5. Run the Python scripts in numeric order, then run `sql/analysis_queries.sql` in MySQL Workbench.
6. Open `dashboard/leaky_bucket.pbix` in Power BI Desktop.

---

## 📚 Data Source

Olist Brazilian E-Commerce Public Dataset (Kaggle), released by Olist under the CC BY-NC-SA 4.0 licence. The raw data is not included in this repository.

---

