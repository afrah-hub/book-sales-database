IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'BookStoreDB')
BEGIN
    CREATE DATABASE BookStoreDB;
END
GO

USE BookStoreDB;
GO

IF OBJECT_ID('Sales', 'U') IS NOT NULL
    DROP TABLE Sales;

IF OBJECT_ID('Books', 'U') IS NOT NULL
    DROP TABLE Books;
GO

IF OBJECT_ID('GetTotalSalesByBook', 'P') IS NOT NULL
    DROP PROCEDURE GetTotalSalesByBook;
GO

IF OBJECT_ID('dbo.GetAverageSaleAmount', 'FN') IS NOT NULL
    DROP FUNCTION dbo.GetAverageSaleAmount;
GO

CREATE TABLE Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(100),
    Price DECIMAL(10,2)
);

CREATE TABLE Sales (
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    BookID INT NOT NULL,
    SaleDate DATE NOT NULL,
    SaleAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Sales_Books
        FOREIGN KEY (BookID) REFERENCES Books(BookID)
);
GO

INSERT INTO Books (Title, Author, Price)
VALUES
('SQL Basics', 'John Smith', 500),
('Advanced SQL', 'Alice Brown', 650),
('Database Design', 'Mark Lee', 700);

INSERT INTO Sales (BookID, SaleDate, SaleAmount)
VALUES
(1, '2024-01-10', 500),
(1, '2024-02-15', 500),
(2, '2024-03-05', 650),
(2, '2025-01-20', 650),
(3, '2025-02-11', 700),
(3, '2025-03-18', 700);
GO

SELECT 
    b.Title,
    SUM(s.SaleAmount) AS TotalSales
FROM Books b
JOIN Sales s ON b.BookID = s.BookID
GROUP BY b.Title;


SELECT
    b.Title,
    YEAR(s.SaleDate) AS SalesYear,
    SUM(s.SaleAmount) AS TotalSales
FROM Books b
JOIN Sales s ON b.BookID = s.BookID
GROUP BY b.Title, YEAR(s.SaleDate)
ORDER BY b.Title, SalesYear;

SELECT
    b.Title,
    SUM(s.SaleAmount) AS TotalSales
FROM Books b
JOIN Sales s ON b.BookID = s.BookID
GROUP BY b.Title
HAVING SUM(s.SaleAmount) > 1000;
GO

CREATE PROCEDURE GetTotalSalesByBook
    @BookTitle VARCHAR(100)
AS
BEGIN
    SELECT
        b.Title,
        SUM(s.SaleAmount) AS TotalSales
    FROM Books b
    JOIN Sales s ON b.BookID = s.BookID
    WHERE b.Title = @BookTitle
    GROUP BY b.Title;
END;
GO

EXEC GetTotalSalesByBook 'SQL Basics';
GO

CREATE FUNCTION dbo.GetAverageSaleAmount()
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @AvgSale DECIMAL(10,2);

    SELECT @AvgSale = AVG(SaleAmount)
    FROM Sales;

    RETURN @AvgSale;
END;
GO

SELECT dbo.GetAverageSaleAmount() AS AverageSaleAmount;
GO
