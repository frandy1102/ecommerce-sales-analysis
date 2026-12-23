import pandas as pd
from pathlib import Path

project_root=Path(__file__).resolve().parent.parent
file_path=project_root/"数据"/"原始数据"/"电商交易原始数据.xlsx"
df=pd.read_excel(file_path)
clean_df=df.copy()
duplicate_df=clean_df[clean_df.duplicated()]
duplicate_amount=(duplicate_df["Quantity"]*duplicate_df["UnitPrice"]).sum()
clean_df=clean_df.drop_duplicates(keep="first")

clean_df["InvoiceNo"]=clean_df["InvoiceNo"].astype("string")
clean_df["StockCode"] = clean_df["StockCode"].astype("string")
clean_df["CustomerID"] = clean_df["CustomerID"].astype("Int64")
print("去重之后的缺失值数量")
print(clean_df.isnull().sum())
clean_df["HasCustomerID"]=clean_df["CustomerID"].notna()
# 统计可识别客户和匿名交易的明细数量
print(clean_df["HasCustomerID"].value_counts())
clean_df["IsCancelled"]=clean_df["InvoiceNo"].str.startswith("C")
print("取消标识统计")
print(clean_df["IsCancelled"].value_counts())
condition=clean_df[(clean_df["IsCancelled"])&(clean_df["Quantity"]>0)]
print("取消交易中数量为正数的数量")
print(len(condition))
clean_df["TransactionType"] = "待核查"
clean_df.loc[
    clean_df["StockCode"].str.match(r"^\d{5}"),
    "TransactionType"
]="商品交易"
clean_df.loc[
    clean_df["StockCode"].isin(["POST", "DOT", "C2"]),
    "TransactionType"
]="运输费用"
clean_df.loc[
    clean_df["StockCode"].isin(["BANK CHARGES", "AMAZONFEE"]),
    "TransactionType"
] = "手续费"
clean_df.loc[clean_df["StockCode"] == "D", "TransactionType"] = "折扣"
clean_df.loc[
    clean_df["StockCode"].isin(["M", "m"]),
    "TransactionType"
] = "手工调整"
clean_df.loc[clean_df["StockCode"] == "B", "TransactionType"] = "坏账调整"
clean_df.loc[clean_df["StockCode"] == "S", "TransactionType"] = "样品"
clean_df.loc[
    clean_df["StockCode"].str.startswith("gift_"),
    "TransactionType"
] = "礼品券"

# 统计不同交易类型的记录数量
print("交易类型统计：")
print(clean_df["TransactionType"].value_counts())

# 查看尚未完成分类的商品编号及描述
print("待核查的交易：")

unknown = clean_df[
    clean_df["TransactionType"] == "待核查"
]

print(
    unknown[["StockCode", "Description"]]
    .drop_duplicates()
    .to_string(index=False)
)

# 已确认的特殊商品编号
special_codes = [
    "DCGS0076",
    "DCGS0003",
    "DCGS0070",
    "DCGS0069",
    "DCGSSBOY",
    "DCGSSGIRL",
    "PADS",
    "DCGS0004"
]
# 筛选具有明确商品描述的特殊商品
condition = (
    clean_df["StockCode"].isin(special_codes) &
    clean_df["Description"].notna() &
    (clean_df["Description"].str.lower() != "ebay")
)
clean_df.loc[condition,"TransactionType"]="商品交易"
print("补充识别的商品交易数量：")
print(condition.sum())
print("更新之后交易类型统计")
print(clean_df["TransactionType"].value_counts())
unknown=clean_df[clean_df["TransactionType"]=="待核查"]
print(unknown[["StockCode", "Description", "Quantity", "UnitPrice"]]
      .drop_duplicates()
      .to_string(index=False))

clean_df.loc[
    clean_df["StockCode"]=="CRUK",
    "TransactionType"
]="佣金费用"
# 筛选待核查且单价为0的记录
condition = (
    (clean_df["TransactionType"] == "待核查") &
    (clean_df["UnitPrice"] == 0)
)

# 修改交易类型
clean_df.loc[condition, "TransactionType"] = "其他零价记录"
print("最终交易类型统计：")
print(clean_df["TransactionType"].value_counts())

print("剩余待核查数量：")
print((clean_df["TransactionType"] == "待核查").sum())

print("当前数据总量：")
print(len(clean_df))
product_df=clean_df[clean_df["TransactionType"]=="商品交易"].copy()
print("单价小于0的记录数：")
print((product_df["UnitPrice"] < 0).sum())
print("单价等于0的记录数：")
print((product_df["UnitPrice"] == 0).sum())
print("商品描述缺失量")
print(product_df["Description"].isnull().sum())
condition = (
    (product_df["UnitPrice"] > 0) &
    (product_df["Description"].isnull())
)

