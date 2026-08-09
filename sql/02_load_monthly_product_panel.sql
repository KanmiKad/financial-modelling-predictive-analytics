/* Promotes normalized product histories into one member-month analytical panel. */
CREATE OR ALTER PROCEDURE analytics.LoadMemberMonth
    @MonthEnd date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MonthEnd <> EOMONTH(@MonthEnd)
        THROW 51001, 'MonthEnd must be the final calendar day of a month.', 1;

    BEGIN TRANSACTION;

    DELETE FROM analytics.MemberMonth
    WHERE month_end = @MonthEnd;

    ;WITH ProductAggregate AS (
        SELECT
            pm.member_id,
            SUM(CASE WHEN pm.product_domain = 'Demand' THEN COALESCE(pm.book_balance, 0) ELSE 0 END) AS demand_balance,
            SUM(CASE WHEN pm.product_domain = 'Loan' THEN ABS(COALESCE(pm.book_balance, 0)) ELSE 0 END) AS loan_balance,
            SUM(CASE WHEN pm.product_domain = 'InternalInvestment' THEN COALESCE(pm.market_value, pm.book_balance, 0) ELSE 0 END) AS internal_investment_value,
            SUM(CASE WHEN pm.product_domain = 'PartnerInvestment' THEN COALESCE(pm.market_value, pm.book_balance, 0) ELSE 0 END) AS partner_investment_value,
            SUM(COALESCE(pm.monthly_contribution, 0)) AS monthly_contribution,
            SUM(CASE WHEN pm.product_status = 'Active' THEN 1 ELSE 0 END) AS active_products,
            SUM(CASE WHEN pm.interest_rate IS NOT NULL THEN pm.interest_rate * ABS(COALESCE(pm.book_balance, 0)) ELSE 0 END)
                / NULLIF(SUM(CASE WHEN pm.interest_rate IS NOT NULL THEN ABS(COALESCE(pm.book_balance, 0)) ELSE 0 END), 0) AS weighted_interest_rate
        FROM analytics.ProductMonth AS pm
        WHERE pm.month_end = @MonthEnd
        GROUP BY pm.member_id
    ),
    ExternalAggregate AS (
        SELECT
            efp.member_id,
            SUM(CASE WHEN efp.position_type = 'Asset' THEN COALESCE(efp.total_value, 0) ELSE 0 END) AS external_asset_value,
            SUM(CASE WHEN efp.position_type = 'Liability' THEN COALESCE(efp.total_value, 0) ELSE 0 END) AS external_liability_value,
            MAX(CASE WHEN efp.application_status = 'Pending' THEN 1 ELSE 0 END) AS application_pending
        FROM analytics.ExternalFinancialPosition AS efp
        WHERE efp.observation_date <= @MonthEnd
        GROUP BY efp.member_id
    )
    INSERT INTO analytics.MemberMonth (
        member_id, month_end, demand_balance, loan_balance,
        internal_investment_value, partner_investment_value,
        external_asset_value, external_liability_value,
        monthly_contribution, weighted_interest_rate,
        active_products, application_pending
    )
    SELECT
        m.member_id,
        @MonthEnd,
        COALESCE(pa.demand_balance, 0),
        COALESCE(pa.loan_balance, 0),
        COALESCE(pa.internal_investment_value, 0),
        COALESCE(pa.partner_investment_value, 0),
        COALESCE(ea.external_asset_value, 0),
        COALESCE(ea.external_liability_value, 0),
        COALESCE(pa.monthly_contribution, 0),
        pa.weighted_interest_rate,
        COALESCE(pa.active_products, 0),
        CONVERT(bit, COALESCE(ea.application_pending, 0))
    FROM analytics.Member AS m
    LEFT JOIN ProductAggregate AS pa ON pa.member_id = m.member_id
    LEFT JOIN ExternalAggregate AS ea ON ea.member_id = m.member_id;

    COMMIT TRANSACTION;
END;
GO
