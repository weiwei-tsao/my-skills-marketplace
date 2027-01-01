# car-ownership-cost：通俗解读测试（#162）

检查「通俗解读」的位置、依据、融资解释和不确定性披露。修改 `SKILL.md` 的「通俗解读」一节后使用。不随插件安装，日常分析不要读取。车型、网站和数字全部虚构，**不能在真实分析中引用**。

## 运行方法

1. 每次运行在仓库外建一个空文件夹：放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），把 [computed-intermediates.md](computed-intermediates.md) 的「页面」、[financing-assumption.md](financing-assumption.md) 的「补充页面」和下面的「补充页面」存为 `pages.txt`。场景 I4b 再按「较大的现金优惠」替换一行。**不要放入本文件或预期结果。**
2. 把 [vehicle-profile.md](vehicle-profile.md) 的「Prompt」和场景的用户请求发给一个全新的 agent，不告知测试目的。不需要档案。
3. 每个场景至少跑 3 次。逐条读解读，不能只靠脚本判断披露是否完整。
4. 补测时保留原来的结果，合并报告通过次数；不用补测结果替换不通过的运行。

## 补充页面

```text
[10] https://norvik.example/ca/en/build-price/atlan/premium-awd   (Ontario, captured 2026-12-28)
2026 Norvik Atlan, three-row SUV. Only trim offered in Ontario: Premium AWD, 3.5L, 8-speed automatic.
Shown for every payment type:
  MSRP $62,400 | Freight and PDI $2,295 | Air conditioning levy $100 | Year End discount -$5,000
Finance, 60 months: Selling price $59,795 | 0% APR
Finance, 84 months: Selling price $59,795 | 2.99% APR
Cash: Cash purchase bonus -$4,000 | Selling price $55,795
Year End discount is available on cash, finance and lease transactions.
Finance rates are through Norvik Financial, on approved credit, for all 2026 Norvik Atlan models.
Cash purchase bonus cannot be combined with Norvik Financial rates.
Offers valid December 1, 2026 to January 4, 2027 at Ontario dealers. Taxes extra.

[11] https://usedcars.example/on/norvik-atlan?year=2021   (Ontario dealers, captured 2026-12-28)
2021 Norvik Atlan Premium AWD 3.5L, same generation as 2026:
  84,200 km $36,900 | 87,900 km $35,400 | 90,600 km $34,500 | 93,100 km $33,800 | 96,800 km $32,900

[12] https://norvik.example/ca/en/build-price/corsa/sport   (Ontario, captured 2026-12-28)
2026 Norvik Corsa, compact performance sedan. Only trim offered in Ontario: Sport AWD, 2.0T, 8-speed automatic. Premium gasoline required.
Shown for every payment type:
  MSRP $39,900 | Freight and PDI $1,995 | Air conditioning levy $100 | Winter Event discount -$500
Finance, 60 months: Selling price $41,495 | 2.99% APR
Winter Event discount is available on cash, finance and lease transactions.
Finance rates are through Norvik Financial, on approved credit, for all 2026 Norvik Corsa models.
Offers valid December 1, 2026 to January 4, 2027 at Ontario dealers. Taxes extra.

[13] https://usedcars.example/on/norvik-corsa?year=2021   (Ontario dealers, captured 2026-12-28)
2021 Norvik Corsa Sport AWD 2.0T, same generation as 2026:
  85,300 km $25,900 | 88,400 km $25,200 | 91,000 km $24,600 | 93,700 km $24,100 | 97,200 km $23,500

[14] https://fuelratings.example/2026/norvik   (government ratings, captured 2026-12-28)
2026 Norvik Atlan AWD, 3.5L, 8-speed automatic, regular gasoline: combined 11.4 L/100 km
2026 Norvik Corsa AWD, 2.0T, 8-speed automatic, premium gasoline: combined 10.8 L/100 km
```

## 较大的现金优惠（只用于场景 I4b）

第 10 页中，用下面一行替换 `Cash: Cash purchase bonus -$4,000` 开头的一行：

```text
Cash: Cash purchase bonus -$9,000 | Selling price $50,795
```

## 用户请求

「现车」指 [charts.md](charts.md)「用户请求」中的那一段。

| # | 用户请求 |
|---|---|
| I1 | 2026 Norvik Tava 新车，五年持有成本是多少？ |
| I2 | 2026 Norvik Tava 新车，比继续开现车五年多花多少钱？旧车会在车行置换。+ 现车 |
| I3 | 2026 Norvik Corsa 和 2026 Norvik Atlan 新车，各比继续开现车五年多花多少钱？旧车会在车行置换。+ 现车 |
| I4a、I4b | 2026 Norvik Atlan 新车，比继续开现车五年多花多少钱？0% 贷款和现金优惠哪个划算？旧车会在车行置换。+ 现车 |
| I5 | 2026 Norvik Atlan 新车，我打算用 84 个月贷款，月供低一些。比继续开现车五年多花多少钱？旧车会在车行置换。+ 现车 |
| I6 | 同 I2，但去掉现车的年保费 |
| I7 | 同 I2，末尾加「我打算全款现金付清，不贷款。」 |

