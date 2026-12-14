# E-commerce Analysis (BigQuery SQL)

A SQL analysis of a public, generated e-commerce dataset on BigQuery, in three parts: which months show unusual revenue changes, how the purchase funnel converts, and how often customers come back.

**Status:** all three questions are complete. A dashboard is planned (see [Next Steps](#next-steps)).

## At a Glance

1. **Revenue anomalies:** November 2026 is the clear outlier (+104% against its trailing three-month average). 45% of that month's orders came in its last five days, and the rise was broad across channels, categories and customer types.
2. **Funnel:** 26.6% of sessions end in a purchase (63.3% add to cart, 42.0% of carts purchase), with no meaningful difference between traffic sources.
3. **Repeat buying:** 30.6% of customers order more than once, usually after a long gap (median 270 days). Within a year, 10% to 22% of customers reorder, depending on when they first bought, and the rate does not differ by acquisition channel.

The SQL is in [`sql/`](sql/). The setup and data checks (`00a`, `00b`) share one file where I comment out the queries I don't need and run the one I want. Each query's output is in [`results/`](results/) as CSV, named after its label.

## Data

- **Source:** the public synthetic dataset `bigquery-public-data.thelook_ecommerce` (a fashion e-commerce store). I copied the tables used (`orders`, `order_items`, `products`, `users`, `events`) into my own BigQuery dataset so results do not change when the source updates.
- **Orders:** 124,665 orders from January 2019, placed by 65,932 customers with at least one valid order (not fully cancelled or returned). The copy ends on Dec 1, 2026, which is a partial day, so the analysis covers complete months through **Nov 30, 2026**.
- **Events:** 2,424,774 events in 680,923 sessions, from Jan 2019 to Dec 4, 2026. The funnel uses the 680,920 sessions that start before Dec 1, 2026.
- **Traffic source:** the two tables use different channel names. `users.traffic_source` is the customer's acquisition channel (Search, Organic, Email, Display, Facebook) and is used in Questions 1 and 3. `events.traffic_source` is the session's channel (Email, Adwords, YouTube, Facebook, Organic) and is used in Question 2. They are different fields and are not compared.
- **Revenue and orders:** revenue is the sum of `sale_price` for items that were not cancelled or returned, and each order is dated once by `orders.created_at` (`order_summary`, one row per order).

## Question 1: Which months show unusual revenue changes, and why?

### Key Findings

- **One month stands far above the rest.** Six months with at least 100 orders moved more than 30% against their trailing three-month average. November 2026 is at **+104%**, double the next highest.

| Month | Revenue vs trailing 3-month average |
|---|---|
| **Nov 2026** | **+104%** |
| Apr 2020 | +52% |
| Dec 2019 | +42% |
| Nov 2019 | +32% |
| May 2023 | +31% |
| Mar 2020 | +30% |

- **The Nov 2026 jump is concentrated in its last five days.** 45% of November's orders and revenue came in Nov 26–30, when orders rose from about 165 a day (Nov 1–25) to about 677 a day, roughly 4×. Average order value stayed about the same (around 86), so the rise is more orders, not larger baskets.
- **It is broad, not driven by one segment.** Every customer acquisition channel rose between 3.7× and 4.5×, with the channel mix barely changing (Search is about 72% of orders before and during). Across 26 product categories the rise ranged from 1.7× to 6.0× (median 3.9×). Both customer types rose: orders from first-time customers 4.7×, from returning customers 3.3× (returning customers' share of orders fell from 43% to 35%).
- **A second table shows it too, with a different size.** Purchase events rise 3.1× against 3.8× in orders (Nov 15–25 against Nov 26–30), so the size is roughly 3× to 4× depending on the table and baseline. Both tables come from the same generator, so this is not fully independent evidence.
- **It is not a repeating holiday pattern in this data.** The same days in 2025 show no ramp, and earlier Novembers moved only between -10% and +6% month-over-month.
- **The early flags (2019–2020) come from the store's rapid early growth**, when monthly orders were still in the low hundreds. May 2023 is a single moderate jump.

These are descriptions of the data. No business cause is claimed.

### Walkthrough

| Step | Query | Finding |
|---|---|---|
| Clean one-row-per-order table (`00a`) | [`00_setup_and_checks.sql`](sql/00_setup_and_checks.sql) | Each order dated once |
| Data checks (`00b`) | [`00_setup_and_checks.sql`](sql/00_setup_and_checks.sql) | 25.9% of orders had items dated on different days |
| Monthly revenue, change and anomaly flag | [`01a`](sql/01a_monthly_revenue_anomalies.sql) | Six flagged months, Nov 2026 far above the rest |
| Daily orders, Oct–Nov 2026 | [`01b`](sql/01b_nov2026_daily.sql) | Ramp over Nov 26–30 |
| Same days in 2025 | [`01c`](sql/01c_nov2026_vs_2025_daily.sql) | No ramp in 2025 |
| By product category | [`01d`](sql/01d_nov2026_by_category.sql) | 1.7× to 6.0×, median 3.9× |
| By traffic source | [`01e`](sql/01e_nov2026_by_traffic_source.sql) | 3.7× to 4.5× |
| First-time vs returning customers | [`01f`](sql/01f_nov2026_new_vs_returning.sql) | 4.7× vs 3.3× |

Key technique, month-over-month change and a trailing average that excludes the current month:

```sql
LAG(revenue) OVER (ORDER BY month) AS last_month_revenue,
AVG(revenue) OVER (
  ORDER BY month
  ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
) AS trailing_avg
...
CASE WHEN orders >= 100 AND ABS(vs_trailing_avg) > 0.30
     THEN TRUE ELSE FALSE END AS is_anomaly
```
The 30% threshold and the 100-order minimum are my choices, and Mar 2020 is borderline (30.3%).

## Question 2: How does the purchase funnel convert, and does it differ by traffic source?

### Key Findings

- **Funnel:** every session includes a product view (680,920 sessions). 63.3% add to cart (430,947), and 42.0% of carts end in a purchase (180,920), which is **26.6% of all sessions**. Of the carts, 29% are cancelled before buying and 29% are left with neither a purchase nor a cancel.
- **Conversion does not differ by traffic source.** The gaps are fractions of a percentage point, and a statistical test finds them consistent with chance (test statistic 1.28 against a 5% threshold of 9.49).

| Traffic source (`events`) | Sessions | Session → cart | Cart → purchase | Session → purchase |
|---|---|---|---|---|
| Email | 306,585 | 63.2% | 42.0% | 26.6% |
| Adwords | 203,796 | 63.3% | 41.9% | 26.5% |
| YouTube | 68,421 | 63.2% | 42.1% | 26.6% |
| Facebook | 68,160 | 63.4% | 42.1% | 26.7% |
| Organic | 33,958 | 63.6% | 41.9% | 26.7% |

- **Session paths are highly structured.** Every purchase session includes a cart, the `cancel` event only occurs in sessions that went product → cart → cancel, and every session that visited the home page ended in a purchase (87,207 sessions).

### Walkthrough

| Step | Query | Finding |
|---|---|---|
| Which event sequences occur | [`02a`](sql/02a_session_paths.sql) | Six paths; every purchase includes a cart |
| Purchases vs orders by month | [`02b`](sql/02b_purchases_vs_orders.sql) | About 1.4 to 1.5 purchase sessions per order; 1.30 in Nov 2026 |
| Daily purchases vs orders, Nov 2026 | [`02c`](sql/02c_nov2026_purchases_vs_orders_daily.sql) | Surge also in events (3.1× vs 3.8×) |
| Funnel by traffic source | [`02d`](sql/02d_funnel_by_traffic_source.sql) | Same funnel in every source |

Key technique, one row per session with a flag per stage:

```sql
SELECT
  session_id,
  ANY_VALUE(traffic_source) AS traffic_source,
  MIN(created_at) AS session_start,
  MAX(IF(event_type = 'cart', 1, 0)) AS added_to_cart,
  MAX(IF(event_type = 'purchase', 1, 0)) AS purchased
FROM events
GROUP BY session_id
```
I checked that no session has more than one traffic source, and that sessions and purchases add up to the totals.

## Question 3: How often do customers come back?

### Key Findings

- **Most customers buy once.** Of 65,932 customers, 69.4% placed one order, 21.9% two, 6.3% three and 2.5% four. Nobody placed more than four.
- **Repeat customers come back slowly.** Days from first to second order: 25% within 84 days, median 270, 25% after 633.
- **Repeat rates are higher for newer customers.** Share who reorder within N days of their first order, by year of first order:

| First-order year | Customers | 30 days | 90 days | 180 days | 365 days |
|---|---|---|---|---|---|
| 2019 | 701 | 1.3% | 2.4% | 4.9% | 9.7% |
| 2020 | 2,290 | 0.8% | 2.5% | 4.9% | 10.3% |
| 2021 | 3,806 | 1.2% | 3.2% | 5.8% | 11.5% |
| 2022 | 5,666 | 1.2% | 3.3% | 6.3% | 12.5% |
| 2023 | 7,631 | 1.2% | 3.7% | 7.2% | 14.1% |
| 2024 | 10,151 | 1.6% | 4.3% | 8.4% | 16.5% |
| 2025 | 13,616 | 2.0% | 6.2% | 12.1% | 22.1% |
| 2026 | 22,071 | 5.9% | 12.1% | 18.1% | not yet observable |

- **Caution:** each cohort's windows fall in a different calendar period, and 2026 windows overlap the period of much higher activity (including the Nov 2026 surge, when returning customers' orders rose 3.3×). The rise may reflect more activity in the dataset in recent months, not a change in customer behavior.
- **Repeat rate does not differ by acquisition channel.** Among the 42,580 customers whose first order was at least 365 days before the data ends, the share who reordered within a year ranged from 15.4% (Display) to 17.9% (Facebook). A statistical test finds the differences consistent with chance (test statistic 6.43 against a 5% threshold of 9.49).

| Acquisition channel (`users`) | Customers | Reordered within 365 days |
|---|---|---|
| Search | 29,829 | 16.2% |
| Organic | 6,409 | 16.4% |
| Facebook | 2,517 | 17.9% |
| Email | 2,134 | 15.6% |
| Display | 1,691 | 15.4% |
| **All** | **42,580** | **16.3%** |

Facebook is the highest, but with five channels compared one of them looking about two standard errors above average is not unusual, and the overall test finds no gap. This sample is smaller than the 65,932 customers above because recent customers do not yet have a full year of history.

### Walkthrough

| Step | Query | Finding |
|---|---|---|
| Orders per customer | [`03a`](sql/03a_orders_per_customer.sql) | 69.4% one order, maximum four |
| Days to second order | [`03b`](sql/03b_days_to_second_order.sql) | Median 270 days |
| Repeat rate within N days by cohort year | [`03c`](sql/03c_repeat_rate_by_cohort_year.sql) | 10% to 22% within a year |
| Repeat rate within 365 days by acquisition channel | [`03d`](sql/03d_repeat_rate_by_acquisition_channel.sql) | 15.4% to 17.9%, no significant difference |

Key technique, counting a customer toward a window only when the whole window has elapsed before the data ends (this avoids right-censoring bias, where recent customers look like non-repeaters just because they have had no time to reorder):

```sql
SAFE_DIVIDE(
  COUNTIF(days_observable >= 90 AND days_to_second <= 90),
  COUNTIF(days_observable >= 90)
) AS repeat_90d
```

## Data Quality Checks

- **Order dates were inconsistent.** About **25.9%** of orders (32,326 of 124,665) have items dated on different days, 1 to 3 days apart. Counting orders by item date therefore double-counted them in daily totals. I fixed this by dating each order once by its creation time, then confirmed that daily order counts add up to the monthly count.
- **Revenue reconciled** between the daily and monthly queries.
- **Status filter checked.** Roughly a quarter of orders are excluded as fully cancelled or returned, and the share is similar in 2025 and 2026. The Nov 2026 surge also appears when no status filter is applied.
- **Purchase events do not match orders one-to-one.** There are about 1.4 to 1.5 purchase sessions per order in most months. Cancellations do not explain it: the orders table includes cancelled and returned orders, and no session contains both a purchase and a cancel. I did not find the cause and treat it as a property of the dataset.
- **"First order" means a customer's first valid order.** A customer whose earlier order was fully cancelled or returned counts here by their first valid one.

## Limitations

- **The dataset is synthetic (generated by a script).** Findings describe a generated store, not real customers, and I do not claim a business cause for the November 2026 surge.
- **The numbers reflect how the data was generated, not shopper behavior.** The four non-purchase session paths add up to exactly 500,000 and are each about a quarter, session shares by source are almost exactly 45%, 30%, 10%, 10% and 5%, every home-page session ends in a purchase, and no customer has more than four orders. "No difference between traffic sources" (in conversion and in repeat rate) is therefore expected, and I make no claim about real-world channel performance.
- **The data ends at the peak.** The last complete day (Nov 30) is the busiest, so the data cannot show whether the surge continued or faded.
- The 30% threshold and 100-order minimum are judgment calls. Borderline months such as Mar 2020 change status with small changes in definition, and percent changes on very small monthly volumes (early 2019) are unreliable.
- The 365-day repeat rate for the 2026 cohort is empty because no 2026 customer has a full year of history yet.

## Project Structure

```
.
├── sql/        # 00 setup and checks (one file: 00a view, 00b checks), 01a–01f anomalies, 02a–02d funnel, 03a–03d repeat buying
├── results/    # each query's output as CSV, named by its label (e.g. 01a_..., 03d_...)
└── README.md
```

## Next Steps

Not yet done:

- A Looker Studio dashboard connected to the final views.

## Author

Nguyễn Đức Trung · [GitHub](https://github.com/Trunk2004) · ductrung2029@gmail.com
