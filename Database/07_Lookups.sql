/* ============================================================================
   BWDMS - Application lookup values
   ----------------------------------------------------------------------------
   Every dropdown / checkbox option list in the app is defined here instead of
   being hard-coded in .aspx markup or .cs code. To change an option, edit a
   row here (or use the admin UI later) - no rebuild needed.

   Categories are deliberately fine-grained: the same domain sometimes shows
   different subsets (e.g. "All Statuses" on a list page vs no "All" on a
   create page), so each distinct list has its own Category.

   NO "USE <database>" statement - Deploy-Database.ps1 targets the verified
   database directly. Idempotent: re-running adds nothing.
   ============================================================================ */

IF OBJECT_ID('dbo.AppLookups', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.AppLookups
    (
        LookupId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AppLookups PRIMARY KEY,
        Category   NVARCHAR(100)     NOT NULL,
        Code       NVARCHAR(100)     NOT NULL,   -- stored in the DB column / posted value
        Label      NVARCHAR(200)     NOT NULL,   -- shown to the user
        SortOrder  INT               NOT NULL CONSTRAINT DF_AppLookups_SortOrder DEFAULT (0),
        IsActive   BIT               NOT NULL CONSTRAINT DF_AppLookups_IsActive DEFAULT (1),
        CONSTRAINT UQ_AppLookups_Category_Code UNIQUE (Category, Code)
    );
END
GO


/* ---- Seed values. INSERT only missing (Category, Code) pairs. ------------- */
IF OBJECT_ID('tempdb..#Seed') IS NOT NULL DROP TABLE #Seed;
GO

CREATE TABLE #Seed
(
    Category  NVARCHAR(100) NOT NULL,
    Code      NVARCHAR(100) NOT NULL,
    Label     NVARCHAR(200) NOT NULL,
    SortOrder INT           NOT NULL
);
GO

-- Active / Inactive (1 / 0)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'ActiveStatus', N'1', N'Active',   1),
 (N'ActiveStatus', N'0', N'Inactive', 2),
 (N'StatusFilter', N'',  N'All Statuses', 0),
 (N'StatusFilter', N'1', N'Active',   1),
 (N'StatusFilter', N'0', N'Inactive', 2);

-- Order status: list filters, create form, full list, dispatch filter
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'OrderStatus',      N'',          N'All Statuses', 0),
 (N'OrderStatus',      N'Pending',   N'Pending',      1),
 (N'OrderStatus',      N'Confirmed', N'Confirmed',    2),
 (N'OrderStatus',      N'Dispatched',N'Dispatched',   3),
 (N'OrderStatus',      N'Cancelled', N'Cancelled',    4),
 (N'OrderStatusCreate',N'Pending',   N'Pending',      1),
 (N'OrderStatusCreate',N'Confirmed', N'Confirmed',    2),
 (N'OrderStatusCreate',N'Dispatched',N'Dispatched',   3),
 (N'OrderStatusCreate',N'Cancelled', N'Cancelled',    4),
 (N'OrderStatusFull',  N'',          N'All',          0),
 (N'OrderStatusFull',  N'Pending',   N'Pending',      1),
 (N'OrderStatusFull',  N'Confirmed', N'Confirmed',    2),
 (N'OrderStatusFull',  N'Dispatched',N'Dispatched',   3),
 (N'OrderStatusFull',  N'Delivered', N'Delivered',    4),
 (N'OrderStatusFull',  N'Cancelled', N'Cancelled',    5),
 (N'DispatchStatus',   N'',          N'All Statuses', 0),
 (N'DispatchStatus',   N'Dispatched',N'Dispatched',   1),
 (N'DispatchStatus',   N'Cancelled', N'Cancelled',    2);

-- Company receipt / return document status (CK_CompanyStockReceipts_Status)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'DocStatus',       N'',        N'All Statuses', 0),
 (N'DocStatus',       N'Draft',   N'Draft',        1),
 (N'DocStatus',       N'Posted',  N'Posted',       2),
 (N'ReturnDocStatus', N'',        N'All Statuses', 0),
 (N'ReturnDocStatus', N'Posted',  N'Posted',       1),
 (N'ReturnDocStatus', N'Draft',   N'Draft',        2);

-- Approval status (numeric values stored in DB)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'ApprovalStatus',     N'0', N'Pending',  1),
 (N'ApprovalStatus',     N'1', N'Approved', 2),
 (N'ApprovalFilter',     N'',  N'All',      0),
 (N'ApprovalFilter',     N'1', N'Approved', 1),
 (N'ApprovalFilter',     N'0', N'Pending',  2);

-- Misc domains
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'ReturnCondition', N'Good',    N'Good',    1),
 (N'ReturnCondition', N'Damaged', N'Damaged', 2),
 (N'StockFilter',     N'',        N'All Stock',          0),
 (N'StockFilter',     N'low',     N'Low / Out of Stock', 1),
 (N'StockFilter',     N'out',     N'Out of Stock',       2),
 (N'StockFilter',     N'ok',      N'In Stock',           3),
 (N'ShopVisitStatus', N'',        N'All',     0),
 (N'ShopVisitStatus', N'Visited', N'Visited', 1),
 (N'ShopVisitStatus', N'Pending', N'Pending', 2),
 (N'CollectionFilter',N'all',           N'All Shops',       1),
 (N'CollectionFilter',N'outstanding',   N'Has Outstanding', 2),
 (N'CollectionFilter',N'collectedtoday',N'Collected Today', 3);

