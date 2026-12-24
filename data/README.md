# Data

**Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), real anonymised orders from the Olist marketplace, Sep 2016 – Oct 2018.

**Licence:** [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Credit to Olist; shared here unchanged for non-commercial learning.

The CSVs are zipped into two files so each stays under GitHub's upload limit. Unzip both into this `data/` folder before loading:

| Zip | Files inside | Rows |
|---|---|---|
| `olist_data_part1_orders_customers.zip` | olist_orders_dataset.csv | 99,441 |
| | olist_customers_dataset.csv | 99,441 |
| | olist_order_payments_dataset.csv | 103,886 |
| `olist_data_part2_items_products_reviews.zip` | olist_order_items_dataset.csv | 112,650 |
| | olist_products_dataset.csv | 32,951 |
| | olist_sellers_dataset.csv | 3,095 |
| | olist_order_reviews_dataset.csv | 99,224 |
| | product_category_name_translation.csv | 71 |

`olist_geolocation_dataset.csv` (1M rows, 61 MB) isn't included: no query here needs it. Download it from Kaggle if you want maps.
