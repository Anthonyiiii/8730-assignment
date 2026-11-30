
# Power BI Investment Dashboard

## 1. Overview

The SmartCentres REIT Investment Dashboard was developed as part of the BSMM 8730 Group 2 Assignment to support investment decision-making through financial, market, competitive, and macroeconomic analysis.

The dashboard integrates processed data from the project's MySQL database and presents investment insights through five interactive report pages.

## 2. Dashboard File

[Smart_Centres_Investment_Analysis.pbix](./Smart_Centres_Investment_Analysis.pbix)

The file contains the complete Power BI report, imported datasets, relational data model, DAX measures, and interactive visualizations.

## 3. Dashboard Structure

| Page | Description |
|---|---|
| Investment Overview | Executive-level summary of valuation, dividend yield, historical returns, occupancy, leverage, and distribution sustainability. |
| Financial Performance | Analysis of FFO, AFFO, rental revenue, distributions, occupancy, debt, and interest coverage. |
| Stock & Dividend Performance | Historical cumulative returns, annual returns, maximum drawdown, and distributions per unit. |
| Competitive Analysis | Benchmarking against RioCan, Choice Properties, and the Canadian REIT sector ETF. |
| Economic Environment & Risks | Analysis of Canadian interest rates, government bond yields, inflation, and retail sales. |

The dashboard contains 30 analytical visuals, including KPI cards, line charts, bar charts, and column charts.

## 4. Data Sources and Integration

The dashboard connects to the MySQL database `reit_investment_db` using Power BI's MySQL database connector in Import mode.

The following six source tables are integrated:

| Table | Records |
|---|---:|
| securities | 4 |
| metric_definitions | 62 |
| financial_metrics | 452 |
| market_prices | 3,764 |
| daily_interest_rates | 973 |
| monthly_macro | 45 |
| **Total** | **5,300** |

A dedicated Calendar table was created in Power BI to support time-based analysis.

The data model uses one-to-many relationships between dimension tables and financial, market, and economic datasets. DAX measures were developed to calculate investment performance indicators and support comparative analysis.

## 5. Securities Analyzed

| Ticker | Security | Role |
|---|---|---|
| SRU-UN.TO | SmartCentres REIT | Primary investment target |
| REI-UN.TO | RioCan REIT | Peer competitor |
| CHP-UN.TO | Choice Properties REIT | Peer competitor |
| XRE.TO | iShares S&P/TSX Capped REIT Index ETF | Sector benchmark |

## 6. Key Investment Findings

- Latest closing price: CAD 26.71.
- Trailing 12-month distribution yield: 6.92%.
- Cumulative total return: 29.77%.
- Discount to reported FY2025 NAV: 25.66%.
- FY2025 committed occupancy rate: 98.60%.
- FY2025 AFFO payout ratio: 89.20%.
- FY2025 debt-to-aggregate-assets ratio: 44.40%.
- Maximum historical drawdown: -21.70%.

SmartCentres achieved higher cumulative total returns and a higher trailing distribution yield than the selected peers and sector benchmark over the analyzed period.

However, its relatively high AFFO payout ratio, increasing leverage, and exposure to financing costs represent important investment risks.

## 7. Preliminary Investment Recommendation

**Cautious Buy — Income-Oriented Investors**

The dashboard identifies attractive income potential, strong operational occupancy, competitive historical returns, and a discount to reported net asset value.

Nevertheless, investors should monitor distribution sustainability, financial leverage, interest rates, and refinancing conditions.

This recommendation is based on historical data and does not constitute a forward-looking valuation or professional investment advice.

## 8. How to Open the Dashboard

### Requirements

- Microsoft Power BI Desktop
- Windows operating system

### Instructions

1. Download the PBIX file from this directory.
2. Open the file using Microsoft Power BI Desktop.
3. Navigate between the five report pages.
4. Interact with the charts to explore the available data.

The imported data can be viewed without an active MySQL connection.

## 9. How to Refresh the Data

To refresh the dashboard from the underlying database:

1. Install MySQL Server and MySQL Connector/NET.
2. Recreate the `reit_investment_db` database using the SQL scripts and database-ready datasets provided in this repository.
3. Open the PBIX file in Power BI Desktop.
4. Navigate to File > Options and settings > Data source settings.
5. Update the MySQL server connection and authentication credentials as required.
6. Select Home > Refresh.
7. Confirm that all six source tables refresh successfully.

Database credentials must be configured locally and should not be committed to the repository.

## 10. Data Validation and Testing

The following validation activities were completed:

- Verification of MySQL table record counts.
- Validation of financial and market indicators against SQL query results.
- Verification of data types and measurement units.
- Implementation of relational data model relationships.
- Testing of interactive visual filtering.
- Successful refresh of the Power BI dashboard from MySQL.

## 11. Data Limitations

- Market data covers January 3, 2023, through September 30, 2026.
- Annual financial comparisons primarily use FY2023-FY2025 data.
- FY2026 market performance represents year-to-date results.
- Total returns and maximum drawdown are calculated using adjusted closing prices.
- Distribution yields use recorded cash distributions over the trailing 12 months.
- AFFO definitions may differ across REITs.
- Occupancy comparisons use committed occupancy for SmartCentres and RioCan, and company-reported occupancy for Choice Properties.
- Some interest rate observations are imputed.
- The NAV discount compares the latest available market price with reported FY2025 NAV.
- Historical visual selections may affect KPI values through Power BI's cross-filtering functionality.
- Historical performance does not guarantee future investment results.

## 12. Tools and Technologies

- Microsoft Power BI Desktop
- MySQL Server
- MySQL Workbench
- MySQL Connector/NET
- Power Query
- Data Analysis Expressions (DAX)
- GitHub

## 13. Project Context

- Course: BSMM 8730 - Data Acquisition and Management
- Institution: University of Windsor
- Group: 2
- Term: Fall 2026
- Project: SmartCentres REIT Data Pipeline and Investment Analysis

## 14. Dashboard Screenshots

The following screenshots provide a visual preview of the five interactive Power BI report pages.

### 1. Investment Overview

![Investment Overview](screenshots/01_Investment_Overview.png)

### 2. Financial Performance

![Financial Performance](screenshots/02_Financial_Performance.png)

### 3. Stock & Dividend Performance

![Stock and Dividend Performance](screenshots/03_Stock_Dividend_Performance.png)

### 4. Competitive Analysis

![Competitive Analysis](screenshots/04_Competitive_Analysis.png)

### 5. Economic Environment & Risks

![Economic Environment and Risks](screenshots/05_Economic_Environment.png)

For interactive exploration, download the [Power BI Investment Dashboard](./Smart_Centres_Investment_Analysis.pbix) and open it using Microsoft Power BI Desktop.
