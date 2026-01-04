DELIMITER //
-- 1. Triggers
-- Trigger A: Handling New Sales (this will automatically handle all the invoices with negative quantities as returns)
CREATE TRIGGER TR_ReduceStock
AFTER INSERT ON TransactionDetail
FOR EACH ROW
BEGIN
    UPDATE ItemStock
    SET StockCount = StockCount - NEW.Quantity
    WHERE StockCode = NEW.StockCode;
END//

-- Trigger B: Handle Returns
-- Check when a transaction is soft deleted, automatically increase stock
CREATE TRIGGER TR_RestockOnReturn
AFTER UPDATE ON TransactionDetail
FOR EACH ROW
BEGIN
    -- Check if the record is actually being soft deleted (was NULL, now has a date)
    IF OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL THEN
        UPDATE ItemStock
        SET StockCount = StockCount + NEW.Quantity
        WHERE StockCode = NEW.StockCode;
    END IF;
END//


-- 2.Procedures:
CREATE PROCEDURE GetCustomerInvoiceHistory(IN targetCustomerID CHAR(7))
BEGIN
    SELECT 
        i.InvoiceID,
        i.InvoiceDate,
        -- Calculate total value for each invoice (price * quantity)
        SUM(td.Quantity * s.Price) AS TotalInvoiceValue
    FROM Invoice i
    JOIN TransactionDetail td ON i.InvoiceID = td.InvoiceID
    JOIN ItemStock s ON td.StockCode = s.StockCode
    WHERE i.CustomerID = targetCustomerID
    -- Dont cuont returned items in the total
      AND td.deleted_at IS NULL 
    GROUP BY i.InvoiceID, i.InvoiceDate
    ORDER BY i.InvoiceDate DESC;
END//