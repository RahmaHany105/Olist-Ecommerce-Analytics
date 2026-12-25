# Olist E-Commerce Analytics

### End-to-End Data Analytics & Business Intelligence Project

A comprehensive e-commerce analytics project built using **Python, PostgreSQL, SQL, and Power BI**, based on the Brazilian Olist E-Commerce dataset.

The project transforms raw e-commerce data into structured datasets, analytical database views, business insights, and an interactive multi-page Power BI dashboard.

---

## Dashboard Preview

The Power BI report is designed with a premium **Sage & Ivory – 3D Glassmorphism** visual identity, featuring interactive visualizations, KPI cards, and business-focused insights.

### 01 – Executive Overview
![Executive Overview](docs/overview.png)

### 02 – Sales & Products
![Sales & Products](docs/sales.png)

### 03 – Customer Analytics
![Customer Analytics](docs/customers.png)

### 04 – Payments & Delivery
![Payments & Delivery](docs/payments.png)

---

## Project Objectives

- Analyze overall e-commerce business performance.
- Identify monthly sales trends and top-performing product categories.
- Understand customer purchasing behavior and repeat purchases.
- Evaluate payment methods and transaction patterns.
- Measure delivery performance and customer satisfaction.
- Build an interactive Business Intelligence solution to support data-driven decisions.

---

## Technologies Used

- **Python:** Data cleaning, preparation, and exploratory data analysis.
- **Pandas & NumPy:** Data manipulation and analysis.
- **PostgreSQL:** Relational database design and data storage.
- **SQL:** Business analysis, aggregations, and analytical views.
- **Power BI:** Data modeling, DAX measures, and interactive dashboards.
- **Deneb:** Custom data visualizations.

---

## Project Workflow

### 1. Data Collection
Collected and explored the Brazilian Olist E-Commerce dataset, consisting of 9 original CSV files.

### 2. Data Cleaning & Preparation
Used Python and Pandas to:
- Inspect data structures and data types.
- Analyze missing values.
- Identify and handle exact duplicate records.
- Check data consistency and referential integrity.
- Preserve original raw datasets.
- Generate separate cleaned datasets.
- Add category translation data.

### 3. Exploratory Data Analysis (EDA)
Performed business-focused analysis covering:
- Overall business performance.
- Monthly sales performance.
- Product category performance.
- Customer behavior.
- Payment performance.
- Review performance.
- Delivery performance.

### 4. Database Engineering
Designed and implemented a relational PostgreSQL database with 8 main tables, primary keys, foreign keys, and relationships.

### 5. SQL Analytics
Developed analytical SQL queries and created 6 views to support business analysis:
- Monthly Performance
- Category Performance
- Payment Performance
- Customer Behavior
- Review Performance
- Delivery Performance

### 6. Power BI Development
Connected Power BI to PostgreSQL and developed:
- Relational data model.
- Date dimension.
- Centralized DAX measures.
- Interactive report pages.
- Custom visualizations and business KPIs.

---

## Power BI Dashboard Pages

The report consists of four main analytical pages:

| Page | Description |
|---|---|
| Executive Overview | Overall business performance, KPIs, monthly sales, and order status. |
| Sales & Products | Sales trends, product categories, revenue, and freight analysis. |
| Customer Analytics | Customer distribution, purchasing behavior, repeat customers, and reviews. |
| Payments & Delivery | Payment methods, installments, delivery performance, and order status. |

Additional report features:
- Interactive slicers and filters.
- Cross-filtering and cross-highlighting.
- Custom tooltips.
- Category Detail drill-through.
- Page navigation.
- Dynamic KPI cards.

---

## Data Model

The database contains the following 8 main tables:

| Table | Description |
|---|---|
| customers | Customer information |
| orders | Order details and timestamps |
| products | Product information and categories |
| sellers | Seller information |
| order_items | Products included in each order |
| payments | Payment transactions |
| reviews | Customer reviews and scores |
| category_translation | Product category translations |

Orders is the central table in the Power BI model.

Main relationships:
- Customers → Orders
- Dim_Date → Orders
- Orders → Order Items
- Orders → Payments
- Orders → Reviews
- Products → Order Items
- Sellers → Order Items
- Category Translation → Products

Relationships use appropriate cardinality and single-direction filtering, with additional filtering behavior implemented where required.

---

## Key Business Insights

The analysis revealed several important findings:

