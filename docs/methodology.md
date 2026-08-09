# Methodology

## Dataset construction

The private reference design contained monthly product histories across member, deposit, lending, investment and external-financial-position domains. The public proof of concept retains only that analytical shape. A synthetic generator creates a normalized member-month panel with realistic persistence, seasonality, trend, missingness and correlated financial measures.

## Forecasting

Monthly total financial assets are forecast using:

1. A 12-month seasonal-naive benchmark.
2. A deterministic linear trend.
3. A random forest using lags 1, 2, 3, 6 and 12 plus month-of-year.

Expanding-window, one-step-ahead validation is used over the final 12 observed months. MAE, RMSE and MAPE are reported. The best model is then refit to produce a six-month scenario forecast.

## Statistical modelling

Three-month percentage asset growth is modelled with multivariable linear regression. Predictors include starting assets, relationship tenure, active products, digital activity, contribution amount, rate and segment. Numeric predictors are standardized; categorical predictors are one-hot encoded. Bootstrap resampling estimates coefficient uncertainty without relying on a specialist statistical package.

Associations are not interpreted as causal effects.

## Predictive modelling

The classification target is whether financial assets increase by at least 5% over the following three months. Logistic regression provides an interpretable benchmark and random forest captures nonlinear interactions. The final six months form the temporal holdout set. ROC-AUC, PR-AUC, precision, recall, F1 and confusion matrices are reported.

## Leakage controls

- Targets use only future values relative to each observation.
- The split is chronological rather than random.
- Preprocessing is fit only on training data through pipelines.
- Member identifiers and future balances are excluded from predictors.
- Forecast evaluation uses expanding training windows.

## Limitations

- Synthetic behaviour cannot validate real-world generalization.
- Aggregate monthly history is short for complex forecasting.
- Correlated financial variables can make coefficient interpretation unstable.
- Classification thresholds require operational cost-benefit analysis.
- Production use requires fairness, privacy, drift and governance controls.
