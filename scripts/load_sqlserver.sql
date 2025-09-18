USE master;
GO

IF DB_ID('VentasDB') IS NOT NULL
BEGIN
    ALTER DATABASE VentasDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE VentasDB;
END
GO

CREATE DATABASE VentasDB;
GO

USE VentasDB;
GO

-- Tabla staging (todo texto)
IF OBJECT_ID('dbo.Ventas_staging', 'U') IS NOT NULL
    DROP TABLE dbo.Ventas_staging;
GO

CREATE TABLE dbo.Ventas_staging (
    RowID NVARCHAR(50),
    OrderID NVARCHAR(50),
    OrderDate NVARCHAR(50),
    ShipDate NVARCHAR(50),
    ShipMode NVARCHAR(50),
    CustomerID NVARCHAR(50),
    CustomerName NVARCHAR(200),
    Segment NVARCHAR(50),
    Country NVARCHAR(50),
    City NVARCHAR(100),
    State NVARCHAR(100),
    PostalCode NVARCHAR(50),
    Region NVARCHAR(50),
    ProductID NVARCHAR(50),
    Category NVARCHAR(50),
    SubCategory NVARCHAR(50),
    ProductName NVARCHAR(500),
    Sales NVARCHAR(50),
    Quantity NVARCHAR(50),
    Discount NVARCHAR(50),
    Profit NVARCHAR(50)
);
GO

-- Bulk insert a staging
BULK INSERT dbo.Ventas_staging
FROM 'C:\Users\Alexander Casanova M\Documents\Alexander Casanova Educacion\Proyectos\ProyectoSemana1Ventas\data\raw\dataStore_Quotes.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = '",',
    ROWTERMINATOR = '0x0d0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO

IF OBJECT_ID('dbo.Ventas', 'U') IS NOT NULL
    DROP TABLE dbo.Ventas;
GO

CREATE TABLE dbo.Ventas (
    RowID INT,
    OrderID NVARCHAR(50),
    OrderDate DATE,
    ShipDate DATE,
    ShipMode NVARCHAR(50),
    CustomerID NVARCHAR(50),
    CustomerName NVARCHAR(200),
    Segment NVARCHAR(50),
    Country NVARCHAR(50),
    City NVARCHAR(100),
    State NVARCHAR(100),
    PostalCode NVARCHAR(20),
    Region NVARCHAR(50),
    ProductID NVARCHAR(50),
    Category NVARCHAR(50),
    SubCategory NVARCHAR(50),
    ProductName NVARCHAR(500),
    Sales DECIMAL(18,2),
    Quantity INT,
    Discount DECIMAL(5,2),
    Profit DECIMAL(18,2)
);
GO
INSERT INTO dbo.Ventas (
    RowID, OrderID, OrderDate, ShipDate, ShipMode, CustomerID, CustomerName,
    Segment, Country, City, State, PostalCode, Region, ProductID,
    Category, SubCategory, ProductName, Sales, Quantity, Discount, Profit
)
SELECT
    TRY_CAST(REPLACE(RowID, '"', '') AS INT),
    REPLACE(OrderID, '"', ''),
    TRY_CAST(REPLACE(OrderDate, '"', '') AS DATE),
    TRY_CAST(REPLACE(ShipDate, '"', '') AS DATE),
    REPLACE(ShipMode, '"', ''),
    REPLACE(CustomerID, '"', ''),
    REPLACE(CustomerName, '"', ''),
    REPLACE(Segment, '"', ''),
    REPLACE(Country, '"', ''),
    REPLACE(City, '"', ''),
    REPLACE(State, '"', ''),
    REPLACE(PostalCode, '"', ''),
    REPLACE(Region, '"', ''),
    REPLACE(ProductID, '"', ''),
    REPLACE(Category, '"', ''),
    REPLACE(SubCategory, '"', ''),
    REPLACE(ProductName, '"', ''),
    TRY_CAST(REPLACE(Sales, '"', '') AS DECIMAL(18,2)),
    TRY_CAST(REPLACE(Quantity, '"', '') AS INT),
    TRY_CAST(REPLACE(Discount, '"', '') AS DECIMAL(5,2)),
    TRY_CAST(REPLACE(Profit, '"', '') AS DECIMAL(18,2))
FROM dbo.Ventas_staging;

