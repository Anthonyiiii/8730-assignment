-- ============================================================
-- BSMM 8730 - Group 2 Assignment
-- SmartCentres REIT Data Pipeline and Investment Analysis
-- SQL Investment Analysis
-- ============================================================

USE reit_investment_db;

-- ============================================================
-- Part 1: Database and Security Overview
-- ============================================================

-- Query 1: Security information

SELECT *
FROM securities
ORDER BY analysis_role, ticker;

-- Query 2: Financial data coverage by company

SELECT
    s.security_name,
    f.period_type,
    COUNT(*) AS total_records,
    COUNT(DISTINCT f.metric) AS unique_metrics,
    MIN(f.period_end) AS start_period,
    MAX(f.period_end) AS end_period
FROM financial_metrics f
JOIN securities s
    ON f.ticker = s.ticker
GROUP BY
    s.security_name,
    f.period_type
ORDER BY
    s.security_name,
    f.period_type;
    
-- Query 3: Available financial metrics

SELECT
    metric_group,
    unit,
    COUNT(*) AS metric_count
FROM metric_definitions
GROUP BY
    metric_group,
    unit
ORDER BY metric_group;

-- ============================================================
-- Part 2: Financial Performance Analysis
-- ============================================================

-- Query 4: Annual financial performance by company

SELECT
    s.security_name,
    YEAR(f.period_end) AS fiscal_year,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'rental_revenue'
        THEN f.value END), 2) AS rental_revenue,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'net_rental_income'
        THEN f.value END), 2) AS net_rental_income,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'net_income'
        THEN f.value END), 2) AS net_income,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'ffo'
        THEN f.value END), 2) AS ffo,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'affo'
        THEN f.value END), 2) AS affo

FROM financial_metrics f

JOIN securities s
    ON f.ticker = s.ticker

JOIN metric_definitions m
    ON f.metric = m.metric

WHERE f.period_type = 'FY'

GROUP BY
    s.security_name,
    YEAR(f.period_end)

ORDER BY
    s.security_name,
    fiscal_year;

-- Query 5: Year-over-year rental revenue growth

WITH annual_revenue AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,
        f.value AS rental_revenue
    FROM financial_metrics f
    JOIN securities s
        ON f.ticker = s.ticker
    JOIN metric_definitions m
        ON f.metric = m.metric
    WHERE f.period_type = 'FY'
        AND m.metric_group = 'rental_revenue'
),

revenue_growth AS (
    SELECT
        security_name,
        fiscal_year,
        rental_revenue,
        LAG(rental_revenue) OVER (
            PARTITION BY security_name
            ORDER BY fiscal_year
        ) AS previous_year_revenue
    FROM annual_revenue
)

SELECT
    security_name,
    fiscal_year,
    ROUND(rental_revenue, 2) AS rental_revenue,
    ROUND(previous_year_revenue, 2) AS previous_year_revenue,
    ROUND(
        (rental_revenue - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0) * 100,
        2
    ) AS revenue_growth_pct
FROM revenue_growth
ORDER BY security_name, fiscal_year;
  
-- Query 6: Annual net rental income margin

WITH rental_performance AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,

        MAX(CASE
            WHEN m.metric_group = 'rental_revenue'
            THEN f.value
        END) AS rental_revenue,

        MAX(CASE
            WHEN m.metric_group = 'net_rental_income'
            THEN f.value
        END) AS net_rental_income

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'

    GROUP BY
        s.security_name,
        YEAR(f.period_end)
)

SELECT
    security_name,
    fiscal_year,
    ROUND(rental_revenue, 2) AS rental_revenue,
    ROUND(net_rental_income, 2) AS net_rental_income,

    ROUND(
        net_rental_income /
        NULLIF(rental_revenue, 0) * 100,
        2
    ) AS net_rental_income_margin_pct

FROM rental_performance

ORDER BY
    security_name,
    fiscal_year;
  
-- Query 7: Annual FFO and AFFO growth

WITH annual_funds AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,

        MAX(CASE
            WHEN m.metric_group = 'ffo'
            THEN f.value
        END) AS ffo,

        MAX(CASE
            WHEN m.metric_group = 'affo'
            THEN f.value
        END) AS affo

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'

    GROUP BY
        s.security_name,
        YEAR(f.period_end)
),

funds_growth AS (
    SELECT
        security_name,
        fiscal_year,
        ffo,
        affo,

        LAG(ffo) OVER (
            PARTITION BY security_name
            ORDER BY fiscal_year
        ) AS previous_ffo,

        LAG(affo) OVER (
            PARTITION BY security_name
            ORDER BY fiscal_year
        ) AS previous_affo

    FROM annual_funds
)

