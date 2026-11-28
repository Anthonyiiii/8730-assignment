# BSMM 8730 - Group 2 Assignment

## SmartCentres REIT Data Pipeline and Investment Analysis

This project develops a structured data pipeline and
relational database to support financial and investment
analysis of SmartCentres REIT and its industry peers.

## Project Objectives

- Acquire financial, market, and macroeconomic data.
- Clean, standardize, and validate source datasets.
- Compare SmartCentres with RioCan and Choice Properties.
- Design and implement a relational MySQL database.
- Conduct SQL-based financial and investment analysis.

## Data Sources

- SmartCentres REIT financial reports
- RioCan REIT financial reports
- Choice Properties REIT financial reports
- Yahoo Finance
- Bank of Canada
- Statistics Canada

## Repository Structure

- `data/raw/`: Original source datasets and financial reports.
- `data/processed/`: Cleaned, standardized, and validated datasets.
- `data/integrated/database_ready/`: Six relational datasets for MySQL implementation.
- `data/integrated/analysis/`: Integrated analytical datasets.
- `data/integrated/validation/`: Data quality validation reports.
- `notebooks/`: Python data acquisition, cleaning, validation, and integration notebooks.
- `database/`: MySQL schema, ERD, data import, validation, and analytical SQL scripts.
- `database/investment_analysis.sql`: Complete SQL investment analysis containing 24 analytical queries.
- `analysis/results/`: Ten exported SQL analytical result datasets.
- `analysis/README.md`: SQL analysis methodology, findings, and limitations.





## Current Progress
- Data acquisition completed.
- Market and macroeconomic data cleaning completed.
- SmartCentres, RioCan, and Choice Properties financial data cleaning completed.
- Financial metric harmonization completed.
- Financial, market, and macroeconomic data integration completed.
- Six database-ready datasets prepared and validated.
- Database design and ERD development completed.
- MySQL implementation and data import completed.
- Database structural and integrity validation completed.
- SQL-based investment analysis completed (24 analytical queries).
- Ten selected SQL analysis results exported.
- Full CSV-to-database value reconciliation pending.
- Fresh database reproduction testing pending.
- Data visualization and dashboard development pending.
- Final report and presentation pending.

### Database Design and Implementation

- Designed and implemented a relational MySQL database.
- Created six database tables containing 5,300 records.
- Defined primary keys and foreign key constraints.
- Created an Entity Relationship Diagram (ERD).
- Imported financial, market, and macroeconomic datasets.
- Validated record counts, referential integrity, temporal alignment, and market price consistency.
- Created reusable SQL schema, import, and validation scripts.
- Documented database design and implementation procedures.

For more details, see [Database Documentation](database/README.md).

Full CSV-to-database value reconciliation and fresh database reproduction testing remain pending.


## Data Integration Results

The integration process consolidated financial, market,
and macroeconomic datasets into six relational datasets
for MySQL implementation.

### Database-Ready Tables

| Table | Records | Columns |
|---|---:|---:|
| securities | 4 | 5 |
| metric_definitions | 62 | 4 |
| financial_metrics | 452 | 12 |
| market_prices | 3764 | 11 |
| daily_interest_rates | 973 | 10 |
| monthly_macro | 45 | 16 |
| **Total** | **5300** | **58** |

### Validation Results

- Primary key validation: Passed.
- Foreign key validation: Passed.
- Temporal alignment validation: Passed.
- Record preservation validation: Passed.
- CSV export validation: Passed.
- Duplicate primary keys: 0.
- Missing primary keys: 0.
- Original financial metrics: 62.
- Harmonized financial metric groups: 60.

### Limitations

- Harmonized metric groups do not guarantee accounting
  equivalence across companies.
- Original missing observations and source references
  are preserved.
- Monthly macroeconomic data is aligned by reference
  month rather than actual publication date.
- Retrospective datasets should not be used directly
  for historical trading simulations.
- Full CSV-to-database value reconciliation and fresh
  database reproduction testing remain pending.
  
## SQL Investment Analysis

A total of 24 analytical SQL queries were developed to evaluate SmartCentres REIT and its industry peers across six analytical areas.

| Analysis Area | Queries | Status |
|---|---|---|
| Database Overview | 1–3 | Completed |
| Financial Performance | 4–9 | Completed |
| Peer Comparison | 10–12 | Completed |
| Market Performance and Risk | 13–18 | Completed |
| Macroeconomic Analysis | 19–23 | Completed |
| Integrated Investment Assessment | 24 | Completed |

### Key Findings

- SmartCentres achieved the highest cumulative investment return of 29.77% and annualized return of 7.22% among the three REITs during the study period.
- SmartCentres recorded the lowest annualized volatility among the three REITs at 15.12%.
- SmartCentres outperformed the XRE industry benchmark by 17.62 percentage points in cumulative investment returns.
- Choice Properties demonstrated stronger annual rental income margins and a lower book debt-to-assets ratio in 2025.
- RioCan demonstrated a lower AFFO payout ratio and lower valuation multiples.
- Canadian government bond yield changes exhibited negative correlations with REIT investment returns.
- Retail sales growth demonstrated limited contemporaneous linear correlation with REIT investment returns.

These findings are based on historical observations and do not establish causal relationships or guarantee future investment performance.

### Analysis Resources

- [SQL Analysis Script](database/investment_analysis.sql)
- [Analysis Documentation](analysis/README.md)
- [Exported Analysis Results](analysis/results/)

## Next Steps

- Complete CSV-to-database value reconciliation.
- Conduct fresh database reproduction testing.
- Develop financial and investment performance visualizations.
- Create an integrated analytical dashboard.
- Finalize investment assessment and recommendations.
- Prepare the final project report and presentation.



## Tools and Technologies

- Python
- Pandas
- Jupyter Notebook
- MySQL
- GitHub

## Course Information

- Course: BSMM 8730 - Data Acquisition and Management
- University: University of Windsor
- Semester: Fall 2026
- Group: 2
