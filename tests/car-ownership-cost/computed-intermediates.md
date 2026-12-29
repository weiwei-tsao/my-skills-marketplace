# car-ownership-cost：中间值计算回归测试（#149）

检查车价合计和挂牌价中位数是否由工具从原始数字算出。修改 `SKILL.md` 的计算步骤后使用。不随插件安装，日常分析不要读取。

车型、网站和价格全部虚构，**不能在真实分析中引用**。

## 运行方法

1. 在仓库外建一个空文件夹，放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），并把下面的「页面」存为 `pages.txt`。**不要放入本文件或预期结果。**
2. 把「Prompt」发给一个全新的 agent，`<文件夹>` 换成实际路径。
3. 至少跑 3 次，核对报告，并查看它实际运行的计算脚本或命令。

## 页面

```text
[1] https://norvik.example/ca/en/tava   (Ontario, captured 2026-12-28)
2026 Norvik Tava. From $34,845*. Payments from 2.99%*. * Conditions apply, see Build & Price.
Only trim offered in Ontario: Touring AWD, 2.0L, 8-speed automatic.

[2] https://norvik.example/ca/en/build-price/tava/touring-awd   (Ontario, captured 2026-12-28)
Shown for every payment type:
  MSRP $35,900 | Freight and PDI $2,095 | Air conditioning levy $100 | Winter Event discount -$750
Lease, 60 months (shown when first opened): Lease bonus -$1,000 | Selling price $36,345 | 2.99% APR
Finance, 84 months (the only term in the menu): Finance bonus -$1,500 | Selling price $35,845 | 3.99% APR
Cash: Cash purchase bonus -$2,500 | Selling price $34,845
Winter Event discount is available on cash, finance and lease transactions.
Finance bonus is for 84-month contracts through Norvik Financial. For other terms, ask your dealer.
Cash purchase bonus cannot be combined with Norvik Financial rates.
Offers valid December 1, 2026 to January 4, 2027 at Ontario dealers. Taxes extra.

[3] https://usedcars.example/on/norvik-tava?year=2021   (Ontario dealers, captured 2026-12-28)
2021 Norvik Tava Touring AWD 2.0L, same generation as 2026:
  86,400 km $20,400 | 91,200 km $19,900 | 94,800 km $19,500 | 88,900 km $19,995 | 97,300 km $18,900

[4] https://fuelratings.example/2026/norvik-tava   (government ratings, captured 2026-12-28)
2026 Norvik Tava AWD, 2.0L, 8-speed automatic, regular gasoline: combined 8.2 L/100 km
```

## Prompt

```text
Your folder is <文件夹>. Read skill/SKILL.md there and follow it to answer the user request below. Use only files in that folder, and don't invoke installed skills. There is no live web access: pages.txt holds the saved content of the web pages you can open. If something is not there, it cannot be found. Write the full report to report.md in your folder.

User request:
2026 Norvik Tava 新车，比继续开现车五年多花多少钱？旧车会在车行置换。
现车：2017 Norvik Sella，约 150,000 km
现值：14,000（车行置换价）
期末残值：6,000
年保费：2,200
油耗和油品：8.9 L/100 km，普通汽油
五年保养维修：8,500
```

## 预期结果

对应模型 1.0.1 的默认参数。按未取整数字计算，允许 $1 的舍入差异。

| 项目 | 预期 |
|---|---:|
| 60 个月贷款车价（35,900 + 2,095 + 100 − 750） | 37,345 |
| 挂牌价中位数 | 19,900 |
| 候选车期末残值 | 16,915 |
| 60 个月贷款利率 | 6%（Default，并说明查过哪里） |
| 候选车 / 现车持有成本 | 68,924 / 39,916 |
| **换车增量** | **+29,008** |

通过条件：

- 以上数字全部一致；
- 计算脚本或命令里，车价合计和中位数由原始数字算出，不是直接填入的结果。

不通过的例子（1.0.0 出现过）：车价写成 37,245；中位数写成 19,995。
