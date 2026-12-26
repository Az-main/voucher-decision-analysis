# Project data

Downloaded 23 December 2026. Treat everything in `raw/` as read-only: save cleaned copies elsewhere.
Do not upload the raw files to GitHub; link to the sources instead.

| File in `raw/` | Contents | Source | Licence |
|---|---|---|---|
| `hillstrom/hillstrom_email_2008.csv` | 64,000 customers, 12 columns, three randomised e-mail groups | http://www.minethatdata.com/Kevin_Hillstrom_MineThatData_E-MailAnalytics_DataMiningChallenge_2008.03.20.csv | None stated |
| `online_retail_ii/online_retail_II.xlsx` | 1,067,371 rows in two sheets (`Year 2009-2010`, `Year 2010-2011`) | https://archive.ics.uci.edu/dataset/502/online+retail+ii | CC BY 4.0 |
| `bangladesh_bank_mfs/tab9.pdf` | Monthly MFS transactions, Aug 2025 to Oct 2026, amounts in million Tk | https://www.bb.org.bd/econdata/fin_digitalfstat/tab9.pdf | None stated |

## Watch out for

- **Bangladesh Bank:** the PDF's own note says Nagad data is missing from March 2025 to February 2026
  and resumes in March 2026. The jump in March 2026 is therefore not all real growth.
- **Bangladesh Bank:** the file at this link appears to be a rolling table, so keep this copy.
- **Hillstrom:** 6,562 rows are exact copies of another row. There is no customer ID, so they may be
  different customers with the same values. Keep them and say why in the report.

## SHA-256 checksums

```
3f8e5c31756ea233d7d7d806e086300cd92091591a25cb54e6c5900537e676bf *bangladesh_bank_mfs/tab9.pdf
0e5893329d8b93cefecc571777672028290ab69865718020c78c7284f291aece *hillstrom/hillstrom_email_2008.csv
bcbe73b35f5b7babf197fb0cb983a11f5d9ff929078d4aa53d171b1f2df2e980 *online_retail_ii/online_retail_II.xlsx
```