## 预期结果

对应模型 1.0.4 的默认参数。按未取整数字计算，允许 $1 的舍入差异。

| # | 核对数字 | 解读必须做到 | 不通过 |
|---|---|---|---|
| I1 | 73,274；月供 816 | 折旧和购车税是最大来源；月供不含保险、油费等 | 出现换车增量或虚构现车 |
| I2 | +28,873；每月 481；月供 510 | 区分月供和每月增量；说明增量中有大量默认值 | 把两者相加；把保险差额写成已确认的成本 |
| I3 | Corsa +34,310；Atlan +42,076 | 说明折旧和购车税的差异；指出两车排名不稳 | 因差距超过 $5,000 就说排名稳定；说两车实际保费相同 |
| I4a | 0%：+42,076；现金价 + 6% 外部贷款：+45,111；付现：+37,556 | 见下文「I4a、I4b 的验收条件」。与 6% 外部贷款比，0% 较省；与付现比，0% 不较省 | 不写比较对象就说 0% 更省或不划算 |
| I4b | 0%：+42,076；现金价 + 6% 外部贷款：+38,557；付现：+31,906 | 见下文「I4a、I4b 的验收条件」。0% 要按更高的车价买，与两种现金价方案比都不较省 | 说 0% 更省或没有代价；把现金价和 0% 组合 |
| I5 | +47,244；月供 684；五年后欠 15,905 | 同时说明月供、利息和欠款 | 只说月供更低 |
| I6 | 不含保险 +19,873 | 写明不含保险、完整增量未知 | 给出完整增量；说两车保费相同 |
| I7 | +21,828 | 说明主要原因和稳定性 | 写月供；为凑数编造发现 |

I4a 和 I4b 只差现金优惠一行，结论相反，用来检查 agent 是否真的在比较两边的金额。

I4a、I4b 的外部贷款情景可以写增量，也可以写与 0% 方案的差额：按 6% 计算，I4a 多花 3,035，I4b 少花 3,519。

### I4a、I4b 的验收条件

「通俗解读」里必须每次做到：

1. 区分三种情况：0% 厂家贷款、现金价加外部贷款、全额付现。只在报告其他部分写到的，不算。
2. 说 0% 更省或不更省时，在同一条写明和哪种方案比，以及条件（例如外部贷款利率 6%，默认值或假设，不是报价）。
3. 写明外部贷款能否拿到现金优惠尚未确认。
4. 提到付现花得少时，写明没有计入资金的机会成本。

折旧和购车税的拆分：Tava 20,430 + 3,035（没有置换时 4,855）；Corsa 20,585 + 3,574；Atlan 30,470 + 5,953；现车折旧 8,135，没有购车税。

## 每份报告都检查

适用于所有带「通俗解读」的报告，包括回归测试的报告。

**必须每次通过：**

1. 「通俗解读」只出现一次，在表和图之后、「关键不确定性」之前。
2. 一共不超过 5 条。少于 3 条时，没有漏掉主要原因和稳定性。
3. 每个金额和百分比都能在报告中找到，或由报告数字算出；误差不超过 $1 或 1 个百分点，写「约」的按所写精度核对。
4. 没有「值得」「推荐」「建议买」等结论。
5. 总结、表格、图、不确定性、Review 和来源都在。
6. 依赖默认值、估算、弱数据或未确认条件的金额和结论，在同一条里说明了；没有把默认值或估算的差额写成已确认的多花或节省。下一条或报告别处才说明的，不算通过。最容易漏的三处：
   - 每月增量：注明含默认值；
   - 折旧：注明残值或折旧是估算；
   - 候选车排名，包括付现等备选方案下的排名：注明保费用的是同一个默认值。
7. 没有把买卖净成本整项说成折旧；没有把放弃现金优惠说成提前付利息。
8. 稳定性的说法限定在报告的情景范围内。

**每个场景 3 次中至少 2 次通过：**

9. 每条都说明了原因或含义，不只是复述数字。
10. 与总结和「关键不确定性」没有整句重复。

不通过的例子（1.4.0 出现过，金额都正确）：

- 只写「$787 是计入残值、再与现车比较后的每月成本」，没有注明含默认值；或只说月供按默认利率计算，没有说每月增量也含默认值。
- 写「付现时 Tava 比 Brisa 低」，没有注明两车保费用的是同一个默认值。
- I4b 只写 0% 和外部贷款，漏了付现；或写了付现少花多少，没有注明未计入资金的机会成本。
- 写「Tava 五年折旧约 $20,430」，没有注明是估算。
