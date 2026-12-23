USE ecommerce_analysis;

-- 修改交易金额字段精度
ALTER TABLE production_transactions
MODIFY COLUMN TotalAmount DECIMAL(17,4) NOT NULL;

update production_transactions
set TotalAmount=Quantity *UnitPrice
where TotalAmount <>Quantity *UnitPrice;

-- 1. 数据完整性校验
SELECT
    COUNT(*) AS 总记录数,
    COUNT(DISTINCT InvoiceNo) AS 发票数量,
    COUNT(DISTINCT StockCode) AS 商品数量,
    COUNT(DISTINCT CustomerID) AS 客户数量,
    COUNT(DISTINCT Country) AS 国家数量,
    COUNT(*) - COUNT(CustomerID) AS 客户编号缺失数量,
    MIN(InvoiceDate) AS 最早交易时间,
    MAX(InvoiceDate) AS 最晚交易时间
FROM production_transactions;
-- 2. 业务逻辑一致性校验
SELECT
    SUM(Quantity = 0) AS 数量异常,
    SUM(UnitPrice <= 0) AS 单价异常,
    SUM(TotalAmount = 0) AS 金额异常,

    SUM(HasCustomerID <> (CustomerID IS NOT NULL))
        AS 客户标识异常,

    SUM(IsCancelled <> (InvoiceNo LIKE 'C%'))
        AS 取消标识异常,

    SUM(YearMonth <> DATE_FORMAT(InvoiceDate, '%Y-%m'))
        AS 年月异常,

    SUM(Weekday <> WEEKDAY(InvoiceDate))
        AS 星期异常,

    SUM(Hour <> HOUR(InvoiceDate))
        AS 小时异常,

    SUM(IsWeekend <> (WEEKDAY(InvoiceDate) >= 5))
        AS 周末标识异常

FROM production_transactions;

-- 3. 交易金额准确性校验
SELECT
    COUNT(*) AS 总记录数,
    SUM(Quantity > 0) AS 正向交易记录数,
    SUM(Quantity < 0) AS 负向交易记录数,

    SUM(CASE
        WHEN TotalAmount > 0 THEN TotalAmount
        ELSE 0
    END) AS 正向销售额,

    SUM(CASE
        WHEN TotalAmount < 0 THEN TotalAmount
        ELSE 0
    END) AS 负向交易金额,

    SUM(TotalAmount) AS 净销售额,

    SUM(TotalAmount <> ROUND(Quantity * UnitPrice, 4))
        AS 金额计算异常数

FROM production_transactions;



select *
from production_transactions
where TotalAmount =0;