-- Payment modes (CK_Collections_PaymentMode)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'PaymentMode', N'Cash',          N'Cash',          1),
 (N'PaymentMode', N'UPI',           N'UPI',           2),
 (N'PaymentMode', N'Card',          N'Card',          3),
 (N'PaymentMode', N'Cheque',        N'Cheque',        4),
 (N'PaymentMode', N'Bank Transfer', N'Bank Transfer', 5);

-- Order type / source / route type / weight unit
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'OrderType', N'Standard',     N'Standard',     1),
 (N'OrderType', N'Order Taking', N'Order Taking', 2),
 (N'OrderSource',     N'Counter',   N'Counter',   1),
 (N'OrderSource',     N'Beat',      N'Beat',      2),
 (N'OrderSource',     N'Telephone', N'Telephone', 3),
 (N'OrderSourceFilter',N'',         N'All Sources',0),
 (N'OrderSourceFilter',N'Beat',     N'Beat',      1),
 (N'OrderSourceFilter',N'Telephone',N'Telephone', 2),
 (N'OrderSourceFilter',N'Counter',  N'Counter',   3),
 (N'RouteType', N'',            N'-- Select Type --', 0),
 (N'RouteType', N'Order Taking',N'Order Taking', 1),
 (N'RouteType', N'Ready Stock', N'Ready Stock',  2),
 (N'WeightUnit', N'g',  N'g',  1),
 (N'WeightUnit', N'kg', N'kg', 2),
 (N'WeightUnit', N'ml', N'ml', 3),
 (N'WeightUnit', N'L',  N'L',  4);

-- Roles (CK_Users_Role)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'Role',      N'Admin',    N'Admin',    1),
 (N'Role',      N'Dealer',   N'Dealer',   2),
 (N'Role',      N'Salesman', N'Salesman', 3),
 (N'RoleFilter',N'',         N'All Roles',0),
 (N'RoleFilter',N'Admin',    N'Admin',    1),
 (N'RoleFilter',N'Dealer',   N'Dealer',   2),
 (N'RoleFilter',N'Salesman', N'Salesman', 3),
 (N'RoleSalesman', N'Salesman', N'Salesman', 1);

-- Weekdays (CK_RouteSchedules_DayOfWeek)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'Weekday', N'Monday',    N'Monday',    1),
 (N'Weekday', N'Tuesday',   N'Tuesday',   2),
 (N'Weekday', N'Wednesday', N'Wednesday', 3),
 (N'Weekday', N'Thursday',  N'Thursday',  4),
 (N'Weekday', N'Friday',    N'Friday',    5),
 (N'Weekday', N'Saturday',  N'Saturday',  6),
 (N'Weekday', N'Sunday',    N'Sunday',    7);

-- Report types (one category per page, because each page supports different reports)
INSERT #Seed (Category, Code, Label, SortOrder) VALUES
 (N'AdminReportType', N'users',       N'Users by Role',         1),
 (N'AdminReportType', N'orders',      N'Orders by Status',      2),
 (N'AdminReportType', N'products',    N'Products by Category',  3),
 (N'AdminReportType', N'shops',       N'Shops by Dealer',       4),
 (N'AdminReportType', N'stock',       N'Stock Value by Dealer', 5),
 (N'AdminReportType', N'ordersource', N'Orders by Source',      6),
 (N'AdminReportType', N'returns',     N'Returns',               7),
 (N'AdminReportType', N'receipts',    N'Company Receipts',      8),
 (N'DealerReportType', N'stock',           N'Stock Summary',        1),
 (N'DealerReportType', N'low',             N'Low Stock',            2),
 (N'DealerReportType', N'orderstatus',     N'Orders by Status',     3),
 (N'DealerReportType', N'shop',            N'Sales by Shop',        4),
 (N'DealerReportType', N'movement',        N'Stock Movement',       5),
 (N'DealerReportType', N'orderdate',       N'Orders by Date',       6),
 (N'DealerReportType', N'salesproduct',    N'Sales by Product',     7),
 (N'DealerReportType', N'salesbysalesman', N'Sales by Salesman',    8),
 (N'DealerReportType', N'salesbyroute',    N'Sales by Route / Village', 9),
 (N'DealerReportType', N'ordersource',     N'Orders by Source',     10),
 (N'DealerReportType', N'receipts',        N'Company Receipts',     11),
 (N'DealerReportType', N'recon',           N'Vehicle Reconciliation',12),
 (N'DealerReportType', N'returns',         N'Returns &amp; Damaged',13),
 (N'SalesmanReportType', N'orderstatus', N'Orders by Status', 1),
 (N'SalesmanReportType', N'orderday',    N'Orders by Day',    2),
 (N'SalesmanReportType', N'shops',       N'Shops by Village', 3),
 (N'SalesmanReportType', N'stock',       N'Stock Loaded',     4);
GO

INSERT INTO dbo.AppLookups (Category, Code, Label, SortOrder)
SELECT s.Category, s.Code, s.Label, s.SortOrder
FROM #Seed s
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.AppLookups l
    WHERE l.Category = s.Category AND l.Code = s.Code
);
GO

DROP TABLE #Seed;
GO
