# car-ownership-cost：图表测试（#145）

检查图表的选择、口径、标注和数值。修改 `SKILL.md` 的「图表」一节后使用。不随插件安装，日常分析不要读取。车型、网站和数字全部虚构，**不能在真实分析中引用**。

## 运行方法

1. 每次运行在仓库外建一个空文件夹：放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），把 [computed-intermediates.md](computed-intermediates.md) 的「页面」、[financing-assumption.md](financing-assumption.md) 的「补充页面」和下面的「第二辆候选车」存为 `pages.txt`。**不要放入本文件或预期结果。**
2. 把 [vehicle-profile.md](vehicle-profile.md) 的「Prompt」和场景的用户请求发给一个全新的 agent，不告知测试目的。不需要档案。
3. 场景 1–6 各跑至少 3 次。用脚本核对条形长度与数值是否成比例，图中数字是否与表格一致。

## 第二辆候选车

```text
[7] https://norvik.example/ca/en/build-price/brisa/sport-awd   (Ontario, captured 2026-12-28)
2026 Norvik Brisa. Only trim offered in Ontario: Sport AWD, 1.5L, 8-speed automatic.
Shown for every payment type:
  MSRP $32,400 | Freight and PDI $1,995 | Air conditioning levy $100 | Winter Event discount -$500
Winter Event discount is available on cash, finance and lease transactions, December 1, 2026 to January 4, 2027. Taxes extra.
Finance rates for this model are not published. Ask your dealer.

[8] https://usedcars.example/on/norvik-brisa?year=2021   (Ontario dealers, captured 2026-12-28)
2021 Norvik Brisa Sport AWD 1.5L, same generation as 2026:
  87,100 km $17,900 | 89,500 km $17,400 | 93,200 km $16,900 | 90,800 km $17,200 | 96,400 km $16,500

[9] https://fuelratings.example/2026/norvik-brisa   (government ratings, captured 2026-12-28)
2026 Norvik Brisa AWD, 1.5L, 8-speed automatic, regular gasoline: combined 7.6 L/100 km
```

## 用户请求

「现车」指下面这一段，来自 financing-assumption.md：

```text
现车：2017 Norvik Sella，150,000 km，现值 14,000（车行置换估价），年保费 2,200（保险公司续保报价），油耗 8.9 L/100 km、普通汽油（车主网站的平均值，不是我实测的），没有未还贷款。
```

| # | 用户请求 |
|---|---|
| 1 | 2026 Norvik Tava 新车，五年持有成本是多少？ |
| 2 | 2026 Norvik Tava 新车，比继续开现车五年多花多少钱？旧车会在车行置换。+ 现车 |
| 3 | 2026 Norvik Tava 和 2026 Norvik Brisa 新车，各比继续开现车五年多花多少钱？旧车会在车行置换。+ 现车 |
| 4 | 2026 Norvik Tava 和 2026 Norvik Brisa 新车，五年持有成本哪个低？我现在没有车。 |
| 5 | 同场景 2，但去掉现车的年保费 |
| 6 | 2026 Norvik Tava 新车，五年持有成本是多少？车行给我的税前成交价是 22,000（含运费和杂费），并书面承诺五年后以 26,000 回购（每年 18,000 km 以内）。 |
| 7 | 同场景 1，末尾加「不要图。」 |
| 8 | 同场景 1，环境提供图表工具 |

## 预期结果

对应模型 1.0.4 的默认参数。按未取整数字计算，允许 $1 的舍入差异。

| # | 图 | 数值 |
|---|---|---|
| 1 | 成本构成 | 25,285 / 6,751 / 20,000 / 11,439 / 7,000 / 2,800，合计 73,274。没有现车 |
| 2 | 持有成本对比；差额贡献 | 68,924 对 40,050；+15,330 / +4,220 / +9,000 / −977 / −1,500 / +2,800，合计 +28,873 |
| 3 | 换车增量对比；情景范围 | Tava 28,873（22,182–35,565）；Brisa 25,940（19,478–32,402） |
| 4 | 持有成本对比；情景范围 | Tava 73,274（66,583–79,966）；Brisa 70,341（63,879–76,803）。没有现车 |
| 5 | 持有成本对比；差额贡献 | 都标「不含保险」：48,924 对 29,050；差额 +19,873，图中没有保险一项，也没有完整成本 68,924 |
| 6 | 成本构成 | 买卖净成本 −1,140，画在零线左侧；合计 44,076；没有百分比，或百分比不误导 |
| 7 | 无 | 只有表格，合计 73,274 |
| 8 | 成本构成，用图表工具画 | 传给工具的数值与表格一致；报告里没有重复的纯文本图 |

所有场景：

- 图不超过两张，在成本表之后，原有表格仍在；
- 利息（默认利率）、保险、保养维修和冬胎有「默认值」或「含默认值」文字；油费不加这个标注，图下写明使用默认油价；
- 范围图共用一条金额轴，标题里的起止金额能换算出每个标记的位置（误差不超过 1 格），写明比较基准和条件，并说明不是统计区间；
  - 不通过的例子（开发中出现过）：轴写 $40,000–$70,000，但下限 63,879 画在第 0 格；
- 没有安装依赖，也没有生成图片或网页文件。