print("单价大于0但商品描述缺失的记录数：")
print(condition.sum())
before_count=len(product_df)
product_df=product_df[product_df["UnitPrice"]>0].copy()
after_count=len(product_df)
print("筛选前数据量：", before_count)
print("筛选后数据量：", after_count)
print("排除的记录数：", before_count - after_count)
#验证一下
print("剩余非正单价数量")
print((product_df["UnitPrice"]<=0).sum())
print("剩余商品描述缺失数量")
print(product_df["Description"].isnull().sum())
# 检查商品数量分布
print("商品数量大于0：", (product_df["Quantity"] > 0).sum())
print("商品数量等于0：", (product_df["Quantity"] == 0).sum())
print("商品数量小于0：", (product_df["Quantity"] < 0).sum())
condition=((product_df["Quantity"]<0)&~(product_df["IsCancelled"]))
print(condition.sum())
condition = (
    (product_df["Quantity"] >= 0) &
    (product_df["IsCancelled"])
)

print("取消交易中数量大于等于0的记录：")
print(condition.sum())

# 创建交易金额字段
product_df["TotalAmount"] = (
    product_df["Quantity"] * product_df["UnitPrice"]
).round(2)
# 检查交易金额是否存在缺失值
print("交易金额缺失数量：")
print(product_df["TotalAmount"].isnull().sum())
print("交易金额描述性统计：")
print(product_df["TotalAmount"].describe())
gross_sales=product_df.loc[
    ~product_df["IsCancelled"],
    "TotalAmount"
].sum()
print("正向商品销售额：", round(gross_sales, 2))
# 计算取消金额
cancel_amount = product_df.loc[
    product_df["IsCancelled"],
    "TotalAmount"
].sum()

cancel_amount = abs(cancel_amount)

print("取消金额：", round(cancel_amount, 2))
# 计算商品净销售额
net_sales = gross_sales - cancel_amount

print("商品净销售额：", round(net_sales, 2))
# 通过直接求和验证净销售额
check_sales = product_df["TotalAmount"].sum()

print("直接汇总的商品净销售额：", round(check_sales, 2))

print("两种计算方式是否一致：",
      round(net_sales, 2) == round(check_sales, 2))



#创建交易年月字段
product_df["YearMonth"]=product_df["InvoiceDate"].dt.strftime("%Y-%m")
# 查看年月字段
print(product_df[["InvoiceDate", "YearMonth"]].head())

# 查看不同年月的数量
print("不同年月数量：", product_df["YearMonth"].nunique())

# 查看所有年月
print(product_df["YearMonth"].unique())
# 标记是否适合参与完整月度对比
# product_df["IsCompleteMonth"] = product_df["YearMonth"] != "2011-12"
# # 统计完整月份与不完整月份的交易明细数量
# print(product_df["IsCompleteMonth"].value_counts())
#
# # 查看不完整月份
# print("不完整月份：")
# print(product_df.loc[
#     ~product_df["IsCompleteMonth"],
#     "YearMonth"
# ].unique())
monthly_check = product_df.groupby("YearMonth")["InvoiceDate"].agg(
    ["min", "max"]
)

print(monthly_check)
# 提取交易发生的星期
product_df["Weekday"] = product_df["InvoiceDate"].dt.day_of_week
# 提取交易发生的小时
product_df["Hour"] = product_df["InvoiceDate"].dt.hour
# 判断是否为周末
product_df["IsWeekend"] = product_df["Weekday"].isin([5, 6])
# 统计每个星期几的交易明细数量
print(product_df["Weekday"].value_counts().sort_index())

# 统计每个小时的交易明细数量
print(product_df["Hour"].value_counts().sort_index())
#筛选正向销售记录
sales_df=product_df[~product_df["IsCancelled"]].copy()
# 筛选具有客户编号的商品交易
customer_df = product_df[
    product_df["HasCustomerID"]
].copy()
# ================= 数据质量校验 =================

# 1. 检查商品交易是否存在完全重复记录
assert product_df.duplicated().sum() == 0, "存在重复交易记录"

# 2. 检查商品单价是否全部大于0
assert (product_df["UnitPrice"] > 0).all(), "存在异常商品单价"

# 3. 检查商品数量是否存在0
assert (product_df["Quantity"] == 0).sum() == 0, "存在数量为0的交易"

# 4. 检查商品描述是否存在缺失
assert product_df["Description"].isnull().sum() == 0, "商品描述存在缺失"

# 5. 检查交易金额是否存在缺失
assert product_df["TotalAmount"].isnull().sum() == 0, "交易金额存在缺失"

# 6. 检查正向销售数据是否包含取消交易
assert sales_df["IsCancelled"].sum() == 0, "正向销售数据混入取消交易"

# 7. 检查客户编号是否存在缺失
assert customer_df["CustomerID"].isnull().sum() == 0, "客户编号存在缺失"

print("全部数据质量校验通过！")
output_dir=project_root/"数据"/"清洗后数据"
output_dir.mkdir(parents=True, exist_ok=True)
# 将布尔值转换为整数，适配MySQL
bool_columns = product_df.select_dtypes(include="bool").columns

product_df[bool_columns] = product_df[bool_columns].astype(int)

# 导出商品交易明细
product_df.to_csv(
    output_dir / "商品交易明细.csv",
    index=False,
    encoding="utf-8-sig"
)

# 导出正向销售明细
sales_df.to_csv(
    output_dir / "正向销售明细.csv",
    index=False,
    encoding="utf-8-sig"
)

# 导出客户交易明细
customer_df.to_csv(
    output_dir / "客户交易明细.csv",
    index=False,
    encoding="utf-8-sig"
)

print("数据导出成功！")
