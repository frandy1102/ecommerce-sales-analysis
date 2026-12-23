USE ecommerce_analysis;

-- 1. 整体经营概况
SELECT
    ROUND(SUM(
        CASE WHEN Quantity > 0
        THEN TotalAmount ELSE 0 END
    ), 2) AS 正向销售额,

    ROUND(ABS(SUM(
        CASE WHEN Quantity < 0
        THEN TotalAmount ELSE 0 END
    )), 2) AS 取消金额,

    ROUND(SUM(TotalAmount), 2) AS 净销售额,

    COUNT(DISTINCT CASE
        WHEN Quantity > 0 THEN InvoiceNo
    END) AS 订单量,

    COUNT(DISTINCT CASE
        WHEN Quantity > 0 THEN CustomerID
    END) AS 购买客户数,

    SUM(CASE
        WHEN Quantity > 0 THEN Quantity
        ELSE 0
    END) AS 销售件数,

    ROUND(
        SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END)
        /
        NULLIF(COUNT(DISTINCT CASE
            WHEN Quantity > 0 THEN InvoiceNo
        END), 0)
    , 2) AS 平均订单金额,

    ROUND(
        ABS(SUM(CASE WHEN Quantity < 0
            THEN TotalAmount ELSE 0 END))
        /
        NULLIF(SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END), 0)
        * 100
    , 2) AS 取消金额占比百分比

FROM production_transactions
WHERE InvoiceDate >= '2010-12-01'
AND InvoiceDate < '2011-12-01';

select sum(TotalAmount) as 正向销售额 from v_sales_transactions WHERE InvoiceDate >= '2010-12-01'
AND InvoiceDate < '2011-12-01';

-- 2. 月度经营趋势分析
SELECT
    YearMonth AS 月份,
    sum(case when Quantity>0 then TotalAmount end) as 正向销售额,
    ABS(SUM(CASE WHEN Quantity < 0
        THEN TotalAmount ELSE 0 END)) AS 取消金额,
    SUM(TotalAmount) AS 净销售额,
    COUNT(DISTINCT CASE WHEN Quantity > 0
        THEN InvoiceNo END) AS 订单量,
    COUNT(DISTINCT CASE WHEN Quantity > 0
        THEN CustomerID END) AS 购买客户数,
    SUM(CASE WHEN Quantity > 0
        THEN Quantity ELSE 0 END) AS 销售件数,
    SUM(CASE WHEN Quantity > 0
        THEN TotalAmount ELSE 0 END)
    / NULLIF(COUNT(DISTINCT CASE WHEN Quantity > 0
        THEN InvoiceNo END), 0) AS 平均订单金额,
    ABS(SUM(CASE WHEN Quantity < 0
        THEN TotalAmount ELSE 0 END))
    / NULLIF(SUM(CASE WHEN Quantity > 0
        THEN TotalAmount ELSE 0 END), 0)
    * 100 AS 取消金额占比百分比
FROM production_transactions
WHERE InvoiceDate >= '2010-12-01'
AND InvoiceDate < '2011-12-01'
GROUP BY YearMonth
ORDER BY YearMonth ASC;



-- 3. 月度环比增长分析
WITH monthly_data AS (
    SELECT
        YearMonth,
        SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END) AS GrossSales,
        SUM(TotalAmount) AS NetSales,
        COUNT(DISTINCT CASE WHEN Quantity > 0
            THEN InvoiceNo END) AS OrderCount,
        SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END)
        / NULLIF(COUNT(DISTINCT CASE WHEN Quantity > 0
            THEN InvoiceNo END), 0) AS AOV
    FROM production_transactions
    WHERE InvoiceDate >= '2010-12-01'
    AND InvoiceDate < '2011-12-01'
    GROUP BY YearMonth
),
monthly_lag AS (
    SELECT
        *,
        LAG(GrossSales) OVER (ORDER BY YearMonth) AS PrevGrossSales,
        LAG(NetSales) OVER (ORDER BY YearMonth) AS PrevNetSales,
        LAG(OrderCount) OVER (ORDER BY YearMonth) AS PrevOrderCount,
        LAG(AOV) OVER (ORDER BY YearMonth) AS PrevAOV
    FROM monthly_data
)
SELECT
    YearMonth AS 月份,
    NetSales AS 净销售额,
    OrderCount AS 订单量,
    AOV AS 平均订单金额,
    ROUND((GrossSales - PrevGrossSales)
        / NULLIF(PrevGrossSales, 0) * 100, 2) AS 正向销售额环比,
    ROUND((NetSales - PrevNetSales)
        / NULLIF(PrevNetSales, 0) * 100, 2) AS 净销售额环比,
    ROUND((OrderCount - PrevOrderCount)
        / NULLIF(PrevOrderCount, 0) * 100, 2) AS 订单量环比,
    ROUND((AOV - PrevAOV)
        / NULLIF(PrevAOV, 0) * 100, 2) AS 平均订单金额环比
FROM monthly_lag
ORDER BY YearMonth;

