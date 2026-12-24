# Olist E-commerce: SQL Case Study

**Real data · MySQL 8 · 21 business questions · 100k orders**

An end-to-end SQL analysis of **real orders from Olist**, a Brazilian marketplace platform: about 100,000 orders, 93,000 customers and 3,000 sellers across 8 linked tables (2016–2018). It answers the questions an e-commerce leadership team would ask about growth, retention, delivery, reviews, categories, sellers, payments and freight, and turns the answers into recommendations.

![Schema](images/00_schema.png)

## Business questions

| # | Question | File |
|---|---|---|
| Q01–Q03 | Is the data complete and consistent? | `sql/02_data_quality.sql` |
| Q04–Q07 | How big is the business, how fast is it growing, when do people buy? | `sql/03_sales_overview.sql` |
| Q08–Q10 | Do customers come back? Which states matter most? | `sql/04_customers_retention.sql` |
| Q11–Q12 | How fast are deliveries, how often late, and where? | `sql/05_delivery_performance.sql` |
| Q13–Q14 | Does a late delivery hurt the review score? | `sql/06_reviews_vs_delivery.sql` |
| Q15–Q16 | Which categories drive revenue, and which disappoint? | `sql/07_products_categories.sql` |
| Q17–Q18 | How concentrated is revenue across sellers? Who delivers late? | `sql/08_sellers.sql` |
| Q19–Q21 | How do customers pay, and how much does freight cost by region? | `sql/09_payments_freight.sql` |

Every query's output is saved in [`results/`](results/) as a CSV.

## Key findings

**Headline (delivered orders):** 96,478 orders · 93,358 customers · BRL 13.2M revenue · BRL 137 average order value · 1.14 items per order.

### 1. Growth came from more customers, not bigger baskets
Jan–Aug 2018 revenue was **BRL 7.22M vs BRL 2.99M in Jan–Aug 2017 (+141%)**, with orders up 140%. Average order value stayed flat (BRL 136.1 → 136.8). **Black Friday (Nov 2017)** was the biggest month: 7,289 orders, +52% over October.

![Monthly revenue](images/01_monthly_revenue.png)

### 2. Only 3% of customers ever order again
Just **2,801 of 93,358 customers (3.0%)** placed a second delivered order. In every monthly cohort, **fewer than 1% bought again the next month**. The business runs almost entirely on new customers.

### 3. Late deliveries destroy reviews
On-time orders average **4.29★**, late orders **2.57★**. **54% of late orders get a 1–2★ review vs 9% of on-time orders.** Orders 8+ days late get a 1★ review **70% of the time**.

![Reviews vs delivery](images/03_reviews_vs_delivery.png)

### 4. Peaks break logistics, and the Northeast suffers most
The late-delivery rate jumped to **14.3% in Nov 2017** and **16–21% in Feb–Mar 2018**, against 3–5% in normal months. By state, **MA (19.7%), CE (15.3%), BA (14.0%) and RJ (13.5%)** are worst. RJ matters most because it's the #2 market (13.3% of revenue). SP, the biggest market, is at 5.9%.

![Late by month](images/02_late_deliveries_by_month.png)
![Late by state](images/05_late_by_state.png)

### 5. Revenue is concentrated in a few categories and sellers
- The **top 15 of 70+ categories bring 76% of revenue**. Health & beauty (9.3%) and watches & gifts (8.8%) lead, and watches & gifts earns BRL 212 per order.
- **The top 10% of sellers bring 67% of revenue; the top 1% bring 26%.**
- Office furniture has the worst reviews (3.49★, 26% bad reviews).

![Category Pareto](images/04_category_pareto.png)

### 6. Instalments drive big baskets, and freight hurts the North
- Credit cards carry **78% of payment value**. **69% of card payments above BRL 500 are split into 6+ instalments.**
- Freight is **16.6% of item value overall**, but **23–28% in North/Northeast states** (RR 28.1%, MA 26.3%) vs **13.9% in SP**.

![Instalments](images/06_installments_by_basket.png)

## Recommendations

1. **Plan logistics capacity for peaks.** Add carrier capacity and pad delivery promises before Black Friday and in Feb–Mar. Late orders lose about 1.7 stars on average.
2. **Set regional delivery targets for the Northeast and RJ.** Use regional carriers or stock closer to customers, and track late % weekly by state.
3. **Launch retention.** A 3% repeat rate is the biggest opportunity: post-delivery coupons, a second-order offer within 30 days, and win-back emails at 60/90 days.
4. **Introduce a seller scorecard.** Monitor the high-revenue sellers closely, and penalise or coach sellers above 15% late.
5. **Use instalments and freight as growth levers.** Highlight "up to 10× interest-free" on high-value categories, and test freight subsidies in North/Northeast states where freight is a quarter of the price.

## SQL techniques used

| Technique | Where |
|---|---|
| CTEs (`WITH`) | Q05, Q08, Q09, Q13, Q15, Q17 |
| Window functions: `LAG`, running `SUM() OVER`, `RANK`, `PERCENT_RANK` | Q05, Q12, Q15, Q17 |
| Share of total with `SUM(SUM(x)) OVER ()` | Q10, Q15, Q19 |
| Cohort retention with `TIMESTAMPDIFF` and conditional `COUNT(DISTINCT CASE …)` | Q09 |
| Conditional aggregation and `CASE` buckets | Q07, Q13, Q20 |
| Date functions: `DATE_FORMAT`, `DATEDIFF`, `DAYNAME`, `HOUR` | Q05–Q07, Q11 |
| `HAVING` with minimum sample sizes | Q12, Q16, Q18 |
| Anti-joins for data-quality checks | Q03 |
| Bulk loading with `LOAD DATA LOCAL INFILE`, `NULLIF`, Windows line endings | `01_load_data.sql` |

## Data-quality notes

- 8 orders are marked *delivered* but have no delivery date, so they're excluded from delivery metrics.
- 610 products have no category ("unknown" in Q15).
- **`customer_id` is unique per order**: use `customer_unique_id` to count real customers.
- 814 review IDs repeat across orders (one review can cover several orders). This is a known quirk of the dataset.
- One review ends with a backslash, so loading uses `ESCAPED BY ''`. Without it, MySQL merges two rows.

## How to run

```bash
# 1. unzip both files in data/ into the data/ folder
# 2. create the tables and load the CSVs (MySQL 8)
mysql -u root -p < sql/00_create_schema.sql
mysql --local-infile=1 -u root -p olist < sql/01_load_data.sql
# 3. run all 21 queries and save results/*.csv
pip install mysql-connector-python pandas matplotlib
python scripts/run_queries.py --user root --password YOUR_PASSWORD
# 4. rebuild the charts
python scripts/make_charts.py
```

You can also open any file in `sql/` in MySQL Workbench and run the queries one by one.

## Repository structure

```
├── data/        Olist CSVs (2 zips) + source and licence
├── sql/         00 schema · 01 load · 02–09 analysis (21 questions)
├── results/     one CSV per question
├── images/      charts used in this README
└── scripts/     run_queries.py · make_charts.py
```

## Credits

Data: [Olist / Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0. Analysis by **Aniket Patil**, Senior Data Analyst · [LinkedIn](https://www.linkedin.com/in/aniket-v-patil) · [Portfolio](https://aniketvpatil1144.github.io)
