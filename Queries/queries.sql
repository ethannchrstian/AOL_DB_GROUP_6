-- Query 1: Insert New Product
INSERT INTO ItemStock(StockCode, StoreID, Description, Price, StockCount) VALUES
('I999999', 'S000001', 'Diamond Pickaxe', 6767, 10);

-- Query 2: Customer Order (Use Existing Customer C000002)
INSERT INTO Invoice(InvoiceID, CustomerID, InvoiceDate) VALUES
('O999999', 'C000002', NOW());

-- Item 1: The New Product
INSERT INTO TransactionDetail(InvoiceID, StockCode, Quantity) VALUES
('O999999', 'I999999', 2);

UPDATE ItemStock
SET StockCount = StockCount - 2
WHERE StockCode = 'I999999';

-- Item 2: An Existing Product
INSERT INTO TransactionDetail(InvoiceID, StockCode, Quantity) VALUES
('O999999', 'I000001', 5);

UPDATE ItemStock
SET StockCount = StockCount - 5
WHERE StockCode = 'I000001';

-- Query 3: Customer Return (Returning 1 Diamond Pickaxe)
INSERT INTO Invoice(InvoiceID, CustomerID, InvoiceDate) VALUES
('O999998', 'C000002', NOW());

INSERT INTO TransactionDetail(InvoiceID, StockCode, Quantity) VALUES
('O999998', 'I999999', -1);

UPDATE ItemStock
SET StockCount = StockCount + 1
WHERE StockCode = 'I999999';

-- Query 4: Analytical Report (Query to find the top 10 customers by the total money spent)
SELECT mc.CustomerName, SUM(Quantity * it.Price) AS AmountSpent
FROM MsCustomer mc
JOIN Invoice iv ON mc.CustomerID = iv.CustomerID
JOIN TransactionDetail td ON iv.InvoiceID = td.InvoiceID
JOIN ItemStock it ON td.StockCode = it.StockCode
WHERE td.deleted_at IS NULL
GROUP BY mc.CustomerID
ORDER BY AmountSpent DESC
LIMIT 10;
*/

-- Query 5: Analytical Report (Identify month with the highest total sales revenue in the year 2011)
SELECT 
    DATE_FORMAT(i.InvoiceDate, '%Y-%m') AS YearMonth,
    SUM(td.Quantity * s.Price) AS TotalRevenue
FROM Invoice i
JOIN TransactionDetail td ON i.InvoiceID = td.InvoiceID
JOIN ItemStock s ON td.StockCode = s.StockCode
WHERE YEAR(i.InvoiceDate) = 2011
GROUP BY YEAR(i.InvoiceDate), MONTH(i.InvoiceDate)
ORDER BY TotalRevenue DESC
LIMIT 1;