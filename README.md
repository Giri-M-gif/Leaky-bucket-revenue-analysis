# 🪣 Leaky Bucket: Revenue Leakage and Customer Intelligence

An end-to-end analysis of about 99,000 real e-commerce orders, built with Python, MySQL and Power BI. The project answers two business questions:

1. Where is revenue silently escaping?
2. Do operational failures, such as late delivery, stop customers from coming back?


## 🎯 Key findings

| Area | Finding |
|---|---|
| Revenue leakage | **R$269.7K (1.68% of R$16.01M)** was lost to canceled and unavailable orders |
| Shipping | Freight equals **16.57%** of product sales |
| Retention | Only **3.12%** of 93,357 customers ever bought a second time |
| At-risk customers | **13,739 high-value customers (14.7%)** bought once and went quiet, holding **R$4.23M** in past spend |
| Delivery impact | Late first orders repeat at **2.54%** vs **3.04%** for on-time orders, a gap of 0.50 percentage points (about 38 lost repeat buyers, roughly R$6.1K) |

The full write-up is in [REPORT.md](REPORT.md).


## 🗂️ Dataset

**Olist Brazilian E-Commerce Public Dataset** (Kaggle): 99,441 orders placed between 2016 and 2018, spread across 9 linked tables.

| Table | Contents |
|---|---|
| `orders` | One row per order, with status and key dates |
| `order_items` | Products in each order, with price and freight value |
| `order_payments` | Payment type and amount (one order can have several payments) |
| `order_reviews` | Review score and comments |
| `customers` | Customer location and IDs |
| `products` | Product category and size |
| `sellers` | Seller location |
| `geolocation` | Zip code coordinates |
| `product_category_name_translation` | Portuguese to English category names |

## 🧰 Tools

| Tool | Use in this project |
|---|---|
| Python (pandas, SQLAlchemy, PyMySQL) | Loading data, exploration, RFM scoring |
| MySQL | Joins, CTEs, window functions, views |
| Power BI | DAX measures, slicers, dashboard design |

## 📁 Project structure

```
leaky-bucket/
├── python/
│   ├── 00_explore_orders.py          # first look at the data
│   ├── 01_load_data_to_mysql.py      # loads the 9 CSV files into MySQL
│   ├── 02_python_analysis.py         # leakage, late rate and repeat-buyer numbers
│   ├── 03_rfm_segmentation.py        # RFM scores and customer segments
│   └── 04_export_for_powerbi.py      # exports tables for the dashboard
├── sql/
│   └── analysis_queries.sql          # 3 views and 11 business questions
├── dashboard/
│   ├── leaky_bucket.pbix
│   └── screenshots/
├── REPORT.md
└── README.md
```

## 🔬 Methodology

### 1. Load (Python)
All 9 CSV files were read with pandas, date columns were converted to real dates, and each file was written to a MySQL table in the `olist` database.

### 2. Explore (Python)
First answers came from pandas: order status counts, lost revenue, freight share, late-delivery rate and repeat-buyer rate.

### 3. Analyze (SQL)
Deeper questions that need several tables joined together were answered in MySQL.

| Question | Technique |
|---|---|
| How much revenue was lost to canceled and unavailable orders? | JOIN, GROUP BY, CASE WHEN |
| Which categories carry the heaviest shipping cost? | Multi-table JOIN, HAVING |
| Where do payments and item values not match? | CTEs |
| Which sellers have the most problem orders? | JOIN, GROUP BY |
| Do customers with a late first order come back less? | Window functions (`ROW_NUMBER`, `COUNT OVER`), views |
| Does the first review score predict a return? | Views, aggregation |
| How do monthly cohorts retain? | `DATE_FORMAT`, cohort logic |
| Which valuable customers have stopped buying? | Subquery, `DATE_SUB` |

Three views (`review_per_order`, `first_order_summary`, `customer_value`) feed both Python and Power BI.

### 4. Segment (Python)
Customers were scored with RFM and placed into seven segments (see below).

### 5. Visualize (Power BI)
Python exported the final tables as CSV files, which were loaded into Power BI and turned into a three-page dashboard.

### Data decisions worth noting