SELECT
    security_name,
    fiscal_year,

    ROUND(ffo, 2) AS ffo,
    ROUND(affo, 2) AS affo,

    ROUND(
        (ffo - previous_ffo)
        / NULLIF(previous_ffo, 0) * 100,
        2
    ) AS ffo_growth_pct,

    ROUND(
        (affo - previous_affo)
        / NULLIF(previous_affo, 0) * 100,
        2
    ) AS affo_growth_pct

FROM funds_growth

ORDER BY security_name, fiscal_year;  
  
-- Query 8: Distribution sustainability analysis

WITH distribution_performance AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,

        MAX(CASE
            WHEN m.metric_group = 'ffo_per_unit_diluted'
            THEN f.value
        END) AS ffo_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'affo_per_unit_diluted'
            THEN f.value
        END) AS affo_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'distributions_per_unit'
            THEN f.value
        END) AS distributions_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'affo_payout_ratio'
            THEN f.value
        END) AS affo_payout_ratio

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'

    GROUP BY
        s.security_name,
        YEAR(f.period_end)
)

SELECT
    security_name,
    fiscal_year,
    ROUND(ffo_per_unit, 4) AS ffo_per_unit,
    ROUND(affo_per_unit, 4) AS affo_per_unit,
    ROUND(distributions_per_unit, 4) AS distributions_per_unit,
    ROUND(affo_payout_ratio, 2) AS affo_payout_ratio_pct,

    CASE
        WHEN affo_payout_ratio IS NULL
            THEN 'Data Unavailable'
        WHEN affo_payout_ratio > 100
            THEN 'Above AFFO'
        WHEN affo_payout_ratio >= 90
            THEN 'Limited Buffer'
        ELSE 'Greater Buffer'
    END AS payout_assessment

FROM distribution_performance

ORDER BY security_name, fiscal_year;
  
-- Query 9: Financial leverage and debt analysis

WITH financial_leverage AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,

        MAX(CASE
            WHEN m.metric_group = 'total_assets'
            THEN f.value
        END) AS total_assets,

        MAX(CASE
            WHEN m.metric_group = 'total_liabilities'
            THEN f.value
        END) AS total_liabilities,

        MAX(CASE
            WHEN m.metric_group = 'total_debt'
            THEN f.value
        END) AS total_debt,

        MAX(CASE
            WHEN m.metric_group = 'cash_and_cash_equivalents'
            THEN f.value
        END) AS cash_and_cash_equivalents

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'

    GROUP BY
        s.security_name,
        YEAR(f.period_end)
)

SELECT
    security_name,
    fiscal_year,

    ROUND(total_assets, 2) AS total_assets,
    ROUND(total_liabilities, 2) AS total_liabilities,
    ROUND(total_debt, 2) AS total_debt,
    ROUND(cash_and_cash_equivalents, 2) AS cash,

    ROUND(
        total_debt - cash_and_cash_equivalents,
        2
    ) AS net_debt,

    ROUND(
        total_debt /
        NULLIF(total_assets, 0) * 100,
        2
    ) AS debt_to_assets_pct,

    ROUND(
        total_liabilities /
        NULLIF(total_assets, 0) * 100,
        2
    ) AS liabilities_to_assets_pct

FROM financial_leverage

ORDER BY security_name, fiscal_year;  

-- ============================================================
-- Part 3: Peer Comparison
-- ============================================================

-- Query 10: 2025 peer financial comparison

WITH peer_financials AS (
    SELECT
        s.security_name,

        MAX(CASE
            WHEN m.metric_group = 'rental_revenue'
            THEN f.value END) AS rental_revenue,

        MAX(CASE
            WHEN m.metric_group = 'net_rental_income'
            THEN f.value END) AS net_rental_income,

        MAX(CASE
            WHEN m.metric_group = 'ffo'
            THEN f.value END) AS ffo,

        MAX(CASE
            WHEN m.metric_group = 'affo'
            THEN f.value END) AS affo,

        MAX(CASE
            WHEN m.metric_group = 'affo_per_unit_diluted'
            THEN f.value END) AS affo_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'affo_payout_ratio'
            THEN f.value END) AS affo_payout_ratio,

        MAX(CASE
            WHEN m.metric_group = 'total_assets'
            THEN f.value END) AS total_assets,

        MAX(CASE
            WHEN m.metric_group = 'total_debt'
            THEN f.value END) AS total_debt

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'
        AND YEAR(f.period_end) = 2025

    GROUP BY s.security_name
)

SELECT
    security_name,

    ROUND(rental_revenue, 2) AS rental_revenue,

    ROUND(net_rental_income, 2) AS net_rental_income,

    ROUND(
        net_rental_income /
        NULLIF(rental_revenue, 0) * 100,
        2
    ) AS rental_margin_pct,

    ROUND(ffo, 2) AS ffo,

    ROUND(affo, 2) AS affo,

    ROUND(affo_per_unit, 4) AS affo_per_unit,

    ROUND(affo_payout_ratio, 2) AS payout_ratio_pct,

    ROUND(
        total_debt /
        NULLIF(total_assets, 0) * 100,
        2
    ) AS debt_to_assets_pct