- **99,441 total orders** across the dataset.
- **13.59 million BRL** in total product sales.
- **96,096 unique customers**.
- **112,650 order items**.
- **96,478 delivered orders**.
- **625 canceled orders**.
- **4.09 average review score**.
- **91.89% on-time delivery rate**.
- **12.56 days average delivery time**.
- November 2017 was the peak month, generating approximately **1.01 million BRL** in sales and 7,544 orders.
- Only 2,997 customers made repeat purchases, highlighting an opportunity to improve customer retention.
- Credit Card was the leading payment method by payment value.

---

## Key Metric Definitions

- **Total Sales:** Sum of order item prices.
- **Total Freight:** Sum of freight values.
- **Total Revenue:** Total Sales + Total Freight.
- **Average Order Value:** Total Sales divided by orders containing items.
- **On-Time Delivery:** Delivered orders meeting the estimated delivery timestamp.
- **Delivery Time:** Fractional days between purchase and actual delivery, for delivered orders only.
- **Positive Reviews:** Review scores of 4 or 5.
- **Negative Reviews:** Review scores of 1 or 2.
- **Repeat Customers:** Customers with more than one order.

Payment value is analyzed separately from product sales because the two metrics have different calculation bases.

---

## Project Structure

```text
Olist-Ecommerce-Analytics/
│
├── data/
│   ├── raw/
│   └── cleaned/
│
├── notebooks/
│   └── Python notebooks
│
├── sql/
│   ├── Database schema
│   ├── Analysis queries
│   └── Analytical views
│
├── powerbi/
│   └── Power BI project files
│
├── docs/
│   ├── overview.png
│   ├── sales.png
│   ├── customers.png
│   ├── payments.png
│   └── DAX_MEASURES.md
│
├── .gitignore
└── README.md
```

---

## How to Run the Project

### 1. Download the Dataset

Download the original Brazilian Olist E-Commerce dataset from Kaggle:

[Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Place the original files inside `data/raw/`.

### 2. Prepare the Data

Run the Python notebooks to inspect, clean, and prepare the datasets.

The cleaned datasets should be generated inside `data/cleaned/`.

### 3. Set Up PostgreSQL

Create the PostgreSQL database and execute the SQL scripts inside the `sql/` directory.

Import the cleaned CSV files into their corresponding tables.

### 4. Open the Power BI Project

Use a current version of Power BI Desktop.

1. Extract the project folder.
2. Open `powerbi/Olist_Ecommerce_Analytics.pbip`.
3. If the project does not open, enable the required Power BI Project and TMDL preview features if necessary.
4. Go to Home → Transform Data → Edit Parameters.
5. Set `DataFolder` to the full path of your `data/cleaned` folder, without a trailing backslash.
6. Click Refresh.
7. Allow the Deneb custom visual if prompted.

If Deneb is missing, install it from Power BI's Get More Visuals / AppSource.

### 5. Save as Power BI Desktop File

After successfully refreshing the report:

Go to File → Save As and save the report as:

`Olist_Ecommerce_Analytics.pbix`

---

## Dependencies

- Python
- Pandas
- NumPy
- PostgreSQL
- Power BI Desktop
- Deneb Custom Visual
- Segoe UI Font

---

## Data Validation

The main analytical metrics were checked against the cleaned CSV datasets using Python, with matching calculation definitions.

| Metric | Validated Result |
|---|---:|
| Total Orders | 99,441 |
| Delivered Orders | 96,478 |
| Canceled Orders | 625 |
| Total Sales | 13,591,643.70 |
| Total Freight | 2,251,909.54 |
| Unique Customers | 96,096 |
| Order Items | 112,650 |
| One-Time Customers | 93,099 |
| Repeat Customers | 2,997 |
| Average Review Score | 4.086 |
| Orders with Reviews | 98,673 |
| Average Delivery Time | 12.56 days |
| On-Time Delivery Rate | 91.89% |
| Peak Sales Month | November 2017 |

The Power BI report definitions are aligned with these analytical calculations.

**Validation Status:** Python-based metric validation completed. Full Power BI Desktop execution and interactive behavior still require final testing.

---

## Project Status

The Python data preparation, exploratory analysis, PostgreSQL database, SQL analytical queries, and six analytical views have been completed.

The Power BI report development and final validation are part of the dashboard delivery stage.

---

## Author

**Olist E-Commerce Analytics**

End-to-End Data Analytics & Business Intelligence Project.

**Tools:** Python | Pandas | NumPy | PostgreSQL | SQL | Power BI | DAX | Deneb