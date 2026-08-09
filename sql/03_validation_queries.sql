/* Completeness, uniqueness, domain and reconciliation checks. */
SELECT member_id, month_end, COUNT(*) AS duplicate_count
FROM analytics.MemberMonth
GROUP BY member_id, month_end
HAVING COUNT(*) > 1;

SELECT
    month_end,
    COUNT(*) AS member_rows,
    SUM(CASE WHEN weighted_interest_rate IS NULL THEN 1 ELSE 0 END) AS missing_rate_rows,
    SUM(CASE WHEN active_products < 0 THEN 1 ELSE 0 END) AS invalid_product_count_rows
FROM analytics.MemberMonth
GROUP BY month_end
ORDER BY month_end;

SELECT
    mm.month_end,
    SUM(mm.demand_balance + mm.internal_investment_value + mm.partner_investment_value) AS panel_internal_assets,
    SUM(CASE WHEN pm.product_domain = 'Demand' THEN COALESCE(pm.book_balance, 0)
             WHEN pm.product_domain IN ('InternalInvestment','PartnerInvestment') THEN COALESCE(pm.market_value, pm.book_balance, 0)
             ELSE 0 END) AS product_internal_assets,
    SUM(mm.demand_balance + mm.internal_investment_value + mm.partner_investment_value)
      - SUM(CASE WHEN pm.product_domain = 'Demand' THEN COALESCE(pm.book_balance, 0)
                 WHEN pm.product_domain IN ('InternalInvestment','PartnerInvestment') THEN COALESCE(pm.market_value, pm.book_balance, 0)
                 ELSE 0 END) AS variance
FROM analytics.MemberMonth AS mm
LEFT JOIN analytics.ProductMonth AS pm
    ON pm.member_id = mm.member_id
   AND pm.month_end = mm.month_end
GROUP BY mm.month_end
ORDER BY mm.month_end;
