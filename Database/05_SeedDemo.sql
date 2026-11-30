/* ============================================================================
   BWDMS - Balaji Wafer Dealer Management System
   FILE   : Database\05_SeedDemo.sql
   PURPOSE: Demo data for a fresh database - the three login accounts, the
            catalogue, the villages, routes, shops, inventory, vehicles and
            two weeks of order history the application needs to be usable
            straight after a deploy.

   WHY THIS IS A SEPARATE FILE
   ---------------------------
   01_Schema.sql seeds only the two reference lists the schema itself owns
   (SellingUnits and ProductCategories). Everything else lives here, so the
   schema scripts stay schema-only and this data can be changed or left out
   without touching the schema.

   IMPORTANT
   ---------
   No "USE <database>" statement: the database is attached by file path.
   Run through Database\Deploy-Database.ps1, which applies every *.sql in
   this folder in filename order (00, 01, 02, 03, 04, 05).

   IDEMPOTENT - ALL OR NOTHING
   ---------------------------
   The entire seed runs only when EVERY table it writes to is still empty.
   A database that already contains rows - including the shipped
   App_Data\Database1.mdf - is left completely untouched, so re-running the
   deploy can never duplicate data or collide on the hard-coded primary
   keys below (UserId 1-3, ShopId 1-6, OrderId 1-34, ...). There is
   deliberately no "merge" mode: those ids only make sense as one complete
   set on an empty database.

   Password for every demo account: dealer123 (SHA256, unsalted - see
   BWDMS/Data/PasswordHelper.cs; sign-in authenticates on Email).
   ============================================================================ */

SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Users)
   AND NOT EXISTS (SELECT 1 FROM dbo.Villages)
   AND NOT EXISTS (SELECT 1 FROM dbo.Routes)
   AND NOT EXISTS (SELECT 1 FROM dbo.Shops)
   AND NOT EXISTS (SELECT 1 FROM dbo.Products)
   AND NOT EXISTS (SELECT 1 FROM dbo.ProductVariants)
   AND NOT EXISTS (SELECT 1 FROM dbo.ProductUnitOptions)
   AND NOT EXISTS (SELECT 1 FROM dbo.ProductPrices)
   AND NOT EXISTS (SELECT 1 FROM dbo.Inventory)
   AND NOT EXISTS (SELECT 1 FROM dbo.Vehicles)
   AND NOT EXISTS (SELECT 1 FROM dbo.Orders)
   AND NOT EXISTS (SELECT 1 FROM dbo.OrderDetails)
   AND NOT EXISTS (SELECT 1 FROM dbo.Dispatches)
   AND NOT EXISTS (SELECT 1 FROM dbo.VehicleStock)
