/* Sanitized proof-of-concept schema. Uses neutral names and no production identifiers. */
IF SCHEMA_ID('analytics') IS NULL EXEC('CREATE SCHEMA analytics');
GO

DROP TABLE IF EXISTS analytics.MemberMonth;
DROP TABLE IF EXISTS analytics.ExternalFinancialPosition;
DROP TABLE IF EXISTS analytics.ProductMonth;
DROP TABLE IF EXISTS analytics.Member;
GO

CREATE TABLE analytics.Member (
    member_id              BIGINT        NOT NULL PRIMARY KEY,
    age_band               VARCHAR(20)   NULL,
    relationship_start_date DATE         NULL,
    region                 VARCHAR(30)   NULL,
    segment                VARCHAR(30)   NULL,
    digital_active         BIT           NOT NULL
);

CREATE TABLE analytics.ProductMonth (
    product_id             BIGINT        NOT NULL,
    member_id              BIGINT        NOT NULL,
    month_end              DATE          NOT NULL,
    product_domain         VARCHAR(30)   NOT NULL,
    product_type           VARCHAR(50)   NULL,
    product_status         VARCHAR(20)   NULL,
    book_balance           DECIMAL(18,2) NULL,
    market_value           DECIMAL(18,2) NULL,
    monthly_contribution   DECIMAL(18,2) NULL,
    interest_rate          DECIMAL(9,6)  NULL,
    CONSTRAINT PK_ProductMonth PRIMARY KEY (product_id, month_end),
    CONSTRAINT FK_ProductMonth_Member FOREIGN KEY (member_id) REFERENCES analytics.Member(member_id),
    CONSTRAINT CK_ProductMonth_Domain CHECK (product_domain IN ('Demand','Loan','InternalInvestment','PartnerInvestment'))
);

CREATE TABLE analytics.ExternalFinancialPosition (
    position_id            BIGINT        NOT NULL,
    member_id              BIGINT        NOT NULL,
    observation_date       DATE          NOT NULL,
    position_type          VARCHAR(20)   NOT NULL,
    position_subtype       VARCHAR(50)   NULL,
    institution_group      VARCHAR(20)   NULL,
    total_value            DECIMAL(18,2) NULL,
    monthly_commitment     DECIMAL(18,2) NULL,
    application_status     VARCHAR(20)   NULL,
    CONSTRAINT PK_ExternalFinancialPosition PRIMARY KEY (position_id, observation_date),
    CONSTRAINT FK_ExternalPosition_Member FOREIGN KEY (member_id) REFERENCES analytics.Member(member_id),
    CONSTRAINT CK_ExternalPosition_Type CHECK (position_type IN ('Asset','Liability'))
);

CREATE TABLE analytics.MemberMonth (
    member_id                    BIGINT        NOT NULL,
    month_end                    DATE          NOT NULL,
    demand_balance               DECIMAL(18,2) NOT NULL,
    loan_balance                 DECIMAL(18,2) NOT NULL,
    internal_investment_value    DECIMAL(18,2) NOT NULL,
    partner_investment_value     DECIMAL(18,2) NOT NULL,
    external_asset_value         DECIMAL(18,2) NOT NULL,
    external_liability_value     DECIMAL(18,2) NOT NULL,
    monthly_contribution         DECIMAL(18,2) NOT NULL,
    weighted_interest_rate       DECIMAL(9,6)  NULL,
    active_products              INT           NOT NULL,
    application_pending          BIT           NOT NULL,
    CONSTRAINT PK_MemberMonth PRIMARY KEY (member_id, month_end),
    CONSTRAINT FK_MemberMonth_Member FOREIGN KEY (member_id) REFERENCES analytics.Member(member_id)
);
GO
