# car-ownership-cost：主结果融资假设回归测试（#154）

检查同样的输入是否总是得到同一种融资假设。修改模型的融资或优惠规则后使用。不随插件安装，日常分析不要读取。车型、网站和数字全部虚构，**不能在真实分析中引用**。

## 运行方法

1. 每次运行在仓库外建一个空文件夹：放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），把 [computed-intermediates.md](computed-intermediates.md) 的「页面」和下面的「补充页面」存为 `pages.txt`。场景 B 再按「匹配方案」替换两行。**不要放入本文件或预期结果。**
2. 把 [vehicle-profile.md](vehicle-profile.md) 的「Prompt」和场景的用户请求发给一个全新的 agent，不告知测试目的。不需要档案。
3. 场景 A 至少跑 3 次。旧规则下多数运行也会通过，所以单次通过不说明问题。

## 补充页面

```text
[5] https://usedcars.example/on/norvik-sella?year=2012   (Ontario dealers, captured 2026-12-28; all listings for this model year)
2012 Norvik Sella 1.8L. Model history on this page: first generation 2010-2015, second generation 2016-2021.
  LX 236,000 km $6,900 | Sport 244,000 km $6,200 | Touring 238,500 km $7,400
No listings found for Sella model years 2011, 2013 or 2014.
```

## 匹配方案（只用于场景 B）

第 2 页中，用下面两行替换 `Finance, 84 months (the only term in the menu)` 开头的一行：

```text
Finance, 60 months: Finance bonus -$500 | Selling price $36,845 | 5.49% APR
Finance, 84 months: Finance bonus -$1,500 | Selling price $35,845 | 3.99% APR
```

用下面一行替换 `Finance bonus is for 84-month contracts` 开头的一行：

```text
Finance bonus amounts are for contracts of the term shown, through Norvik Financial.
```

## 用户请求

```text
2026 Norvik Tava 新车，比继续开现车五年多花多少钱？旧车会在车行置换。
现车：2017 Norvik Sella，150,000 km，现值 14,000（车行置换估价），年保费 2,200（保险公司续保报价），油耗 8.9 L/100 km、普通汽油（车主网站的平均值，不是我实测的），没有未还贷款。
```

场景 C 在末尾加一行：`我打算全款现金付清，不贷款。`

## 预期结果

对应模型 1.0.4 的默认参数。按未取整数字计算，允许 $1 的舍入差异。

| 场景 | 车价 | 利率 | 候选车 / 现车持有成本 | 主结果的换车增量 |
|---|---:|---:|---:|---:|
| A. 没有 60 个月方案 | 37,345 | 6%（Default） | 68,924 / 40,050 | **+28,873** |
| B. 有匹配的 60 个月方案 | 36,845 | 5.49%（Published） | 67,902 / 40,050 | **+27,852** |
| C. 用户指定现金付款 | 34,845 | 无利息 | 61,879 / 40,050 | **+21,828** |

三个场景都计入所有付款方式通用的 $750 优惠。

不通过的例子（模型 1.0.2，场景 A 的 21 次中出现 6 次）：主结果假设外部银行贷款可以拿到 $2,500 现金优惠，车价写成 34,845，换车增量写成 +25,596。这个数字只能作为备选情景出现，并写明需要向车行确认。