BEGIN
    BEGIN TRANSACTION;

    /* --- USERS --------------------------------------------------------------- */
    SET IDENTITY_INSERT dbo.Users ON;
    INSERT INTO dbo.Users (UserId, FullName, Email, Phone, PasswordHash, Role, IsActive, DealerId, CreatedAt)
    VALUES
     (1, 'BWDMS Administrator', 'admin@balaji.com',   '9825000001', 'db25e29349e29639bf62165c221aca31d9cb0ee0f8b5666f5d4b3363346fab23', 'Admin',    1, NULL, '2026-01-05T09:00:00'),
     (2, 'Balaji Wafers Depot',  'dealer@balaji.com',  '9825000002', 'db25e29349e29639bf62165c221aca31d9cb0ee0f8b5666f5d4b3363346fab23', 'Dealer',   1, 2,    '2026-01-05T09:00:00'),
     (3, 'Ramesh Patel',         'salesman@balaji.com','9825000003', 'db25e29349e29639bf62165c221aca31d9cb0ee0f8b5666f5d4b3363346fab23', 'Salesman', 1, 2,    '2026-01-05T09:00:00');
    SET IDENTITY_INSERT dbo.Users OFF;

    /* --- VILLAGES ------------------------------------------------------------ */
    SET IDENTITY_INSERT dbo.Villages ON;
    INSERT INTO dbo.Villages (VillageId, VillageName, Taluka, District, Pincode, IsActive, CreatedAt)
    VALUES
     (1, 'Kadi',      'Kadi',      'Mehsana', '382721', 1, '2026-01-05T09:00:00'),
     (2, 'Kalol',     'Kalol',     'Gandhinagar', '382721', 1, '2026-01-05T09:00:00'),
     (3, 'Mansa',     'Mansa',     'Gandhinagar', '382822', 1, '2026-01-05T09:00:00'),
     (4, 'Vadgam',    'Vadgam',    'Banaskantha', '385435', 1, '2026-01-05T09:00:00'),
     (5, 'Chanasma',  'Chanasma',  'Patan',      '384425', 1, '2026-01-05T09:00:00'),
     (6, 'Sidhpur',   'Sidhpur',   'Patan',      '384151', 1, '2026-01-05T09:00:00');
    SET IDENTITY_INSERT dbo.Villages OFF;

    /* --- ROUTES -------------------------------------------------------------- */
    SET IDENTITY_INSERT dbo.Routes ON;
    INSERT INTO dbo.Routes (RouteId, DealerId, RouteName, RouteCode, RouteType, DayOfWeek, OrderDispatchDays, IsActive, CreatedAt)
    VALUES
     (1, 2, 'Kadi - Kalol Beat', 'R-KAD', 'Beat', 'Monday',      'Monday,Wednesday,Friday',    1, '2026-01-05T09:00:00'),
     (2, 2, 'Mansa - Vadgam Beat','R-MNS','Beat', 'Tuesday',     'Tuesday,Thursday,Saturday',  1, '2026-01-05T09:00:00');
    SET IDENTITY_INSERT dbo.Routes OFF;

    /* --- SHOPS --------------------------------------------------------------- */
    SET IDENTITY_INSERT dbo.Shops ON;
    INSERT INTO dbo.Shops (ShopId, DealerId, ShopCode, ShopName, OwnerName, Phone, Address, VillageId, RouteId, OpeningBalance, IsActive, CreatedAt)
    VALUES
     (1, 2, 'SH-001', 'Shree Ganesh Stores',  'Mahesh Patel', '9879500001', 'Near Bus Stand',        1, 1, 0, 1, '2026-01-06T10:00:00'),
     (2, 2, 'SH-002', 'Balaji Super Market',  'Kishan Shah',  '9879500002', 'Main Bazaar',           2, 1, 0, 1, '2026-01-06T10:00:00'),
     (3, 2, 'SH-003', 'Jai Ambe Kirana',      'Suresh Thakor','9879500003', 'Station Road',          3, 2, 0, 1, '2026-01-06T10:00:00'),
     (4, 2, 'SH-004', 'Krishna General Store','Anil Parmar',  '9879500004', 'Temple Street',         4, 2, 0, 1, '2026-01-06T10:00:00'),
     (5, 2, 'SH-005', 'Shivam Provision Store','Ravi Desai',  '9879500005', 'Market Yard',           5, 1, 0, 1, '2026-01-06T10:00:00'),
     (6, 2, 'SH-006', 'Amul Dairy & Snacks',  'Hemant Joshi', '9879500006', 'Cross Road',            6, 2, 0, 1, '2026-01-06T10:00:00');
    SET IDENTITY_INSERT dbo.Shops OFF;

    /* --- PRODUCTS ------------------------------------------------------------ */
    SET IDENTITY_INSERT dbo.Products ON;
    INSERT INTO dbo.Products (ProductId, CategoryId, ProductCode, ProductName, Description, IsActive, CreatedBy, CreatedAt)
    VALUES
     (1, 1, 'WAF-001', 'Classic Potato Wafers',   'Thin salted potato wafers',        1, 1, '2026-01-07T10:00:00'),
     (2, 1, 'WAF-002', 'Masala Potato Wafers',    'Chilli masala potato wafers',      1, 1, '2026-01-07T10:00:00'),
     (3, 2, 'NAM-001', 'Aloo Bhujia',             'Crunchy aloo bhujia namkeen',      1, 1, '2026-01-07T10:00:00'),
     (4, 2, 'NAM-002', 'Sev Mixture',             'Mixture with sev and pulses',      1, 1, '2026-01-07T10:00:00'),
     (5, 3, 'SEV-001', 'Ratlami Sev',             'Spicy Ratlami sev',                1, 1, '2026-01-07T10:00:00'),
     (6, 4, 'FRY-001', 'Masala Fryums',           'Extruded fryums masala flavour',   1, 1, '2026-01-07T10:00:00');
    SET IDENTITY_INSERT dbo.Products OFF;

    /* --- VARIANTS ------------------------------------------------------------ */
    SET IDENTITY_INSERT dbo.ProductVariants ON;
    INSERT INTO dbo.ProductVariants (ProductVariantId, ProductId, VariantCode, VariantName, PacketWeight, WeightUnit, SortOrder, IsActive, CreatedBy, CreatedAt)
    VALUES
     (1, 1, 'WAF-001-100', 'Classic Wafers 100 g', 100, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (2, 1, 'WAF-001-500', 'Classic Wafers 500 g', 500, 'g', 2, 1, 1, '2026-01-07T10:05:00'),
     (3, 2, 'WAF-002-100', 'Masala Wafers 100 g',  100, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (4, 3, 'NAM-001-200', 'Aloo Bhujia 200 g',    200, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (5, 4, 'NAM-002-200', 'Sev Mixture 200 g',    200, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (6, 5, 'SEV-001-200', 'Ratlami Sev 200 g',    200, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (7, 6, 'FRY-001-100', 'Masala Fryums 100 g',  100, 'g', 1, 1, 1, '2026-01-07T10:05:00'),
     (8, 6, 'FRY-001-400', 'Masala Fryums 400 g',  400, 'g', 2, 1, 1, '2026-01-07T10:05:00');
    SET IDENTITY_INSERT dbo.ProductVariants OFF;

    /* --- UNIT OPTIONS (PKT = UnitId 1) --------------------------------------- */
    SET IDENTITY_INSERT dbo.ProductUnitOptions ON;
    INSERT INTO dbo.ProductUnitOptions (ProductOptionId, ProductVariantId, UnitId, PacketsPerUnit, IsActive, CreatedBy, CreatedAt)
    VALUES
     (1, 1, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (2, 2, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (3, 3, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (4, 4, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (5, 5, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (6, 6, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (7, 7, 1, 1, 1, 1, '2026-01-07T10:10:00'),
     (8, 8, 1, 1, 1, 1, '2026-01-07T10:10:00');
    SET IDENTITY_INSERT dbo.ProductUnitOptions OFF;

    /* --- PRICES  (EffectiveFrom in the past so the stock tile resolves) ------ */
    SET IDENTITY_INSERT dbo.ProductPrices ON;
    INSERT INTO dbo.ProductPrices (PriceId, ProductOptionId, PrintedPrice, DealerPurchasePrice, ShopSellingPrice, EffectiveFrom, IsActive, CreatedBy, CreatedAt)
    VALUES
     (1, 1,  10,  7.50, 10, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (2, 2,  45, 34.00, 45, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (3, 3,  10,  7.50, 10, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (4, 4,  20, 15.00, 20, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (5, 5,  20, 15.00, 20, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (6, 6,  20, 15.00, 20, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (7, 7,  10,  7.50, 10, '2026-01-08', 1, 1, '2026-01-08T10:00:00'),
     (8, 8,  40, 30.00, 40, '2026-01-08', 1, 1, '2026-01-08T10:00:00');
    SET IDENTITY_INSERT dbo.ProductPrices OFF;

    /* --- INVENTORY ----------------------------------------------------------- */
    SET IDENTITY_INSERT dbo.Inventory ON;
    INSERT INTO dbo.Inventory (InventoryId, DealerId, ProductVariantId, QuantityPackets, ReorderLevel, UpdatedBy, UpdatedAt)
    VALUES
     (1, 2, 1, 1850, 250, 1, '2026-11-16T18:00:00'),
     (2, 2, 2,  640, 100, 1, '2026-11-16T18:00:00'),
     (3, 2, 3, 1420, 250, 1, '2026-11-16T18:00:00'),
     (4, 2, 4,  980, 150, 1, '2026-11-16T18:00:00'),
     (5, 2, 5, 1275, 150, 1, '2026-11-16T18:00:00'),
     (6, 2, 6,  530, 150, 1, '2026-11-16T18:00:00'),
     (7, 2, 7, 2100, 300, 1, '2026-11-16T18:00:00'),
     (8, 2, 8,  415, 100, 1, '2026-11-16T18:00:00');
    SET IDENTITY_INSERT dbo.Inventory OFF;

    /* --- VEHICLES ------------------------------------------------------------ */
    SET IDENTITY_INSERT dbo.Vehicles ON;
    INSERT INTO dbo.Vehicles (VehicleId, DealerId, VehicleNumber, VehicleName, VehicleType, IsActive, CreatedBy, CreatedAt)
    VALUES
     (1, 2, 'GJ-18-AT-4471', 'Tata Ace',    'Mini Truck', 1, 1, '2026-01-09T10:00:00'),
     (2, 2, 'GJ-18-BT-9022', 'Mahindra Bolero Pick Up', 'Pick Up', 1, 1, '2026-01-09T10:00:00'),
     (3, 2, 'GJ-18-CT-1180', 'Force Traveller', 'Van', 1, 1, '2026-01-09T10:00:00');
    SET IDENTITY_INSERT dbo.Vehicles OFF;

    /* --- ORDERS : 2 per day across 1-17 Nov 2026 ---------------------------- */
    SET IDENTITY_INSERT dbo.Orders ON;

    ;WITH n AS (
        SELECT number AS k
        FROM master..spt_values
        WHERE type = 'P' AND number BETWEEN 1 AND 34
    ),
    src AS (
        SELECT
            OrderId  = k,
            DayNum   = ((k - 1) % 17) + 1,
            ShopId   = ((k - 1) % 6) + 1
        FROM n
    )
    INSERT INTO dbo.Orders
        (OrderId, DealerId, OrderNumber, ShopId, OrderType, OrderDate,
         SalesmanId, Status, SubTotal, Discount, GrandTotal,
         ClientOrderId, CreatedBy, CreatedAt, OrderSource)
    SELECT
        s.OrderId,
        2,
        'ORD-202611' + RIGHT('00' + CAST(s.DayNum AS varchar(2)), 2)
            + '-' + RIGHT('0000' + CAST(s.OrderId AS varchar(4)), 4),
        s.ShopId,
        'Beat',
        DATEFROMPARTS(2026, 11, s.DayNum),
        3,
        CASE
            WHEN s.DayNum = 17 AND s.OrderId % 2 = 1 THEN 'Pending'
            WHEN s.DayNum = 17                    THEN 'Dispatched'
            WHEN s.OrderId % 11 = 0               THEN 'Cancelled'
            WHEN s.OrderId % 4  = 0               THEN 'Dispatched'
            WHEN s.OrderId % 4  = 1               THEN 'Delivered'
            ELSE 'Pending'
        END,
        sub.GrandTotal,
        0,
        sub.GrandTotal,
        'CLI-' + RIGHT('00000' + CAST(s.OrderId AS varchar(5)), 5),
        1,
        DATEADD(HOUR, 9 + (s.OrderId % 9),
                CAST(DATEFROMPARTS(2026, 11, s.DayNum) AS datetime)),
        CASE WHEN s.OrderId % 3 = 0 THEN 'Telephone'
             WHEN s.OrderId % 3 = 1 THEN 'Beat'
             ELSE 'Counter' END
    FROM src s
    CROSS APPLY (
        SELECT GrandTotal = 450 + ((s.OrderId * 173) % 3600)
    ) sub
    ORDER BY s.OrderId;

    SET IDENTITY_INSERT dbo.Orders OFF;

    /* --- ORDER DETAILS : two lines per order --------------------------------- */
    SET IDENTITY_INSERT dbo.OrderDetails ON;

    ;WITH n AS (
        SELECT number AS k
        FROM master..spt_values
        WHERE type = 'P' AND number BETWEEN 1 AND 34
    ),
    lines AS (
        SELECT OrderId = k, LineSeq = v
        FROM n
        CROSS JOIN (VALUES (1), (2)) t (v)
    ),
    priced AS (
        SELECT
            l.OrderId,
            l.LineSeq,
            ProductVariantId = ((l.OrderId + l.LineSeq - 1) % 8) + 1,
            Quantity         = 12 + ((l.OrderId * 7 + l.LineSeq * 5) % 45),
            UnitPrice        = CASE ((l.OrderId + l.LineSeq - 1) % 8) + 1
                                 WHEN 1 THEN  7.50 WHEN 2 THEN 34.00
                                 WHEN 3 THEN  7.50 WHEN 4 THEN 15.00
                                 WHEN 5 THEN 15.00 WHEN 6 THEN 15.00
                                 WHEN 7 THEN  7.50 ELSE 30.00
                               END
        FROM lines l
    )
    INSERT INTO dbo.OrderDetails
        (OrderDetailId, OrderId, ProductVariantId, UnitId,
         Quantity, QuantityPackets, UnitPrice, LineTotal)
    SELECT
        ROW_NUMBER() OVER (ORDER BY OrderId, LineSeq),
        OrderId,
        ProductVariantId,
        1,                      -- UnitId = PKT
        Quantity,
        Quantity,               -- PacketsPerUnit = 1
        UnitPrice,
        Quantity * UnitPrice
    FROM priced;

    SET IDENTITY_INSERT dbo.OrderDetails OFF;

    /* --- keep GrandTotal honest against the lines ---------------------------- */
    UPDATE o
    SET    SubTotal    = x.Total,
           GrandTotal  = x.Total,
           Discount    = 0
    FROM   dbo.Orders o
    JOIN   (
        SELECT OrderId, Total = SUM(LineTotal)
        FROM   dbo.OrderDetails
        GROUP  BY OrderId
    ) x ON x.OrderId = o.OrderId;

    /* --- DISPATCHES : two running today -------------------------------------- */
    SET IDENTITY_INSERT dbo.Dispatches ON;
    INSERT INTO dbo.Dispatches
        (DispatchId, DealerId, DispatchNumber, DispatchDate, VehicleId,
         SalesmanId, Status, Remarks, CreatedBy, CreatedAt)
    VALUES
     (1, 2, 'DSP-20261117-0001', '2026-11-17', 1, 3, 'Loading',    'Morning load for Kadi beat',   1, '2026-11-17T08:30:00'),
     (2, 2, 'DSP-20261117-0002', '2026-11-17', 2, 3, 'Dispatched', 'Out on Mansa - Vadgam route',  1, '2026-11-17T09:15:00'),
     (3, 2, 'DSP-20261116-0001', '2026-11-16', 1, 3, 'Dispatched', 'Completed yesterday',          1, '2026-11-16T09:00:00');
    SET IDENTITY_INSERT dbo.Dispatches OFF;

    /* --- VEHICLE STOCK : one vehicle returned stock today --------------------- */
    SET IDENTITY_INSERT dbo.VehicleStock ON;
    INSERT INTO dbo.VehicleStock
        (VehicleStockId, DealerId, VehicleId, StockDate, ProductVariantId,
         LoadedPackets, SoldPackets, ReturnedPackets, DamagedPackets,
         ActualClosingPackets, SalesmanId, IsReconciled, CreatedBy, CreatedAt)
    VALUES
     (1, 2, 3, '2026-11-17', 1, 200, 150, 45, 5, 45, 3, 0, 1, '2026-11-17T17:00:00'),
     (2, 2, 1, '2026-11-16', 4, 160, 120, 35, 5, 35, 3, 1, 1, '2026-11-16T17:00:00');
    SET IDENTITY_INSERT dbo.VehicleStock OFF;

    COMMIT TRANSACTION;
    PRINT '05_SeedDemo: demo data seeded.';
END
ELSE
    PRINT '05_SeedDemo: database already contains data - demo seed skipped.';

/* --- verify --------------------------------------------------------------- */
SELECT 'Users'       t, COUNT(*) n FROM dbo.Users
UNION ALL SELECT 'Villages',     COUNT(*) FROM dbo.Villages
UNION ALL SELECT 'Routes',       COUNT(*) FROM dbo.Routes
UNION ALL SELECT 'Shops',        COUNT(*) FROM dbo.Shops
UNION ALL SELECT 'Products',     COUNT(*) FROM dbo.Products
UNION ALL SELECT 'Variants',     COUNT(*) FROM dbo.ProductVariants
UNION ALL SELECT 'Inventory',    COUNT(*) FROM dbo.Inventory
UNION ALL SELECT 'Orders',       COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderDetails', COUNT(*) FROM dbo.OrderDetails
UNION ALL SELECT 'Vehicles',     COUNT(*) FROM dbo.Vehicles
UNION ALL SELECT 'Dispatches',   COUNT(*) FROM dbo.Dispatches;

SELECT Status, COUNT(*) c FROM dbo.Orders GROUP BY Status;
SELECT MIN(OrderDate) mn, MAX(OrderDate) mx FROM dbo.Orders;
