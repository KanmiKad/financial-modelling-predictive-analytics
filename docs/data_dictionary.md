# Data dictionary

The notebook consumes `data/monthly_financial_panel.csv`, generated entirely from synthetic distributions.

| Field | Meaning |
|---|---|
| member_id | Fictional member surrogate key |
| month_end | Monthly observation date |
| age_band | Synthetic age grouping |
| tenure_months | Months since synthetic relationship start |
| region | Fictional operating region |
| segment | Synthetic relationship segment |
| demand_balance | Deposit balance at month end |
| loan_balance | Outstanding lending balance at month end |
| internal_investment_value | Internally administered investment value |
| partner_investment_value | Partner-administered investment value |
| external_asset_value | Self-declared external asset value |
| external_liability_value | Self-declared external liability value |
| monthly_contribution | Net monthly investment contribution |
| interest_rate | Synthetic weighted relationship rate |
| active_products | Count of active product relationships |
| digital_active | Synthetic digital-engagement indicator |
| application_pending | Synthetic pending-application indicator |
| total_financial_assets | Demand plus internal, partner and external assets |
| net_financial_position | Total assets less loan and external liabilities |

No field corresponds to a real person, account, institution, or product code.