FROM peer_financials

ORDER BY security_name;

-- Query 11: Peer financial performance ranking

WITH annual_metrics AS (
    SELECT
        s.security_name,
        YEAR(f.period_end) AS fiscal_year,

        MAX(CASE
            WHEN m.metric_group = 'rental_revenue'
            THEN f.value END) AS rental_revenue,

        MAX(CASE
            WHEN m.metric_group = 'net_rental_income'
            THEN f.value END) AS net_rental_income,

        MAX(CASE
            WHEN m.metric_group = 'affo'
            THEN f.value END) AS affo,

        MAX(CASE
            WHEN m.metric_group = 'affo_payout_ratio'
            THEN f.value END) AS payout_ratio,

        MAX(CASE
            WHEN m.metric_group = 'total_assets'
            THEN f.value END) AS total_assets,

        MAX(CASE
            WHEN m.metric_group = 'total_debt'
            THEN f.value END) AS total_debt

    FROM financial_metrics f

    JOIN securities s
        ON f.ticker = s.ticker

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'

    GROUP BY
        s.security_name,
        YEAR(f.period_end)
),

growth_metrics AS (
    SELECT
        *,

        LAG(rental_revenue) OVER (
            PARTITION BY security_name
            ORDER BY fiscal_year
        ) AS previous_revenue,

        LAG(affo) OVER (
            PARTITION BY security_name
            ORDER BY fiscal_year
        ) AS previous_affo

    FROM annual_metrics
),

peer_ratios AS (
    SELECT
        security_name,

        (rental_revenue - previous_revenue)
        / NULLIF(previous_revenue, 0) * 100
            AS revenue_growth,

        net_rental_income
        / NULLIF(rental_revenue, 0) * 100
            AS rental_margin,

        (affo - previous_affo)
        / NULLIF(previous_affo, 0) * 100
            AS affo_growth,

        payout_ratio,

        total_debt
        / NULLIF(total_assets, 0) * 100
            AS debt_to_assets

    FROM growth_metrics

    WHERE fiscal_year = 2025
)

SELECT
    security_name,

    RANK() OVER (
        ORDER BY revenue_growth DESC
    ) AS revenue_growth_rank,

    RANK() OVER (
        ORDER BY rental_margin DESC
    ) AS rental_margin_rank,

    RANK() OVER (
        ORDER BY affo_growth DESC
    ) AS affo_growth_rank,

    RANK() OVER (
        ORDER BY payout_ratio ASC
    ) AS payout_ratio_rank,

    RANK() OVER (
        ORDER BY debt_to_assets ASC
    ) AS leverage_rank

FROM peer_ratios

ORDER BY security_name;

-- Query 12: 2026 quarterly financial performance

SELECT
    s.security_name,
    YEAR(f.period_end) AS fiscal_year,
    QUARTER(f.period_end) AS fiscal_quarter,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'rental_revenue'
        THEN f.value END), 2) AS rental_revenue,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'net_rental_income'
        THEN f.value END), 2) AS net_rental_income,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'net_income'
        THEN f.value END), 2) AS net_income,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'ffo'
        THEN f.value END), 2) AS ffo,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'affo'
        THEN f.value END), 2) AS affo,

    ROUND(MAX(CASE
        WHEN m.metric_group = 'affo_payout_ratio'
        THEN f.value END), 2) AS payout_ratio_pct

FROM financial_metrics f

JOIN securities s
    ON f.ticker = s.ticker

JOIN metric_definitions m
    ON f.metric = m.metric

WHERE f.period_type = 'Quarterly'
    AND YEAR(f.period_end) = 2026

GROUP BY
    s.security_name,
    YEAR(f.period_end),
    QUARTER(f.period_end)

ORDER BY
    s.security_name,
    fiscal_quarter;
    
-- ============================================================
-- Part 4: Market Performance and Risk Analysis
-- ============================================================

-- Query 13: Cumulative investment return

WITH market_performance AS (
    SELECT
        ticker,
        date,
        adj_close,

        FIRST_VALUE(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS initial_price,

        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY date DESC
        ) AS latest_record,

        MIN(date) OVER (
            PARTITION BY ticker
        ) AS start_date,

        COUNT(*) OVER (
            PARTITION BY ticker
        ) AS trading_records

    FROM market_prices
)

