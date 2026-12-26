# When is a voucher worth giving, and to whom?

Shops often send vouchers to everyone, including people who would have bought anyway.
This project uses SQL, customer segmentation and a randomised experiment to find
which customers are worth a voucher.

**Status:** the main analysis is complete. Customer modelling and the Power BI report are in progress.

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

**Tools:** DuckDB SQL, Python (pandas, statsmodels, matplotlib), Excel, Power BI

## Data

- **Online Retail II** (UCI): 1,067,371 sales rows from a UK online shop, 2009-2011
- **Hillstrom e-mail experiment**: 64,000 customers in three random groups, 2008

The data files are not included. See [data/README.md](data/README.md) for the links.

## Run it

1. Install the packages: `pip install -r requirements.txt`
2. Download the data into `data/raw/`, using the folders named in [data/README.md](data/README.md).
3. Change `ROOT` in the first cell of each notebook to your project folder.
4. Run the notebooks in order, 01 to 07.

## Limits

- The experiment tested e-mails at a US shop in 2008, not vouchers in Bangladesh.
- Order sizes and margins are assumptions, not real shop data.
- The 9-12 month group is the most promising, but the difference between groups
  just misses the usual 5% significance level (p = 0.051).
- The two datasets come from different shops, so their customers are not linked.
