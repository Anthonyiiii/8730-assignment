# SQL Investment Analysis

## Overview

This stage uses the implemented MySQL relational database to conduct financial, market, risk, valuation, and macroeconomic analysis of SmartCentres REIT and its industry peers, RioCan REIT and Choice Properties REIT.

The analysis consists of 24 SQL queries covering six analytical areas.

## Analysis Structure

| Part | Analysis | Queries |
|---|---|---|
| 1 | Database Overview | 1–3 |
| 2 | Financial Performance | 4–9 |
| 3 | Peer Comparison | 10–12 |
| 4 | Market Performance and Risk | 13–18 |
| 5 | Macroeconomic Analysis | 19–23 |
| 6 | Integrated Investment Assessment | 24 |

## SQL Script

The complete analytical SQL script is available at:

[`investment_analysis.sql`](../database/investment_analysis.sql)

## Exported Analysis Results

| File | Query | Records |
|---|---:|---:|
| annual_financial_performance.csv | 4 | 9 |
| dividend_sustainability.csv | 8 | 9 |
| peer_ranking.csv | 11 | 3 |
| benchmark_comparison.csv | 17 | 3 |
| interest_rate_trends.csv | 19 | 4 |
| interest_rate_sensitivity.csv | 20 | 4 |
| inflation_analysis.csv | 21 | 4 |
| retail_sales_analysis.csv | 22 | 4 |
| quarterly_macro_financial.csv | 23 | 9 |
| integrated_investment_summary.csv | 24 | 3 |

All exported results are stored in the [`results/`](results/) directory.

## SQL Techniques

- INNER JOIN and LEFT JOIN
- Common Table Expressions (CTEs)
- Conditional aggregation using CASE WHEN
- GROUP BY and aggregate functions
- Window functions, including LAG(), FIRST_VALUE(), ROW_NUMBER(), and RANK()
- Running maximum calculations
- Date-based financial and macroeconomic integration
- Statistical calculations and correlation analysis

## Key Investment Findings

### Financial Performance

- Choice Properties demonstrated the highest annual net rental income margin in 2025.
- RioCan maintained the lowest reported AFFO payout ratio.
- SmartCentres demonstrated improving net rental income margins during the first three quarters of 2026.

### Market Performance and Risk

SmartCentres achieved the highest cumulative and annualized investment returns among the three REITs during the study period.

| Indicator | SmartCentres | RioCan | Choice Properties |
|---|---:|---:|---:|
| Cumulative Return | 29.77% | 22.23% | 21.61% |
| Annualized Return | 7.22% | 5.51% | 5.37% |
| Annualized Volatility | 15.12% | 17.74% | 16.05% |
| Maximum Drawdown | -21.70% | -26.39% | -21.32% |
| P/AFFO | 13.16x | 12.96x | 16.99x |

SmartCentres outperformed the XRE industry benchmark by 17.62 percentage points in cumulative investment returns.

### Macroeconomic Analysis

- REIT returns exhibited negative correlations with changes in Canadian government bond yields.
- Monthly inflation indicators showed relatively weak negative correlations with REIT returns.
- Retail sales growth exhibited limited contemporaneous linear correlation with REIT returns.
- Quarterly financial and macroeconomic integration provided additional context for evaluating operating performance.

## Methodology and Limitations

- Historical investment returns are calculated using adjusted closing prices.
- Valuation ratios use closing market prices as of September 30, 2026, and fiscal year 2025 financial metrics.
- Annualized volatility assumes 252 trading days per year.
- Interest rate correlation analysis uses observed rather than imputed interest rate values.
- Missing financial observations are retained rather than replaced with unsupported values.
- Company-specific accounting classifications and non-IFRS metric definitions may affect comparability.
- Macroeconomic data is aligned by reference period rather than publication date.
- Quarterly financial observations are limited to three quarters in 2026.
- Correlation does not establish causation.
- Historical performance does not guarantee future investment returns.
- Full CSV-to-database value reconciliation and fresh database reproduction testing remain pending.

## Conclusion

The SQL analysis provides a structured and reproducible framework for evaluating SmartCentres REIT from financial, market, risk, valuation, and macroeconomic perspectives.

Within the study period, SmartCentres demonstrated a relatively attractive historical risk-return profile and competitive valuation. However, its elevated payout ratio, increasing financial leverage, and exposure to interest rate changes remain important considerations.

The analytical results support subsequent data visualization, investment assessment, and final report development.