- **Customer identity:** `customer_id` changes with every order, so the real person is `customer_unique_id`. Using the wrong one would make everyone look like a one-time buyer.
- **Lost revenue source:** unavailable orders often have no rows in `order_items`, so lost revenue is calculated from `order_payments` instead.
- **Split payments:** one order can be paid in several parts, so payments are summed per order before joining.
- **Dataset end date:** the data ends in 2018, so "recent" and "6 months ago" are measured from the last order in the data, not today.

## 👥 Customer segmentation (RFM)

Each customer is scored on three measures:

| Measure | Question | Scoring |
|---|---|---|
| Recency (R) | How recently did they buy? | Days since last order, 5 equal groups (5 = most recent) |
| Frequency (F) | How often do they buy? | 1 order = 1, 2 orders = 2, 3 or more = 3 |
| Monetary (M) | How much did they spend? | Total spent, 5 equal groups (5 = highest) |

Frequency uses a simple rule because about 97% of customers bought only once, so splitting into five equal groups is not possible.

| Segment | Rule | Customers | Share |
|---|---|---|---|
| New Customers | One purchase, very recent | 36,224 | 38.8% |
| Lost | One purchase, long ago, low value | 22,488 | 24.1% |
| Needs Attention | All other single-purchase customers | 18,105 | 19.4% |
| High-Value At Risk | One purchase, high spend, long silence | 13,739 | 14.7% |
| Champions | Repeat buyers who bought recently | 1,209 | 1.3% |
| Repeat But Fading | Repeat buyers who went quiet | 988 | 1.1% |
| Loyal | Repeat buyers, fairly recent | 604 | 0.6% |

The High-Value At Risk segment is the rescue list: 14.7% of customers, holding about 27% of segment revenue (R$4.23M).

## 📐 Power BI measures

| Measure | Purpose |
|---|---|
| `Total Revenue` | Sum of payments across all orders |
| `Lost Revenue` | Revenue from canceled and unavailable orders |
| `Lost Percent` | Lost revenue as a share of total revenue |
| `Repeat Rate` | Share of customers with more than one order |
| `On-Time Repeat` / `Late Repeat` | Repeat rate split by delivery result |
| `Repeat Gap` | On-time repeat rate minus late repeat rate |
| `Customers Lost To Late Delivery` | Repeat gap multiplied by the number of late customers |
| `Revenue Lost To Late Delivery` | Lost customers multiplied by average order value |

## ✅ Recommendations

| # | Action | Why | Priority |
|---|---|---|---|
| 1 | Run win-back offers for High-Value At Risk customers | 13,739 valuable customers (R$4.23M past spend) have gone quiet | High |
| 2 | Sync seller stock to cut unavailable orders | 609 orders (R$126.5K) failed this way | High |
| 3 | Add a second-purchase incentive after the first delivery | 97% of customers never return | High |
| 4 | Make delivery promises more realistic, and review late sellers and regions first | Late orders repeat less and get worse reviews | Medium |
| 5 | Monitor orders stuck in "shipped" or "processing" | About R$315K could turn into leakage | Medium |

## ⚠️ Limitations

- Late delivery is linked to lower repeat purchases, but this analysis does not prove it is the cause. Late orders may also differ by region, seller or product.
- The lost-revenue estimate multiplies the repeat-rate gap by the average order value, so it is an approximation.
- Customer behavior uses delivered orders only.
- The dataset ends in 2018, so findings describe that period.

## ▶️ How to run

1. Download the **Olist Brazilian E-Commerce Public Dataset** from Kaggle and place the CSV files in a `Data/` folder.
2. Create the database in MySQL:
   ```sql
   CREATE DATABASE olist;
   ```
3. Install the Python libraries:
   ```
   pip install pandas sqlalchemy pymysql cryptography
   ```
4. In each Python script, replace `YOUR_PASSWORD` with your own MySQL password.
5. Run the Python scripts in numeric order.
6. Run `sql/analysis_queries.sql` in MySQL Workbench to create the views and answer the questions.
7. Open `dashboard/leaky_bucket.pbix` in Power BI Desktop.

## 🔭 Future improvements

- Compare late-delivery rates by seller and state to find the worst offenders.
- Measure delivery delay in days, rather than a simple late/on-time flag.
- Add a cohort retention heatmap to the dashboard.
- Connect Power BI directly to MySQL so the dashboard refreshes automatically.

## 📚 Data source

Olist Brazilian E-Commerce Public Dataset (Kaggle), released by Olist under the CC BY-NC-SA 4.0 licence. The raw data is not included in this repository.

