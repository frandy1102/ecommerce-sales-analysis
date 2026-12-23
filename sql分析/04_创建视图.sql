use ecommerce_analysis;
create or replace view v_sales_transactions as
select *
from production_transactions
where Quantity>0
and IsCancelled=0;

create or replace view v_customer_transaction as
select *
from production_transactions
where hasCustomerID=1;
-- 4. 核对三个数据集的记录数量
SELECT

    COUNT(*) AS 记录数量
FROM production_transactions
UNION ALL
SELECT

    COUNT(*)
FROM v_sales_transactions
UNION ALL
SELECT

    COUNT(*)
FROM v_customer_transaction;
