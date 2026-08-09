# Financial Modelling, Forecasting and Predictive Analytics

A sanitized, reproducible proof of concept showing how monthly retail-finance data can be transformed into portfolio forecasts, statistical insight, and member-level predictive models. All records are synthetic and all source-system, institution, warehouse, product, and member identifiers are fictional.

## Business questions

1. What is the expected total portfolio balance over the next six months?
2. Which observable factors are associated with three-month balance growth?
3. Which active relationships are most likely to experience material balance growth in the next three months?

The models are decision-support demonstrations, not lending, eligibility, pricing, or automated customer-treatment systems.

## Architecture

```mermaid
flowchart TD
    A["Synthetic source data"] --> B["Neutral SQL analytical mart"]
    B --> C["Monthly panel dataset"]
    C --> D["Portfolio forecasting"]
    C --> E["Statistical modelling"]
    C --> F["Member-level prediction"]
    D --> G["Evaluation and interpretation"]
    E --> G
    F --> G
```

## Repository structure

```text
financial-modelling-predictive-analytics/
├── notebooks/
│   └── financial_modelling_and_predictive_analytics.ipynb
├── sql/
│   ├── 01_create_analytics_schema.sql
│   ├── 02_load_monthly_product_panel.sql
│   └── 03_validation_queries.sql
├── src/
│   └── generate_synthetic_financial_data.py
├── docs/
│   ├── data_dictionary.md
│   ├── methodology.md
│   └── business_interpretation.md
├── data/.gitkeep
├── outputs/.gitkeep
├── requirements.txt
├── .gitignore
└── LICENSE
```

## Analytical design

| Workstream | Methods | Evaluation |
|---|---|---|
| Portfolio forecast | Seasonal-naive baseline, linear trend, lag-based random forest | Rolling-origin MAE, RMSE and MAPE |
| Statistical model | Multivariable linear regression with bootstrap coefficient intervals | Holdout R²/MAE and interval stability |
| Growth prediction | Logistic regression and random forest | Temporal holdout ROC-AUC, PR-AUC, precision, recall and F1 |

Time-aware splits prevent future observations from leaking into training. Model performance is compared with simple baselines, and synthetic-data limitations are stated throughout.

## Demonstration results

The reproducible synthetic run selected linear trend as the lowest-MAE aggregate forecast. On the chronological classification holdout, both candidate models produced approximately `0.82` ROC-AUC and `0.74` precision-recall AUC. These values confirm that the pipeline executes and compares models correctly; they do not estimate performance on real financial data.

![Rolling-origin forecast comparison](outputs/forecast_backtest.png)

## Quick start

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python src/generate_synthetic_financial_data.py
jupyter lab notebooks/financial_modelling_and_predictive_analytics.ipynb
```

Run the notebook from the repository root. It creates charts and result tables under `outputs/`.

## SQL proof of concept

The SQL files show a neutral analytical-mart pattern based on six generalized domains: member, demand deposit, loan, internal investment, partner investment, and declared external financial position. Production object names, organization names, server names, database names, account identifiers, and proprietary classifications are not included.

## Responsible use

- Synthetic results do not establish real-world model effectiveness.
- Predictions must not be used for credit approval, adverse action, pricing, or eligibility.
- A production implementation requires privacy review, fairness testing, drift monitoring, explainability, governance, and human oversight.
- Member identifiers are surrogate values; no personal data is included.
