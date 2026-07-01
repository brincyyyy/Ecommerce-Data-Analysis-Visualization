# Online Retail Sales & Customer Analytics (Tata Data Visualization)

This repository contains a comprehensive data analytics project focused on sales performance and customer behavior analysis using a transactional dataset from an online retail store. The project includes data loading scripts, SQL analytical queries, and a Power BI dashboard for visual reporting. (An extension of the Tata Data Visualization job simulation)

---

## 📊 Project Overview
The objective of this project is to analyze transactional data from a UK-based non-store online retail business to extract actionable business insights. The analysis spans across:
- **Key Performance Indicators (KPIs)**: Total sales, transaction volumes, unique customer counts, and average order value.
- **Monthly Performance & Trends**: Tracking revenue growth and transaction volume over time.
- **Product & Geographic Analysis**: Identifying top-performing products and key revenue-generating countries.
- **Customer Profiling**: Basic Recency, Frequency, and Monetary (RFM) insights.
- **Cancellations & Return Rates**: Understanding return frequencies and their impact on revenue.

---

## 📁 Repository Structure
```bash
├── Online Retail.xlsx     # Raw transactional dataset (Excel format)
├── Vizuals.pbix           # Power BI Dashboard file containing the visualizations
├── load_data.py           # Python script to load Excel data into SQLite DB
├── queries.sql            # SQL script containing database analysis queries
├── .gitignore             # Git ignore file (excludes database file and cache)
└── README.md              # Project documentation (this file)
```

---

## 🛠️ Getting Started & Local Setup

### 1. Prerequisites
To run the database loading script and execute the SQL queries, you need:
- **Python 3.x**
- **openpyxl** library (for Excel parsing)
- **sqlite3** (pre-installed with Python)

You can install `openpyxl` using `pip`:
```bash
pip install openpyxl
```

### 2. Load the Dataset into SQLite
Run the Python script `load_data.py` to parse `Online Retail.xlsx` and load it into a local SQLite database named `online_retail.db` (which will be automatically created in the project folder):
```bash
python load_data.py
```
*Note: This script uses batch insertion and temporarily disables synchronous journaling to optimize data loading, completing in under 3 minutes.*

### 3. Run the SQL Queries
Once the database is created, you can execute the queries in `queries.sql` using any SQLite client (like DB Browser for SQLite, DBeaver, or via the command line):
```bash
sqlite3 online_retail.db -header -column ".read queries.sql"
```

---

## 🗄️ Database Schema & Data Dictionary
The `sales` table (linked to the raw table `online_retail`) contains the following columns:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| **InvoiceNo** | TEXT | 6-digit transaction identifier. If it starts with 'C', it represents a cancellation. |
| **StockCode** | TEXT | 5-digit unique product identifier. |
| **Description** | TEXT | Nominal name of the product. |
| **Quantity** | INTEGER | Number of items purchased per transaction. |
| **InvoiceDate** | TEXT | Date and time the transaction was generated (formatted as `YYYY-MM-DD HH:MM:SS`). |
| **UnitPrice** | REAL | Unit price of the product in British pounds Sterling (£). |
| **CustomerID** | INTEGER | 5-digit unique customer identifier. |
| **Country** | TEXT | Name of the country where the customer resides. |

---

## 📈 SQL Queries Included
The `queries.sql` file contains a curated set of queries for deep analysis:
1. **Overview & Summary**: Basic row count, unique products, unique customers, and total revenue.
2. **Data Integrity & Quality Check**: Missing customer count and invalid unit prices check.
3. **Transaction Distribution**: Geographic breakdown of order frequency and percentages.
4. **Key Sales Performance Metrics**:
   - Daily and Monthly sales trends.
   - Most common products by frequency.
   - Average Order Value (AOV) metrics.
   - Top 10 products by units sold and revenue.
5. **Customer Behavior**:
   - Identification of high-value customers (top spent).
   - Base metrics for Recency, Frequency, and Monetary (RFM) segmentation.
   - Cancellation and return rate metrics.

---

## 🔮 Power BI Visualization
The `Vizuals.pbix` file contains a fully interactive dashboard designed to communicate these insights to stakeholders. Open the file in **Power BI Desktop** to view:
- Sales performance overview dashboard.
- Country and regional performance maps.
- Product demand analysis and cohort tracking.
