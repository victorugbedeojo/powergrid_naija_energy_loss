# PowerGrid Naija: Energy Loss and Revenue Analytics

**A SQL and Power BI analysis of where a fictional Nigerian electricity distribution company (DisCo) loses its energy and revenue, and what to fix first.**

> **Data note:** all data in this project is **synthetic**. It was generated to mimic the structure and problems of Nigerian DisCos such as EEDC. The company, feeders, customers and figures are fictional. The project demonstrates the analytical method, not the performance of any real company.

## Dashboard preview

**Page 1: Energy Loss and Revenue Analysis**

![Energy loss and revenue dashboard](images/Revenue.png)

**Page 2: Reliability and Customer Experience**

![Reliability and customer experience dashboard](images/Customers.png)

## Business problem

Nigerian DisCos lose a large share of the energy they receive before it turns into money. Some energy is never billed (theft, bypassed or missing meters, estimated billing), and some billed energy is never paid. Together these are called **ATC&C loss** (Aggregate Technical, Commercial and Collection loss).

This project answers:

1. How much energy does the DisCo lose, and is it improving?
2. Which feeders lose the most, and is the cause billing or collection?
3. Which customers and tariff bands hold the unpaid money?
4. What do outages and complaints tell us about service quality?
5. What should management fix first?

## Key definitions

| Term | Meaning |
|---|---|
| Feeder | A power line carrying electricity from a substation to a group of customers |
| Billing efficiency | Energy billed / energy received |
| Collection efficiency | Money paid / money billed |
| ATC&C loss | 1 - (billing efficiency x collection efficiency) |
| Tariff bands A to E | Supply tiers. Band A gets the most supply hours and pays the highest tariff |
| Meter types | Prepaid (pay first), Postpaid (billed after use), Unmetered (billed an estimate) |

## Headline results (Jul 2025 to Jun 2026)

| Metric | Value |
|---|---|
| ATC&C loss (12 months) | **48.7%** |
| Billing efficiency | 75.2% |
| Collection efficiency | 68.2% |
| Energy received | 9.89K MWh |
| Billed but unpaid | **₦305.9M** |
| Unmetered customers | 27.8% |
| Outages / outage hours | 600 / 7,604 hours |
| Complaints | 800 (88 escalated) |

## Key findings

1. **Loss is high but improving.** ATC&C loss fell from 51.8% in Jul 2025 to 44.6% in Jun 2026. Billing efficiency rose from 72.4% to 78.0% and collection efficiency from 66.6% to 71.0%. Even the best month still loses almost half of the energy received.
2. **Rural feeders are the worst.** Rural feeders average 58.9% loss versus 42.9% for urban ones. The five worst feeders are Nsukka Rural 11kV (64.4%), Opi 11kV (63.8%), Abakpa 11kV (63.7%), Emene 11kV (62.0%) and Nibo 11kV (61.9%).
3. **Different feeders have different problems.** Abakpa (54.0% billing efficiency) and Nsukka Rural (61.0%) mainly lose energy that is never billed. Nibo (54.5% collection efficiency) and Opi (56.5%) mainly have customers who are billed but do not pay.
4. **Band A holds the money, and the debt.** Band A customers (376 of 2,000) generate about 78% of billed revenue (₦749.9M of ₦963.3M) but collect only 66.7%. Bands B to E collect 72.7% to 74.2%.
5. **Postpaid customers owe most of the unpaid money.** Postpaid customers are 16% of customers but account for about **79% of unpaid bills** (₦242.2M of ₦305.9M). The seven largest debtors are all industrial, postpaid, Band A customers on 33kV feeders, owing ₦7.8M to ₦13.6M each (about ₦78.5M together, roughly 26% of all unpaid bills).
6. **Unmetered customers pay least and complain most.** They collect only 28.2% of what is billed, versus 98.0% for prepaid and 56.9% for postpaid. They file 60.2 complaints per 100 customers (prepaid: 31.7, postpaid: 34.1), which is 42% of all complaints from 28% of customers.
7. **Transformer faults dominate outages.** They cause 53.3% of outage hours (4,052 of 7,604), at about 22 hours per fault. Vandalism is rare (38 outages) but the slowest to fix, at 26.8 hours each. About 95% of outage hours are unplanned, which points to too little preventive maintenance.
8. **Poor supply goes with higher loss.** Rural feeders average 303 outage hours per feeder versus 192 for urban (about 58% more). Industrial feeders are the exception: few outages (76 hours on average) but 52.4% loss, because the problem there is large postpaid customers who do not pay.
9. **Complaints are a warning signal for collection.** Feeders in the highest-complaint quartile collect 65.5% on average versus 75.9% in the lowest quartile, and lose 51.2% versus 43.3%. Billing complaints (new connection delay, 19.0 days; wrong tariff band, 15.8 days) take longest to resolve. This is an association, not proof of cause.

