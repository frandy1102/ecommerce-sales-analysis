use ecommerce_analysis;

create table production_transactions(
	id int primary key auto_increment,
	InvoiceNo VARCHAR(20) not null,
	StockCode VARCHAR(30) NOT NULL,
    Description VARCHAR(255) NOT NULL,
    Quantity INT NOT NULL,
    InvoiceDate DATETIME NOT NULL,
    UnitPrice DECIMAL(12,4) NOT NULL,
    CustomerID INT NULL,
    Country VARCHAR(100) NOT NULL,
        -- 数据清洗阶段创建的衍生字段
    HasCustomerID BOOLEAN NOT NULL,
    IsCancelled BOOLEAN NOT NULL,
    TransactionType VARCHAR(30) NOT NULL,
    TotalAmount DECIMAL(15,2) NOT NULL,
    YearMonth CHAR(7) NOT NULL,
    Weekday TINYINT NOT null ,
    Hour TINYINT NOT null ,
    IsWeekend BOOLEAN NOT NULL,
     CHECK (Quantity <> 0),
    CHECK (UnitPrice > 0),
    CHECK (Weekday BETWEEN 0 AND 6),
    CHECK (Hour BETWEEN 0 AND 23)
);

DESC production_transactions;
SHOW CREATE TABLE production_transactions;

SELECT COUNT(*) FROM production_transactions;
DESC production_transactions;
