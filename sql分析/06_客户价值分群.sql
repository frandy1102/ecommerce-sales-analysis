-- 依据两张看板的汇总结果补写的复现口径，不依赖 Power BI 文件。
USE ecommerce_analysis;

WITH customer_metrics AS (
    SELECT
        CustomerID,
        DATEDIFF('2011-12-01', MAX(CASE WHEN Quantity > 0 THEN InvoiceDate END)) AS recency_days,
        COUNT(DISTINCT CASE WHEN Quantity > 0 THEN InvoiceNo END) AS orders,
        SUM(TotalAmount) AS net_spend
    FROM v_customer_transaction
    WHERE InvoiceDate >= '2010-12-01' AND InvoiceDate < '2011-12-01'
    GROUP BY CustomerID
    HAVING orders > 0
),
scored AS (
    SELECT *,
           PERCENT_RANK() OVER (ORDER BY net_spend) AS spend_rank
    FROM customer_metrics
),
segments AS (
    SELECT *,
        CONCAT(
            CASE WHEN spend_rank >= 0.75 THEN '重要' ELSE '一般' END,
            CASE
                WHEN recency_days <= 30 AND orders >= 5 THEN '价值'
                WHEN recency_days <= 30 THEN '发展'
                WHEN orders >= 5 THEN '保持'
                ELSE '挽留'
            END,
            '客户'
        ) AS segment
    FROM scored
)
SELECT
    segment AS 客户分群,
    COUNT(*) AS 客户总数,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS 人数占比百分比,
    ROUND(AVG(orders), 2) AS 人均购买次数,
    ROUND(AVG(net_spend), 2) AS 人均消费金额,
    ROUND(SUM(net_spend), 2) AS 客户净消费总额,
    ROUND(100 * SUM(net_spend) / SUM(SUM(net_spend)) OVER (), 2) AS 净消费占比百分比
FROM segments
GROUP BY segment
ORDER BY SUM(net_spend) DESC;
