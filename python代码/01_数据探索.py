import pandas as pd
from pathlib import Path
project_root=Path(__file__).resolve().parent.parent
file_path=project_root/"数据"/"原始数据"/"电商交易原始数据.xlsx"
df=pd.read_excel(file_path)
df.info()
pd.set_option("display.max_columns",None)
pd.set_option("display.width",200)
print("各字段缺失量：")
print(df.isnull().sum())
print("统计重复数据")
print(df.duplicated().sum())
print("重复数据示例")
print(df[df.duplicated(keep=False)].head(10))
print("商品数量与单价的描述性统计")
print(df[["Quantity","UnitPrice"]].describe())
print("商品数量小于等于0的记录数：")
print((df["Quantity"]<=0).sum())
print("商品单价小于等于0的记录数：")
print((df["UnitPrice"]<=0).sum())
print("最早的时间")
print(df["InvoiceDate"].min())
print("最晚的时间")
print(df["InvoiceDate"].max())
print("不同发票编号数量：")
print(df["InvoiceNo"].nunique())

print("不同商品编号数量：")
print(df["StockCode"].nunique())

print("不同客户数量：")
print(df["CustomerID"].nunique())

print("不同国家或地区数量：")
print(df["Country"].nunique())

print("商品数量为负数的数据")
print(df[df["Quantity"]<0].head(10))

print("取消交易的明细")
str_InvoiceNo=df["InvoiceNo"].astype(str)
cancel_orders=df[str_InvoiceNo.str.startswith("C")]
print(cancel_orders.head(10))

print("数量为负数但发票编号不以C开头的记录：")
abnormal_quantity=(df["Quantity"]<0)&(~df["InvoiceNo"].astype(str).str.startswith("C"))
print(abnormal_quantity.sum())
print("商品单价小于0的数据：")

negative_price = df[df["UnitPrice"] < 0]

print(len(negative_price))
print(negative_price.head(10))
print("商品单价等于0的数据：")

zero_price = df[df["UnitPrice"] == 0]

print(len(zero_price))
print(zero_price.head(10))
print("商品数量绝对值最大的记录：")

extreme_quantity = df[
    df["Quantity"].abs() == df["Quantity"].abs().max()
]

print(extreme_quantity)
print("非取消类型的负数记录：")
print(df[abnormal_quantity].head(20))
print("异常负数记录的商品描述分布：")
condition = (
    (df["Quantity"] < 0) &
    (~df["InvoiceNo"].astype(str).str.startswith("C"))
)
abnormal_quantity = df[condition]
print(abnormal_quantity["Description"].value_counts(dropna=False).head(20))

print("零单价记录的缺失情况：")

zero_price = df[df["UnitPrice"] == 0]

print(zero_price.isnull().head(10))
print(zero_price.isnull().sum())

print("特殊商品编号统计：")

condition = ~df["StockCode"].astype(str).str.match(r"^\d{5}")

special_product = df[condition]

print(special_product["StockCode"].value_counts())


print("特殊商品编号及对应描述：")
print(special_product[["StockCode", "Description"]].drop_duplicates().sort_values("StockCode").to_string(index=False))