## Recommendations

- **Recover industrial postpaid debt first.** A handful of Band A industrial customers hold about a quarter of all unpaid bills. Use payment plans, and disconnect persistent non-payers.
- **Meter and enforce on rural feeders.** Start with Nsukka Rural, Opi, Abakpa and Emene, where billing efficiency is lowest.
- **Move postpaid and unmetered customers to prepaid or smart meters.** Prepaid already collects 98%.
- **Replace aging transformers on rural feeders** and add security patrols against vandalism.
- **Fix billing complaints faster.** Prioritise tariff-band corrections and new connections, which have the longest resolution times and the most escalations.

## Tools

| Tool | Use |
|---|---|
| Python | Generated the synthetic dataset |
| Google Sheets | Data staging |
| MySQL 8.0 | Schema, views and analysis queries |
| Power BI | Data model, DAX measures and a two-page dashboard |

## Data model

Eight tables: three dimensions and five fact tables. Data covers Jul 2025 to Jun 2026 and is synthetic.

| Type | Table | Rows | Description |
|---|---|---|---|
| Dimension | business_units | 6 | Area offices and zones |
| Dimension | feeders | 36 | 11kV and 33kV feeders |
| Dimension | customers | 2,000 | Meter type, tariff band, feeder |
| Fact | energy_received | 432 | Energy delivered to each feeder per month |
| Fact | billing | 22,634 | Energy and amount billed per customer per month |
| Fact | payments | 28,814 | Payments received, linked to billing month |
| Fact | outages | 600 | Outage events with cause and duration |
| Fact | complaints | 800 | Customer complaints and resolution |

```mermaid
erDiagram
    business_units ||--o{ feeders : has
    feeders ||--o{ customers : serves
    feeders ||--o{ energy_received : receives
    feeders ||--o{ outages : experiences
    customers ||--o{ billing : is_billed
    customers ||--o{ payments : pays
    customers ||--o{ complaints : files
```

Synthetic data rules: prepaid customers pay about 98% of what they use, postpaid about 57%, unmetered about 28%. Tariffs used (NGN per kWh): A 209.5, B 63, C 50, D 43, E 40. These are illustrative, not official rates.

## SQL

All analysis reads from **six views**, which are also the tables Power BI connects to.

| View | Purpose |
|---|---|
| vw_monthly_atcc_loss | Monthly loss, billing and collection efficiency |
| vw_feeder_monthly | Feeder by month: received, billed and paid |
| vw_feeder_scorecard | One row per feeder: loss, outages and complaints |
| vw_customer_summary | One row per customer: billed, paid, complaints |
| vw_outage_detail | Outages with feeder and zone attributes |
| vw_complaint_detail | Complaints with customer and feeder attributes |

Techniques used: CTEs, multi-table joins, aggregation, `COALESCE`, a window function (`NTILE`) and views.

Two design choices worth noting:

- **Summing before joining.** Billing and payments are each summed in their own CTE first, then joined. Joining the raw tables directly would multiply rows and give wrong totals.
- **Ratio of sums, not average of ratios.** Efficiency is calculated as total billed / total received. Averaging monthly percentages gives wrong answers.

## Power BI

**Model:** the six views plus two lookup tables (`DimDate`, `DimFeeder`) joined by eight many-to-one relationships, so one slicer filters every visual.

```
DimDate =
ADDCOLUMNS(
    CALENDAR(DATE(2025, 7, 1), DATE(2026, 6, 30)),
    "Year", YEAR([Date]),
    "Month Number", MONTH([Date]),
    "Month", FORMAT([Date], "mmm yyyy"),
    "Month Sort", YEAR([Date]) * 100 + MONTH([Date])
)

DimFeeder =
SUMMARIZE(
    vw_feeder_scorecard,
    vw_feeder_scorecard[feeder_id], vw_feeder_scorecard[feeder_name],
    vw_feeder_scorecard[feeder_type], vw_feeder_scorecard[voltage_kv],
    vw_feeder_scorecard[business_unit_name], vw_feeder_scorecard[zone]
)
```

