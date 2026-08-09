# Reproducible execution results

The complete notebook workflow was executed against 43,200 synthetic member-month records covering January 2022 through December 2025.

## Forecasting

| Model | MAE | RMSE | MAPE |
|---|---:|---:|---:|
| Linear trend | $205,619 | $241,408 | 0.45% |
| Random forest | $726,679 | $775,147 | 1.60% |
| Seasonal naive | $3,168,702 | $3,173,169 | 6.96% |

Linear trend was selected for the six-month demonstration forecast because it achieved the lowest rolling-origin MAE.

## Statistical model

The temporal holdout produced an R² of 0.229 and MAE of 0.122 for three-month percentage growth. Bootstrap intervals were generated for the interpretable numeric coefficients. The estimates reflect synthetic-data construction and must not be interpreted as evidence of real behavioural relationships or causation.

## Predictive classification

| Model | ROC-AUC | PR-AUC | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|
| Logistic regression | 0.822 | 0.744 | 0.612 | 0.815 | 0.699 |
| Random forest | 0.823 | 0.744 | 0.656 | 0.748 | 0.699 |

Model selection should consider operational costs and probability calibration, not a single metric. These results verify the proof-of-concept implementation only.