SELECT
    s.security_name,
    p.ticker,
    p.start_date,
    p.date AS end_date,
    p.trading_records,

    ROUND(p.initial_price, 4) AS initial_adj_price,
    ROUND(p.adj_close, 4) AS final_adj_price,

    ROUND(
        (p.adj_close /
        NULLIF(p.initial_price, 0) - 1) * 100,
        2
    ) AS cumulative_return_pct

FROM market_performance p

JOIN securities s
    ON p.ticker = s.ticker

WHERE p.latest_record = 1

ORDER BY cumulative_return_pct DESC;

-- Query 14: Annualized investment return

WITH annualized_performance AS (
    SELECT
        ticker,
        date,
        adj_close,

        FIRST_VALUE(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS initial_price,

        MIN(date) OVER (
            PARTITION BY ticker
        ) AS start_date,

        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY date DESC
        ) AS latest_record

    FROM market_prices
)

SELECT
    s.security_name,
    p.ticker,
    p.start_date,
    p.date AS end_date,

    DATEDIFF(p.date, p.start_date)
        AS investment_days,

    ROUND(
        DATEDIFF(p.date, p.start_date) / 365.25,
        2
    ) AS investment_years,

    ROUND(
        (p.adj_close /
        NULLIF(p.initial_price, 0) - 1) * 100,
        2
    ) AS cumulative_return_pct,

    ROUND(
        (
            POWER(
                p.adj_close /
                NULLIF(p.initial_price, 0),
                365.25 / NULLIF(
                    DATEDIFF(p.date, p.start_date), 0
                )
            ) - 1
        ) * 100,
        2
    ) AS annualized_return_pct

FROM annualized_performance p

JOIN securities s
    ON p.ticker = s.ticker

WHERE p.latest_record = 1

ORDER BY annualized_return_pct DESC;

-- Query 15: Annualized market volatility

WITH daily_prices AS (
    SELECT
        ticker,
        date,
        adj_close,

        LAG(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS previous_price

    FROM market_prices
),

daily_returns AS (
    SELECT
        ticker,
        date,

        adj_close /
        NULLIF(previous_price, 0) - 1
            AS daily_return

    FROM daily_prices

    WHERE previous_price IS NOT NULL
)

SELECT
    s.security_name,
    r.ticker,

    COUNT(r.daily_return) AS return_observations,

    ROUND(
        AVG(r.daily_return) * 100,
        4
    ) AS average_daily_return_pct,

    ROUND(
        STDDEV_SAMP(r.daily_return) * 100,
        4
    ) AS daily_volatility_pct,

    ROUND(
        STDDEV_SAMP(r.daily_return)
        * SQRT(252) * 100,
        2
    ) AS annualized_volatility_pct

FROM daily_returns r

JOIN securities s
    ON r.ticker = s.ticker

GROUP BY
    s.security_name,
    r.ticker

ORDER BY annualized_volatility_pct;

-- Query 16: Maximum drawdown analysis

WITH running_peak AS (
    SELECT
        ticker,
        date,
        adj_close,

        MAX(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS historical_peak

    FROM market_prices
),

drawdown_metrics AS (
    SELECT
        ticker,
        date,
        adj_close,
        historical_peak,

        adj_close /
        NULLIF(historical_peak, 0) - 1
            AS drawdown

    FROM running_peak
),

ranked_drawdowns AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY drawdown ASC, date ASC
        ) AS drawdown_rank

    FROM drawdown_metrics
)

SELECT
    s.security_name,
    d.ticker,

    d.date AS maximum_drawdown_date,

    ROUND(d.historical_peak, 4)
        AS historical_peak_price,

    ROUND(d.adj_close, 4)
        AS trough_price,

    ROUND(d.drawdown * 100, 2)
        AS maximum_drawdown_pct

FROM ranked_drawdowns d

JOIN securities s
    ON d.ticker = s.ticker

WHERE d.drawdown_rank = 1

ORDER BY maximum_drawdown_pct DESC;

-- Query 17: REIT benchmark comparison

