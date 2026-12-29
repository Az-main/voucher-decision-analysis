# When is a voucher worth giving, and to whom?

Shops often send vouchers to everyone, including people who would have bought anyway.
This project uses SQL, customer models and a randomised experiment to find
which customers are worth a voucher.

**Status:** the analysis and customer models are complete. The Power BI report is in progress.

## Main findings

1. **A few customers bring most of the sales.** Champions (recent, frequent buyers)
   are 24% of customers but 70% of revenue.
2. **Long-quiet customers waste the fewest vouchers.** Among people who last bought
   9-12 months ago, about 74% of buyers after a message were truly new: they would not
   have bought without it (95% range 56-84%). For customers who bought in the last
   3 months, it was 45%.
3. **Sending to everyone does not clearly pay.** With a Tk 1,000 order, an 18% margin,
   a Tk 100 voucher and a free message, only the 9-12 month group passes:
   about Tk 342 profit per 1,000 customers (95% range 41 to 643).
4. **Loyal customers mostly buy anyway.** In the group with the lowest churn risk, 93%
   bought again within 3 months, so a voucher could add very little there.
5. **Strong product pairs need no discount.** In the strongest pair, 79% of buyers already
   take both products. Showing them together is free.

### Give, test or skip?

An example shop with 30,000 customers, an 18% margin and 100 vouchers for each of two offers:

| Case | Decision | Expected profit of our plan (95% range) | Vouchers spread evenly |
|---|---|---|---|
| Tk 1,000 order, free message | **Give** to customers quiet for 9-12 months | Tk 2,736 (301 to 5,160) | -Tk 3,616 |
| Tk 1,000 order, SMS at Tk 0.30 | **Test** on a small group first | Tk 336 (-2,099 to 2,760) | -Tk 9,452 |
| Tk 1,000 order, SMS at Tk 0.70 | **Skip** | Tk 0 (send nothing) | -Tk 17,233 |
| Tk 2,000 order, SMS at Tk 0.30 | **Give** | Tk 12,394 (6,053 to 18,982) | Tk 6,933 |

We also planned with a random half of the customers and measured profit on the other half,
100 times. Profits were lower than expected, the second case lost money on average, and in
the last case our plan did no better than spreading vouchers evenly.

## How it works

| Step | SQL | Notebook |
|---|---|---|
| Load the raw data | | [01_setup](notebooks/01_setup.ipynb) |
| Clean 1.07 million rows and remove reversed orders | [01](sql/01_clean_sales.sql), [02](sql/02_remove_reversals.sql) | [02_clean_sales](notebooks/02_clean_sales.ipynb) |
| Sales KPIs | [03](sql/03_sales_kpis.sql) | [03_sales_kpis](notebooks/03_sales_kpis.ipynb) |
| RFM customer segments | [04](sql/04_rfm.sql) | [04_rfm](notebooks/04_rfm.ipynb) |
| A/B test | [05](sql/05_campaign.sql) | [05_ab_test](notebooks/05_ab_test.ipynb) |
| Profit and Give / Test / Skip decisions | [06](sql/06_voucher_decisions.sql) | [06_voucher_decisions](notebooks/06_voucher_decisions.ipynb) |
| Tables for Power BI | [07](sql/07_power_bi_tables.sql) | [07_power_bi_export](notebooks/07_power_bi_export.ipynb) |
| Customer groups with K-Means | | [08_kmeans](notebooks/08_kmeans.ipynb) |
| Products bought together (Apriori) | [08](sql/08_basket_items.sql) | [09_bundles](notebooks/09_bundles.ipynb) |
| Churn: Logistic Regression, XGBoost, SHAP | [09](sql/09_churn.sql) | [10_churn](notebooks/10_churn.ipynb) |
| Best use of limited vouchers (PuLP) | [10](sql/10_voucher_plan.sql) | [11_voucher_plan](notebooks/11_voucher_plan.ipynb) |
| Customer value (BG/NBD and Gamma-Gamma) | [11](sql/11_customer_value.sql) | [12_customer_value](notebooks/12_customer_value.ipynb) |

## How well do the models work?

Churn and customer value were tested on a later period the models had not seen.

| Model | Result | Simple rule |
|---|---|---|
| K-Means | 4 groups, silhouette 0.37 (moderate separation) | Largely agrees with the RFM segments |
| Apriori | 42 rules, all present in both years | |
| Churn (Logistic Regression) | ROC-AUC 0.748 | 0.728 (fewest orders) |
| Customer value | Ranking score 0.626 | 0.573 (past spend) |

The models beat simple rules only slightly, so a small shop could start with the rules.

**Tools:** DuckDB SQL, Python (pandas, statsmodels, scikit-learn, XGBoost, PuLP, matplotlib), Excel, Power BI

## Data

- **Online Retail II** (UCI): 1,067,371 sales rows from a UK online shop, 2009-2011
- **Hillstrom e-mail experiment**: 64,000 customers in three random groups, 2008

The data files are not included. See [data/README.md](data/README.md) for the links.

## Run it

1. Install the packages (tested with Python 3.13): `pip install -r requirements.txt`
2. Download the data into `data/raw/`, using the folders named in [data/README.md](data/README.md).
3. Change `ROOT` in the first cell of each notebook to your project folder.
4. Run the notebooks in order, 01 to 12.

## Limits

- The experiment tested e-mails at a US shop in 2008, not vouchers in Bangladesh.
- Order sizes and margins are assumptions, not real shop data.
- The 9-12 month group is the most promising, but the difference between groups
  just misses the usual 5% significance level (p = 0.051).
- The two datasets come from different shops, so their customers are not linked.
- "Churned" means no order for 91 days. Some of those customers may come back later.
- Customer value is revenue, not profit. It was checked over 6 months, so the 12-month
  values are for comparing customers, not a sales forecast.

## Team

Azmain Islam and Samanta Rahman Roza

## License

The code in this project is released under the [MIT License](LICENSE).

The datasets are not included and are not covered by this license:
- Online Retail II (UCI Machine Learning Repository): CC BY 4.0
- Hillstrom e-mail dataset: no license stated, see the original source
