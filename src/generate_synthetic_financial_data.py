"""Generate a reproducible synthetic monthly retail-finance panel."""
from pathlib import Path
import numpy as np
import pandas as pd

SEED = 42
N_MEMBERS = 900
N_MONTHS = 48


def main():
    rng = np.random.default_rng(SEED)
    root = Path(__file__).resolve().parents[1]
    output = root / "data" / "monthly_financial_panel.csv"
    output.parent.mkdir(parents=True, exist_ok=True)
    months = pd.date_range("2022-01-31", periods=N_MONTHS, freq="ME")
    records = []
    age_bands = rng.choice(["18-29", "30-44", "45-59", "60+"], N_MEMBERS, p=[.18, .34, .29, .19])
    regions = rng.choice(["Central", "North", "East", "West"], N_MEMBERS)
    segments = rng.choice(["Foundation", "Growth", "Established", "Private"], N_MEMBERS, p=[.31, .34, .27, .08])
    base_wealth = rng.lognormal(10.0, .8, N_MEMBERS)
    base_loan = rng.lognormal(10.3, .9, N_MEMBERS) * rng.binomial(1, .68, N_MEMBERS)
    starts = rng.integers(1, 180, N_MEMBERS)

    for idx, month in enumerate(months):
        season = 1 + .025 * np.sin(2 * np.pi * (month.month - 1) / 12)
        macro = 1 + .0035 * idx
        shocks = rng.normal(0, .035, N_MEMBERS)
        digital = rng.binomial(1, np.clip(.58 + .006 * idx, 0, .9), N_MEMBERS)
        products = np.clip(rng.poisson(2.2 + .25 * digital + .004 * starts), 1, 8)
        contributions = np.maximum(0, rng.normal(220 + 65 * digital + 35 * (segments == "Growth"), 180, N_MEMBERS))
        demand = np.maximum(0, base_wealth * .22 * season * macro * (1 + shocks))
        internal = np.maximum(0, base_wealth * .27 * macro * (1 + .5 * shocks) + contributions * idx * .32)
        partner = np.maximum(0, base_wealth * .18 * macro * (1 + .7 * shocks) + contributions * idx * .20)
        external_assets = np.maximum(0, base_wealth * .55 * macro * (1 + .3 * shocks))
        loan = np.maximum(0, base_loan * np.exp(-idx / 190) * (1 + rng.normal(0, .012, N_MEMBERS)))
        external_liability = np.maximum(0, loan * rng.uniform(.12, .45, N_MEMBERS))
        rate = np.clip(.025 + .00055 * idx + rng.normal(0, .004, N_MEMBERS), .005, .09)
        pending = rng.binomial(1, .07 + .04 * (segments == "Growth"), N_MEMBERS)
        total_assets = demand + internal + partner + external_assets
        net_position = total_assets - loan - external_liability
        for i in range(N_MEMBERS):
            records.append((100000 + i, month.date(), age_bands[i], int(starts[i] + idx), regions[i], segments[i],
                            round(demand[i], 2), round(loan[i], 2), round(internal[i], 2), round(partner[i], 2),
                            round(external_assets[i], 2), round(external_liability[i], 2), round(contributions[i], 2),
                            round(rate[i], 6), int(products[i]), int(digital[i]), int(pending[i]),
                            round(total_assets[i], 2), round(net_position[i], 2)))
    columns = ["member_id", "month_end", "age_band", "tenure_months", "region", "segment", "demand_balance",
               "loan_balance", "internal_investment_value", "partner_investment_value", "external_asset_value",
               "external_liability_value", "monthly_contribution", "interest_rate", "active_products",
               "digital_active", "application_pending", "total_financial_assets", "net_financial_position"]
    pd.DataFrame(records, columns=columns).to_csv(output, index=False)
    print(f"Wrote {len(records):,} synthetic member-month rows to {output}")


if __name__ == "__main__":
    main()