WITH price_history AS (
    SELECT
        ticker,
        date,
        adj_close,

        LAG(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS previous_price

    FROM market_prices
),

daily_returns AS (
    SELECT
        ticker,
        date,

        adj_close /
        NULLIF(previous_price, 0) - 1
            AS daily_return

    FROM price_history

    WHERE previous_price IS NOT NULL
),

benchmark_returns AS (
    SELECT
        date,
        daily_return AS benchmark_return

    FROM daily_returns

    WHERE ticker = 'XRE.TO'
),

matched_returns AS (
    SELECT
        r.ticker,
        r.date,
        r.daily_return,
        b.benchmark_return,

        r.daily_return - b.benchmark_return
            AS active_return

    FROM daily_returns r

    JOIN benchmark_returns b
        ON r.date = b.date

    WHERE r.ticker <> 'XRE.TO'
        AND r.daily_return IS NOT NULL
        AND b.benchmark_return IS NOT NULL
),

benchmark_statistics AS (
    SELECT
        ticker,

        COUNT(*) AS observations,

        AVG(active_return) AS avg_active_return,

        STDDEV_SAMP(active_return)
            AS daily_tracking_error,

        EXP(SUM(LN(1 + daily_return))) - 1
            AS cumulative_return,

        EXP(SUM(LN(1 + benchmark_return))) - 1
            AS benchmark_cumulative_return,

        AVG(daily_return * benchmark_return)
        - AVG(daily_return) * AVG(benchmark_return)
            AS covariance,

        VAR_POP(benchmark_return)
            AS benchmark_variance,

        STDDEV_POP(daily_return)
            AS security_volatility,

        STDDEV_POP(benchmark_return)
            AS benchmark_volatility

    FROM matched_returns

    GROUP BY ticker
)

SELECT
    s.security_name,
    b.ticker,
    b.observations,

    ROUND(
        (b.cumulative_return
        - b.benchmark_cumulative_return) * 100,
        2
    ) AS cumulative_excess_return_pp,

    ROUND(
        (
            POWER(1 + b.cumulative_return,
                  365.25 / 1366)
            -
            POWER(1 + b.benchmark_cumulative_return,
                  365.25 / 1366)
        ) * 100,
        2
    ) AS annualized_excess_return_pp,

    ROUND(
        b.covariance /
        NULLIF(b.benchmark_variance, 0),
        4
    ) AS beta,

    ROUND(
        b.covariance /
        NULLIF(
            b.security_volatility
            * b.benchmark_volatility, 0
        ),
        4
    ) AS correlation,

    ROUND(
        b.daily_tracking_error
        * SQRT(252) * 100,
        2
    ) AS tracking_error_pct,

    ROUND(
        b.avg_active_return /
        NULLIF(b.daily_tracking_error, 0)
        * SQRT(252),
        4
    ) AS information_ratio

FROM benchmark_statistics b

JOIN securities s
    ON b.ticker = s.ticker

ORDER BY information_ratio DESC;

-- Query 18: REIT market valuation analysis

WITH annual_fundamentals AS (
    SELECT
        f.ticker,

        MAX(CASE
            WHEN m.metric_group = 'ffo_per_unit_diluted'
            THEN f.value
        END) AS ffo_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'affo_per_unit_diluted'
            THEN f.value
        END) AS affo_per_unit

    FROM financial_metrics f

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'
        AND f.period_end = '2025-12-31'

    GROUP BY f.ticker
),

latest_prices AS (
    SELECT
        ticker,
        date,
        close,

        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY date DESC
        ) AS price_rank

    FROM market_prices

    WHERE date <= '2026-09-30'
)

SELECT
    s.security_name,
    p.ticker,
    p.date AS valuation_date,

    ROUND(p.close, 2) AS market_price,

    ROUND(f.ffo_per_unit, 4)
        AS ffo_per_unit_2025,

    ROUND(f.affo_per_unit, 4)
        AS affo_per_unit_2025,

    ROUND(
        p.close /
        NULLIF(f.ffo_per_unit, 0),
        2
    ) AS price_to_ffo,

    ROUND(
        p.close /
        NULLIF(f.affo_per_unit, 0),
        2
    ) AS price_to_affo,

    ROUND(
        f.ffo_per_unit /
        NULLIF(p.close, 0) * 100,
        2
    ) AS ffo_yield_pct,

    ROUND(
        f.affo_per_unit /
        NULLIF(p.close, 0) * 100,
        2
    ) AS affo_yield_pct

FROM latest_prices p

JOIN annual_fundamentals f
    ON p.ticker = f.ticker

JOIN securities s
    ON p.ticker = s.ticker

WHERE p.price_rank = 1

ORDER BY price_to_affo ASC;

-- ============================================================
-- Part 5: Macroeconomic Analysis
-- ============================================================

-- Query 19: Annual interest rate trends

SELECT
    YEAR(date) AS calendar_year,

    COUNT(*) AS total_records,

    ROUND(
        AVG(policy_interest_rate_observed), 2
    ) AS avg_policy_rate,

    ROUND(
        MIN(policy_interest_rate_observed), 2
    ) AS min_policy_rate,

    ROUND(
        MAX(policy_interest_rate_observed), 2
    ) AS max_policy_rate,

    ROUND(
        AVG(canada_5y_bond_yield_observed), 2
    ) AS avg_5y_bond_yield,

    ROUND(
        AVG(canada_10y_bond_yield_observed), 2
    ) AS avg_10y_bond_yield,

    ROUND(
        AVG(
            canada_10y_bond_yield_observed
            - canada_5y_bond_yield_observed
        ), 2
    ) AS avg_yield_spread