**Core measures**

```
Billing Efficiency % =
DIVIDE(SUM(vw_feeder_monthly[billed_kwh]), SUM(vw_feeder_monthly[received_kwh]))

Collection Efficiency % =
DIVIDE(SUM(vw_feeder_monthly[paid_ngn]), SUM(vw_feeder_monthly[billed_ngn]))

ATC&C Loss % =
1 - [Billing Efficiency %] * [Collection Efficiency %]

Energy Received (MWh) =
DIVIDE(SUM(vw_feeder_monthly[received_kwh]), 1000)

Unpaid (M NGN) =
DIVIDE(SUM(vw_feeder_monthly[billed_ngn]) - SUM(vw_feeder_monthly[paid_ngn]), 1000000)

Customer Collection % =
DIVIDE(SUM(vw_customer_summary[paid_ngn]), SUM(vw_customer_summary[billed_ngn]))

Unmetered Customers % =
DIVIDE(
    CALCULATE(COUNTROWS(vw_customer_summary), vw_customer_summary[meter_type] = "Unmetered"),
    COUNTROWS(vw_customer_summary)
)

Total Outages = COUNTROWS(vw_outage_detail)
Outage Hours = SUM(vw_outage_detail[duration_hours])

Unplanned Share % =
DIVIDE(
    CALCULATE(SUM(vw_outage_detail[duration_hours]), vw_outage_detail[outage_type] = "Unplanned"),
    SUM(vw_outage_detail[duration_hours])
)

Total Complaints = COUNTROWS(vw_complaint_detail)
Avg Resolution Days = AVERAGE(vw_complaint_detail[resolution_days])

Escalated Complaints =
CALCULATE(COUNTROWS(vw_complaint_detail), vw_complaint_detail[status] = "Escalated")
```

**Dashboard pages**

- **Page 1, Energy Loss and Revenue Analysis:** six KPI cards, monthly loss trend, top 10 feeders by loss, billed vs paid by tariff band, collection by meter type, key findings and zone / feeder type / month slicers.
- **Page 2, Reliability and Customer Experience:** KPI cards for outages and complaints, outage hours by cause, top 10 feeders by outage hours, average days to resolve by complaint type, an outages-vs-loss bubble chart, planned vs unplanned outages, and a complaints treemap.

## Data validation

- Row counts for all eight tables were checked against the source files.
- **Issue found:** the `complaints` table imported 784 of 800 rows. The 16 missing rows were open complaints with blank `date_resolved` and `resolution_days`, which the import wizard skipped.
- **Fix:** the 16 rows were inserted with NULL values. After the fix the table had 800 rows, 16 of them with a NULL `date_resolved`.
- Dashboard figures were reconciled against the SQL results (for example, Jun 2026 shows 78.0%, 71.0% and 44.6% in both).

## How to reproduce

1. Run `sql/01_schema.sql` in MySQL to create the database and tables.
2. Import the CSV files from `data/` in this order: business_units, feeders, customers, energy_received, billing, payments, outages, complaints.
3. Run `sql/02_data_validation.sql` and check the row counts.
4. Run `sql/03_views.sql` to create the six views.
5. Run `sql/04_analysis_queries.sql` to reproduce the findings.
6. Open `powerbi/EEDC.pbix` in Power BI Desktop. It connects to MySQL through an ODBC data source named `powergrid_naija`, so create that data source first (MySQL ODBC driver, database `powergrid_naija`), then refresh.

## Limitations

- The data is synthetic and covers one year, so results illustrate the method and are not benchmarks of real DisCos.
- Tariffs are illustrative.
- The relationship between complaints and collection is an association, not proof of cause.
- The `capacity_mw` column in `feeders` is not used, because it was not scaled to the energy volumes in the dataset.

## Repository structure

```
powergrid-naija-energy-loss/
├── README.md
├── data/        8 CSV files
├── sql/         schema, validation, views and analysis queries
├── powerbi/     EEDC.pbix
└── images/      Revenue.png, Customers.png
```

## Author

**Kadama**, data analyst (MySQL, Power BI, Excel). Open to remote and local opportunities.
