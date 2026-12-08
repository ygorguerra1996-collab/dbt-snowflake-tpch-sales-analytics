# TPC-H Sales Analytics (dbt + Snowflake)

![dbt CI](https://github.com/ygorguerra1996-collab/dbt-snowflake-tpch-sales-analytics/actions/workflows/dbt_ci.yml/badge.svg)

An analytics engineering project that turns raw TPC-H data in Snowflake into
business-ready marts, with tests, documentation and CI.

## Business context

A global distributor wants to answer three questions:

| Question | Model |
|---|---|
| How does revenue evolve by month, region and customer segment? | `mart_revenue_monthly` |
| Who are the best customers and who is at risk of churn? | `mart_customer_segmentation` |
| Which suppliers deliver late and how much revenue is affected? | `mart_supplier_performance` |

## Dashboard

![Dashboard](docs/dashboard.png)

Built in Power BI from CSV exports of the three business marts (static snapshot).

## Architecture

```mermaid
flowchart LR
    A[SNOWFLAKE_SAMPLE_DATA.TPCH_SF1] --> B[staging: views]
    B --> C[intermediate: int_order_items_enriched]
    C --> D[marts: dims, fct_order_items]
    D --> E[mart_revenue_monthly]
    D --> F[mart_customer_segmentation]
    D --> G[mart_supplier_performance]
    E --> H[Power BI dashboard]
    F --> H
    G --> H
```

**Stack:** Snowflake, dbt, GitHub Actions, Power BI.

## Lineage

![Lineage](docs/lineage.png)

## Modeling decisions

- **Grain of the fact:** one row per order item (`order_id` + `line_number`), so
  any metric can be aggregated up without fan-out.
- **Net revenue:** gross price minus discount. Tax is charged on top of the price
  and is not part of revenue.
- **Surrogate keys:** generated with `dbt_utils.generate_surrogate_key` on both
  the dimensions and the fact, so joins rely on the same formula.
- **Incremental fact:** `fct_order_items` is incremental by `order_date`.
  In a test that first loaded ~95% of the data, the incremental run adding the rest took 5.7s,
  versus 7.4s to rebuild the partial table. The gain is small at ~6M rows and grows
  with table size.
- **RFM segmentation:** quartiles with `ntile(4)`, summed into a score, with a
  priority rule for high-value customers who stopped buying (`At_risk`).
- **Customer mart scope:** only customers with at least one order (~100k of 150k).

## Snapshot (SCD2)

`snap_customer` tracks changes to `market_segment` and `account_balance` using the
dbt `check` strategy. Because the TPC-H sample data is read-only and static, a copy
of `CUSTOMER` (`snapshot_source.customer_scd_simulation`) simulates a source system
that changes. After updating three customers and running `dbt snapshot` again, each
one has two rows: the closed old version and the open current one.

![Snapshot](docs/snapshot.png)

## Testing and CI

- 59 tests: unique, not_null, relationships, accepted_values,
  `unique_combination_of_columns`, `expression_is_true`, `accepted_range`
  and singular tests for business rules.
- GitHub Actions runs `dbt build` on every pull request, in an isolated
  schema per PR (`ci_pr_<number>`).

  - Snapshots are excluded from the CI build: they only make sense on a source that
  changes over time, so they are run manually.

## How to run

1. Create a Snowflake account (the sample data share is included).
2. Run the setup:
   ```sql
   CREATE WAREHOUSE IF NOT EXISTS DBT_WH WAREHOUSE_SIZE='XSMALL' AUTO_SUSPEND=60 AUTO_RESUME=TRUE;
   CREATE DATABASE IF NOT EXISTS DBT_PORTFOLIO;
   ```
3. Set the environment variables: `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`,
   `SNOWFLAKE_PASSWORD`, `SNOWFLAKE_ROLE`, `SNOWFLAKE_DATABASE`,
   `SNOWFLAKE_WAREHOUSE`, `SNOWFLAKE_SCHEMA`.
4. Install and build:
   ```
   pip install dbt-snowflake
   dbt deps
   dbt build
   ```

## Limitations and next steps

- Data is synthetic: delays are uniform across suppliers, so rankings
  reflect chance rather than real performance.
- Staging model names (`___regions`, `__orders`...) predate the naming
  convention in `STYLE_GUIDE.md`.
- CI uses `ACCOUNTADMIN`; in production it would use a least-privilege role.
- Not included: source freshness, `recency` test (dataset is from 1998).