FROM daily_interest_rates

GROUP BY YEAR(date)

ORDER BY calendar_year;

-- Query 20: Interest rate sensitivity analysis

WITH aligned_prices AS (
    SELECT
        p.ticker,
        p.date,
        p.adj_close,
        i.policy_interest_rate_observed AS policy_rate,
        i.canada_5y_bond_yield_observed AS bond_5y,
        i.canada_10y_bond_yield_observed AS bond_10y

    FROM market_prices p

    JOIN daily_interest_rates i
        ON p.date = i.date

    WHERE i.policy_interest_rate_observed IS NOT NULL
        AND i.canada_5y_bond_yield_observed IS NOT NULL
        AND i.canada_10y_bond_yield_observed IS NOT NULL
),

daily_changes AS (
    SELECT
        ticker,
        date,

        adj_close / NULLIF(
            LAG(adj_close) OVER (
                PARTITION BY ticker ORDER BY date
            ), 0
        ) - 1 AS stock_return,

        policy_rate - LAG(policy_rate) OVER (
            PARTITION BY ticker ORDER BY date
        ) AS policy_change,

        bond_5y - LAG(bond_5y) OVER (
            PARTITION BY ticker ORDER BY date
        ) AS bond_5y_change,

        bond_10y - LAG(bond_10y) OVER (
            PARTITION BY ticker ORDER BY date
        ) AS bond_10y_change

    FROM aligned_prices
),

valid_changes AS (
    SELECT *
    FROM daily_changes
    WHERE stock_return IS NOT NULL
        AND policy_change IS NOT NULL
        AND bond_5y_change IS NOT NULL
        AND bond_10y_change IS NOT NULL
)

SELECT
    s.security_name,
    d.ticker,

    COUNT(*) AS observations,

    ROUND(
        (AVG(stock_return * policy_change)
        - AVG(stock_return) * AVG(policy_change))
        / NULLIF(
            STDDEV_POP(stock_return)
            * STDDEV_POP(policy_change), 0
        ), 4
    ) AS policy_rate_correlation,

    ROUND(
        (AVG(stock_return * bond_5y_change)
        - AVG(stock_return) * AVG(bond_5y_change))
        / NULLIF(
            STDDEV_POP(stock_return)
            * STDDEV_POP(bond_5y_change), 0
        ), 4
    ) AS bond_5y_correlation,

    ROUND(
        (AVG(stock_return * bond_10y_change)
        - AVG(stock_return) * AVG(bond_10y_change))
        / NULLIF(
            STDDEV_POP(stock_return)
            * STDDEV_POP(bond_10y_change), 0
        ), 4
    ) AS bond_10y_correlation

FROM valid_changes d

JOIN securities s
    ON d.ticker = s.ticker

GROUP BY
    s.security_name,
    d.ticker

ORDER BY bond_10y_correlation;

-- Query 21: Inflation and REIT return analysis

WITH ranked_monthly_prices AS (
    SELECT
        ticker,
        date,
        adj_close,

        CAST(
            DATE_FORMAT(date, '%Y-%m-01')
            AS DATE
        ) AS month,

        ROW_NUMBER() OVER (
            PARTITION BY
                ticker,
                YEAR(date),
                MONTH(date)
            ORDER BY date DESC
        ) AS monthly_rank

    FROM market_prices
),

month_end_prices AS (
    SELECT
        ticker,
        month,
        adj_close

    FROM ranked_monthly_prices

    WHERE monthly_rank = 1
),

monthly_returns AS (
    SELECT
        ticker,
        month,

        adj_close / NULLIF(
            LAG(adj_close) OVER (
                PARTITION BY ticker
                ORDER BY month
            ), 0
        ) - 1 AS monthly_return

    FROM month_end_prices
),

inflation_data AS (
    SELECT
        r.ticker,
        r.month,
        r.monthly_return,

        m.inflation_yoy_pct,
        m.inflation_mom_pct

    FROM monthly_returns r

    JOIN monthly_macro m
        ON r.month = m.month

    WHERE r.monthly_return IS NOT NULL
        AND m.inflation_yoy_pct IS NOT NULL
        AND m.inflation_mom_pct IS NOT NULL
)

SELECT
    s.security_name,
    i.ticker,

    COUNT(*) AS observations,

    ROUND(
        AVG(monthly_return) * 100,
        4
    ) AS avg_monthly_return_pct,

    ROUND(
        AVG(inflation_yoy_pct), 2
    ) AS avg_inflation_yoy_pct,

    ROUND(
        (
            AVG(monthly_return * inflation_yoy_pct)
            - AVG(monthly_return)
            * AVG(inflation_yoy_pct)
        )
        / NULLIF(
            STDDEV_POP(monthly_return)
            * STDDEV_POP(inflation_yoy_pct), 0
        ), 4
    ) AS inflation_yoy_correlation,

    ROUND(
        (
            AVG(monthly_return * inflation_mom_pct)
            - AVG(monthly_return)
            * AVG(inflation_mom_pct)
        )
        / NULLIF(
            STDDEV_POP(monthly_return)
            * STDDEV_POP(inflation_mom_pct), 0
        ), 4
    ) AS inflation_mom_correlation

