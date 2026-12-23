-- 仅在空表执行一次。从项目根目录启动 mysql 客户端。
USE ecommerce_analysis;

LOAD DATA LOCAL INFILE 'transactions.csv'
INTO TABLE production_transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(InvoiceNo, StockCode, Description, Quantity, InvoiceDate, UnitPrice,
 @customer, Country, HasCustomerID, IsCancelled, TransactionType,
 TotalAmount, YearMonth, Weekday, Hour, @weekend)
SET CustomerID = NULLIF(@customer, ''),
    IsWeekend = TRIM(TRAILING '\r' FROM @weekend);

SHOW COUNT(*) WARNINGS;
SELECT COUNT(*) AS 导入行数 FROM production_transactions;