-- 3. 月度环比增长分析
-- with monthly_data as(
-- 	select YearMonth,
-- 	sum(case when Quantity>0 then TotalAmount end) as GrossSales,
-- 	sum(TotalAmount) as NetSales,
-- 	COUNT(distinct case when Quantity>0 then InvoiceNo end) as OrderCount,
-- 	sum(case when Quantity>0 then TotalAmount end) /nullif(COUNT(distinct case when Quantity>0 then InvoiceNo end),0) as AOV
-- 	from production_transactions
-- 	WHERE InvoiceDate >= '2010-12-01'
--     AND InvoiceDate < '2011-12-01'
--     GROUP BY YearMonth
-- 	),
-- monthly_lag as (
-- 	select
-- 	*,
-- 	lag(GrossSales) over (order by YearMonth) as PrevGrossSales,
-- 	lag(NetSales) over (order by YearMonth) as PervNetSales,
-- 	lag(OrderCount) over (order by YearMonth) as PervOrderCount,
-- 	lag(AOV) over (order by YearMonth) as PrevAOV
-- 	from monthly_data
-- )
-- 	select
-- 	YearMonth,
-- 	GrossSales,
-- 	NetSales,
-- 	OrderCount,
-- 	Aov,
-- 	round((GrossSales-PrevGrossSales)/nullif(PrevGrossSales,0)*100,2),
-- 	ROUND((NetSales - PervNetSales)
--         / NULLIF(PervNetSales, 0) * 100, 2) ,
--     ROUND((OrderCount - PervOrderCount)
--         / NULLIF(PervOrderCount, 0) * 100, 2) ,
--     ROUND((AOV - PrevAOV)
--         / NULLIF(PrevAOV, 0) * 100, 2)
-- 	from monthly_lag
-- 	order by YearMonth;


-- 4. 月度净销售额增长归因分析

WITH monthly_data AS (
    SELECT
        YearMonth,
        SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END) AS GrossSales,
        SUM(TotalAmount) AS NetSales,
        COUNT(DISTINCT CASE WHEN Quantity > 0
            THEN InvoiceNo END) AS OrderCount,
        SUM(CASE WHEN Quantity > 0
            THEN TotalAmount ELSE 0 END)
        / NULLIF(COUNT(DISTINCT CASE WHEN Quantity > 0
            THEN InvoiceNo END), 0) AS AOV,
        ABS(SUM(CASE WHEN Quantity < 0
            THEN TotalAmount ELSE 0 END)) AS CancelAmount
    FROM production_transactions
    WHERE InvoiceDate >= '2010-12-01'
    AND InvoiceDate < '2011-12-01'
    GROUP BY YearMonth
),
monthly_lag AS (
    SELECT
        *,
        LAG(NetSales) OVER (ORDER BY YearMonth) AS PrevNetSales,
        LAG(OrderCount) OVER (ORDER BY YearMonth) AS PrevOrderCount,
        LAG(AOV) OVER (ORDER BY YearMonth) AS PrevAOV,
        LAG(CancelAmount) OVER (ORDER BY YearMonth) AS PrevCancelAmount
    FROM monthly_data
)
SELECT
    YearMonth AS 月份,
    ROUND(NetSales, 2) AS 本月净销售额,
    ROUND(PrevNetSales, 2) AS 上月净销售额,

    -- 净销售额实际变化量
    ROUND(NetSales - PrevNetSales, 2) AS 净销售额变化量,

    -- 订单量变化贡献
    ROUND((OrderCount - PrevOrderCount)
        * PrevAOV, 2) AS 订单量变化贡献,

    -- 平均订单金额变化贡献
    ROUND(OrderCount
        * (AOV - PrevAOV), 2) AS 平均订单金额变化贡献,

    -- 取消金额变化贡献
    ROUND(PrevCancelAmount - CancelAmount, 2) AS 取消金额变化贡献

FROM monthly_lag
ORDER BY YearMonth;




-- 5. 国家维度增长贡献分析

WITH country_sales AS (
    SELECT
        Country,
        SUM(CASE WHEN YearMonth = '2011-10'
            THEN TotalAmount ELSE 0 END) AS OctSales,
        SUM(CASE WHEN YearMonth = '2011-11'
            THEN TotalAmount ELSE 0 END) AS NovSales
    FROM production_transactions
    WHERE YearMonth IN ('2011-10', '2011-11')
    GROUP BY Country
),
country_change AS (
    SELECT
        *,
        NovSales - OctSales AS SalesChange
    FROM country_sales
)
SELECT
    Country AS 国家,
    ROUND(OctSales, 2) AS 十月净销售额,
    ROUND(NovSales, 2) AS 十一月净销售额,
    ROUND(SalesChange, 2) AS 销售额变化量,
    ROUND(
        SalesChange / NULLIF(OctSales, 0) * 100,
        2
    ) AS 环比增长率,
    ROUND(
        SalesChange / NULLIF(SUM(SalesChange) OVER (), 0) * 100,
        2
    ) AS 增长贡献率
FROM country_change
ORDER BY SalesChange DESC;


-- 6. 商品维度增长贡献分析

WITH product_sales AS (
    SELECT
        StockCode,
        MAX(Description) AS Description,
        SUM(CASE WHEN YearMonth = '2011-10'
            THEN TotalAmount ELSE 0 END) AS OctSales,
        SUM(CASE WHEN YearMonth = '2011-11'
            THEN TotalAmount ELSE 0 END) AS NovSales
    FROM production_transactions
    WHERE YearMonth IN ('2011-10', '2011-11')
    GROUP BY StockCode
),
product_change AS (
    SELECT
        *,
        NovSales - OctSales AS SalesChange
    FROM product_sales
),
product_rank AS (
    SELECT
        *,
        ROUND(
            SalesChange / NULLIF(SUM(SalesChange) OVER (), 0) * 100,
            2
        ) AS ContributionRate,
        RANK() OVER (ORDER BY SalesChange DESC) AS SalesRank
    FROM product_change
)
SELECT
    SalesRank AS 增长贡献排名,
    StockCode AS 商品编号,
    Description AS 商品名称,
    ROUND(OctSales, 2) AS 十月净销售额,
    ROUND(NovSales, 2) AS 十一月净销售额,
    ROUND(SalesChange, 2) AS 销售额变化量,
    ContributionRate AS 增长贡献率
FROM product_rank
WHERE SalesRank <= 10
ORDER BY SalesRank;