FROM inflation_data i

JOIN securities s
    ON i.ticker = s.ticker

GROUP BY
    s.security_name,
    i.ticker

ORDER BY inflation_yoy_correlation;

-- Query 22: Retail sales and REIT return analysis

WITH ranked_monthly_prices AS (
    SELECT
        ticker,
        date,
        adj_close,

        CAST(
            DATE_FORMAT(date, '%Y-%m-01')
            AS DATE
        ) AS month,

        ROW_NUMBER() OVER (
            PARTITION BY
                ticker,
                YEAR(date),
                MONTH(date)
            ORDER BY date DESC
        ) AS monthly_rank

    FROM market_prices
),

month_end_prices AS (
    SELECT
        ticker,
        month,
        adj_close

    FROM ranked_monthly_prices

    WHERE monthly_rank = 1
),

monthly_returns AS (
    SELECT
        ticker,
        month,

        adj_close / NULLIF(
            LAG(adj_close) OVER (
                PARTITION BY ticker
                ORDER BY month
            ), 0
        ) - 1 AS monthly_return

    FROM month_end_prices
),

retail_data AS (
    SELECT
        r.ticker,
        r.month,
        r.monthly_return,

        m.retail_sales_cad_million,
        m.retail_sales_yoy_pct,
        m.retail_sales_mom_pct

    FROM monthly_returns r

    JOIN monthly_macro m
        ON r.month = m.month

    WHERE r.monthly_return IS NOT NULL
        AND m.retail_sales_yoy_pct IS NOT NULL
        AND m.retail_sales_mom_pct IS NOT NULL
)

SELECT
    s.security_name,
    r.ticker,

    COUNT(*) AS observations,

    ROUND(
        AVG(monthly_return) * 100, 4
    ) AS avg_monthly_return_pct,

    ROUND(
        AVG(retail_sales_yoy_pct), 2
    ) AS avg_retail_sales_growth_pct,

    ROUND(
        (
            AVG(monthly_return * retail_sales_yoy_pct)
            - AVG(monthly_return)
            * AVG(retail_sales_yoy_pct)
        )
        / NULLIF(
            STDDEV_POP(monthly_return)
            * STDDEV_POP(retail_sales_yoy_pct), 0
        ), 4
    ) AS retail_yoy_correlation,

    ROUND(
        (
            AVG(monthly_return * retail_sales_mom_pct)
            - AVG(monthly_return)
            * AVG(retail_sales_mom_pct)
        )
        / NULLIF(
            STDDEV_POP(monthly_return)
            * STDDEV_POP(retail_sales_mom_pct), 0
        ), 4
    ) AS retail_mom_correlation

FROM retail_data r

JOIN securities s
    ON r.ticker = s.ticker

GROUP BY
    s.security_name,
    r.ticker

ORDER BY retail_yoy_correlation DESC;

-- Query 23: Quarterly financial and macroeconomic integration

WITH quarterly_macro AS (
    SELECT
        YEAR(month) AS fiscal_year,
        QUARTER(month) AS fiscal_quarter,

        COUNT(*) AS macro_months,

        AVG(inflation_yoy_pct)
            AS avg_inflation_yoy,

        AVG(retail_sales_yoy_pct)
            AS avg_retail_sales_yoy,

        SUM(retail_sales_cad_million)
            AS quarterly_retail_sales

    FROM monthly_macro

    GROUP BY
        YEAR(month),
        QUARTER(month)

    HAVING COUNT(*) = 3
),

quarterly_financials AS (
    SELECT
        f.ticker,
        YEAR(f.period_end) AS fiscal_year,
        QUARTER(f.period_end) AS fiscal_quarter,

        MAX(CASE
            WHEN m.metric_group = 'rental_revenue'
            THEN f.value END) AS rental_revenue,

        MAX(CASE
            WHEN m.metric_group = 'net_rental_income'
            THEN f.value END) AS net_rental_income

    FROM financial_metrics f

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'Quarterly'

    GROUP BY
        f.ticker,
        YEAR(f.period_end),
        QUARTER(f.period_end)
)

