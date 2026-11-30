/*
 * BWDMS - Collections table
 * ----------------------------------------------------------------------------
 * This table was originally ONLY in BWDMS\SQL\CreateCollectionsTable.sql, which
 * Deploy-Database.ps1 never runs (it executes every *.sql in THIS folder). So a
 * freshly deployed database had no dbo.Collections and every page that reads it
 * failed with:
 *
 *     System.Data.SqlClient.SqlException:
 *     Invalid object name 'Collections'.
 *
 * It now lives here so one deploy run creates it. Idempotent: every object is
 * guarded, so re-running is a no-op.
 *
 * NO "USE <database>" statement - Deploy-Database.ps1 targets the verified
 * database directly and refuses scripts that try to switch away from it.
 */

-- ============================================================
-- COLLECTIONS TABLE
-- Stores payments collected from shops by salesmen
-- ============================================================
IF OBJECT_ID('dbo.Collections', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Collections (
        CollectionId        INT IDENTITY(1,1) PRIMARY KEY,
        ShopId              INT NOT NULL,
        SalesmanId          INT NOT NULL,
        DealerId            INT NOT NULL,          -- denormalized for dealer reports
        CollectionDate      DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        CollectionTime      TIME NOT NULL DEFAULT CAST(GETDATE() AS TIME),
        Amount              DECIMAL(18,2) NOT NULL,
        PaymentMode         NVARCHAR(20) NOT NULL DEFAULT 'Cash',  -- Cash, UPI, Card, Cheque, Bank Transfer
        ReferenceNumber     NVARCHAR(100) NULL,                     -- cheque no, UPI ref, etc.
        Notes               NVARCHAR(500) NULL,
        CreatedAt           DATETIME NOT NULL DEFAULT GETDATE(),
        UpdatedAt           DATETIME NULL,

        CONSTRAINT FK_Collections_Shop
            FOREIGN KEY (ShopId) REFERENCES Shops(ShopId),
        CONSTRAINT FK_Collections_Salesman
            FOREIGN KEY (SalesmanId) REFERENCES Users(UserId),
        CONSTRAINT FK_Collections_Dealer
            FOREIGN KEY (DealerId) REFERENCES Users(UserId),
        CONSTRAINT CK_Collections_Amount_Positive
            CHECK (Amount > 0),
        CONSTRAINT CK_Collections_PaymentMode
            CHECK (PaymentMode IN ('Cash', 'UPI', 'Card', 'Cheque', 'Bank Transfer'))
    );

    -- Indexes for common query patterns
    CREATE INDEX IX_Collections_Shop_Date
        ON Collections (ShopId, CollectionDate DESC);

    CREATE INDEX IX_Collections_Salesman_Date
        ON Collections (SalesmanId, CollectionDate DESC);

    CREATE INDEX IX_Collections_Dealer_Date
        ON Collections (DealerId, CollectionDate DESC);

    CREATE INDEX IX_Collections_CollectionDate
        ON Collections (CollectionDate DESC);
END
GO


-- ============================================================
-- HELPER VIEW: Shop Outstanding Balance
-- Calculates real-time outstanding: OpeningBalance + TotalSales - TotalCollections
-- CREATE VIEW must be the first statement in its own batch, so the old
-- version of this script failed right here.
-- ============================================================
IF OBJECT_ID('dbo.vw_ShopOutstanding', 'V') IS NOT NULL
    DROP VIEW dbo.vw_ShopOutstanding;
GO

CREATE VIEW dbo.vw_ShopOutstanding AS
SELECT
    s.ShopId,
    s.ShopCode,
    s.ShopName,
    s.OwnerName,
    s.Phone,
    s.VillageId,
    s.RouteId,
    s.RouteScheduleId,
    s.OpeningBalance,
    s.CreditLimit,
    s.DealerId,
    ISNULL(Sales.TotalSales, 0) AS TotalSales,
    ISNULL(Coll.TotalCollections, 0) AS TotalCollections,
    (s.OpeningBalance + ISNULL(Sales.TotalSales, 0) - ISNULL(Coll.TotalCollections, 0)) AS OutstandingBalance,
    CASE
        WHEN (s.OpeningBalance + ISNULL(Sales.TotalSales, 0) - ISNULL(Coll.TotalCollections, 0)) > ISNULL(s.CreditLimit, 999999999)
        THEN 1 ELSE 0
    END AS OverCreditLimit
FROM Shops s
OUTER APPLY (
    SELECT SUM(o.GrandTotal) AS TotalSales
    FROM Orders o
    WHERE o.ShopId = s.ShopId
      AND o.Status NOT IN ('Cancelled', 'Returned')
) Sales
OUTER APPLY (
    SELECT SUM(c.Amount) AS TotalCollections
    FROM Collections c
    WHERE c.ShopId = s.ShopId
) Coll
WHERE s.IsActive = 1;
GO