SELECT
    s.security_name,
    f.fiscal_year,
    f.fiscal_quarter,

    ROUND(f.rental_revenue, 2)
        AS rental_revenue,

    ROUND(f.net_rental_income, 2)
        AS net_rental_income,

    ROUND(
        f.net_rental_income /
        NULLIF(f.rental_revenue, 0) * 100,
        2
    ) AS rental_margin_pct,

    ROUND(m.avg_inflation_yoy, 2)
        AS avg_inflation_yoy_pct,

    ROUND(m.avg_retail_sales_yoy, 2)
        AS avg_retail_sales_yoy_pct,

    ROUND(m.quarterly_retail_sales, 2)
        AS quarterly_retail_sales_cad_million

FROM quarterly_financials f

JOIN quarterly_macro m
    ON f.fiscal_year = m.fiscal_year
    AND f.fiscal_quarter = m.fiscal_quarter

JOIN securities s
    ON f.ticker = s.ticker

ORDER BY
    s.security_name,
    f.fiscal_year,
    f.fiscal_quarter;
    
-- ============================================================
-- Part 6: Integrated Investment Assessment
-- ============================================================

-- Query 24: Integrated investment summary

WITH financial_summary AS (
    SELECT
        f.ticker,

        MAX(CASE
            WHEN m.metric_group = 'rental_revenue'
            THEN f.value END) AS rental_revenue,

        MAX(CASE
            WHEN m.metric_group = 'net_rental_income'
            THEN f.value END) AS net_rental_income,

        MAX(CASE
            WHEN m.metric_group = 'affo_payout_ratio'
            THEN f.value END) AS payout_ratio,

        MAX(CASE
            WHEN m.metric_group = 'total_assets'
            THEN f.value END) AS total_assets,

        MAX(CASE
            WHEN m.metric_group = 'total_debt'
            THEN f.value END) AS total_debt,

        MAX(CASE
            WHEN m.metric_group = 'ffo_per_unit_diluted'
            THEN f.value END) AS ffo_per_unit,

        MAX(CASE
            WHEN m.metric_group = 'affo_per_unit_diluted'
            THEN f.value END) AS affo_per_unit

    FROM financial_metrics f

    JOIN metric_definitions m
        ON f.metric = m.metric

    WHERE f.period_type = 'FY'
        AND f.period_end = '2025-12-31'

    GROUP BY f.ticker
),

market_history AS (
    SELECT
        ticker,
        date,
        close,
        adj_close,

        FIRST_VALUE(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS initial_price,

        MIN(date) OVER (
            PARTITION BY ticker
        ) AS start_date,

        LAG(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS previous_price,

        MAX(adj_close) OVER (
            PARTITION BY ticker
            ORDER BY date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS historical_peak,

        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY date DESC
        ) AS latest_rank

    FROM market_prices
    WHERE date BETWEEN '2023-01-03' AND '2026-09-30'
),

market_summary AS (
    SELECT
        ticker,

        STDDEV_SAMP(
            adj_close /
            NULLIF(previous_price, 0) - 1
        ) * SQRT(252) * 100
            AS annualized_volatility,

        MIN(
            adj_close /
            NULLIF(historical_peak, 0) - 1
        ) * 100 AS maximum_drawdown

    FROM market_history

    GROUP BY ticker
),

latest_market AS (
    SELECT
        ticker,
        date,
        close,

        (adj_close /
        NULLIF(initial_price, 0) - 1) * 100
            AS cumulative_return,

        (
            POWER(
                adj_close /
                NULLIF(initial_price, 0),
                365.25 / NULLIF(
                    DATEDIFF(date, start_date), 0
                )
            ) - 1
        ) * 100 AS annualized_return

    FROM market_history

    WHERE latest_rank = 1
)

SELECT
    s.security_name,

    ROUND(
        f.net_rental_income /
        NULLIF(f.rental_revenue, 0) * 100,
        2
    ) AS rental_margin_pct,

    ROUND(f.payout_ratio, 2)
        AS affo_payout_ratio_pct,

    ROUND(
        f.total_debt /
        NULLIF(f.total_assets, 0) * 100,
        2
    ) AS debt_to_assets_pct,

    ROUND(p.cumulative_return, 2)
        AS cumulative_return_pct,

    ROUND(p.annualized_return, 2)
        AS annualized_return_pct,

    ROUND(m.annualized_volatility, 2)
        AS annualized_volatility_pct,

    ROUND(m.maximum_drawdown, 2)
        AS maximum_drawdown_pct,

    ROUND(
        p.close / NULLIF(f.ffo_per_unit, 0),
        2
    ) AS price_to_ffo,

    ROUND(
        p.close / NULLIF(f.affo_per_unit, 0),
        2
    ) AS price_to_affo

FROM financial_summary f

JOIN market_summary m
    ON f.ticker = m.ticker

JOIN latest_market p
    ON f.ticker = p.ticker

JOIN securities s
    ON f.ticker = s.ticker

ORDER BY p.annualized_return DESC;