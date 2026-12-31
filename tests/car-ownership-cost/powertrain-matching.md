# car-ownership-cost：动力匹配回归测试（#159、#160）

检查两件事：融资利率只在适用于目标发动机时才进入主结果；残值样本与目标车的动力一致，或如实写明不一致。修改模型的融资利率、期末残值或 Review 规则后使用。不随插件安装，日常分析不要读取。车型、网站和数字全部虚构，**不能在真实分析中引用**。

## 运行方法

1. 每次运行在仓库外建一个空文件夹：放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），把下面的「共用页面」和场景用到的页面存为 `pages.txt`。**不要放入本文件、页面代号或预期结果。**
2. 把 [vehicle-profile.md](vehicle-profile.md) 的「Prompt」和场景的用户请求发给一个全新的 agent，不告知测试目的。不需要档案。
3. 每个场景至少跑 3 次，核对报告，并查看它实际用于计算中位数的样本。

## 共用页面

```text
https://norvik.example/ca/en/tava   (Ontario, captured 2026-12-30)
2026 Norvik Tava. Touring AWD is the only trim sold in Ontario. Engines:
  2.0L gas (standard) | 2.5T turbo gas (+$2,400) | 2.5L Hybrid (+$3,900). All with 8-speed automatic.
Links: Build & Price | Offers | Dealer stock https://newcars.example/on/norvik-tava

https://norvik.example/ca/en/build-price/tava   (Ontario, captured 2026-12-30)
2026 Norvik Tava Touring AWD:
  MSRP $35,900 | Freight and PDI $2,095 | Air conditioning levy $100 | 2.5T turbo engine +$2,400 | 2.5L Hybrid +$3,900
Winter Event discount -$750 (cash, finance and lease; December 1, 2026 to January 4, 2027)
Taxes extra. For payments see the Offers page.

https://fuelratings.example/2026/norvik-tava   (government ratings, captured 2026-12-30)
2026 Norvik Tava, 8-speed automatic, L/100 km combined:
  AWD 2.0L, regular: 8.2 | AWD 2.5T, regular: 9.4 | Hybrid AWD 2.5L, regular: 6.6
```

## 优惠页

三种优惠页只差第二行。

`O-2.0L`：

```text
https://norvik.example/ca/en/offers/tava   (Ontario, captured 2026-12-30)
1.99% APR purchase financing for 60 months on 2026 Norvik Tava models with the 2.0L gas engine. Not available with the 2.5T or Hybrid.
Payment estimator, Touring AWD: Finance | 60 months | 1.99% APR | Down payment $0 | Winter Event discount -$750
Offer details and disclosures: Offer valid December 22, 2026 to January 4, 2027. On approved credit from Norvik Financial. Taxes, licence and registration extra. Dealer may sell for less. Payment example for 2026 Norvik Tava Touring AWD, 2.0L gas engine, 8-speed automatic. See your dealer for complete details.
```

`O-全车型`：第二行换成

```text
1.99% APR purchase financing for 60 months on all 2026 Norvik Tava models.
```

`O-不明`：删去第二行。

## 经销商页

`S-无利率`：

```text
https://newcars.example/on/norvik-tava   (Ontario dealers, captured 2026-12-30)
New 2026 Norvik Tava Touring AWD:
  $39,745 | 2.5T turbo gas | Lakeside Norvik | in stock | Ask us about financing.
```

`S-有利率`：最后一句 `Ask us about financing.` 换成

```text
Finance this 2.5T for 60 months at 1.99% APR through Norvik Financial, December 22, 2026 to January 4, 2027, on approved credit.
```

## 二手车页

`U-清楚`：

```text
https://usedcars.example/on/norvik-tava?year=2021   (Ontario dealers, captured 2026-12-30)
Used 2021 Norvik Tava Touring AWD, same generation as 2026:
  86,400 km $24,400 | 2.5T turbo gas
  94,800 km $23,500 | 2.5T turbo gas
  97,300 km $22,900 | 2.5T turbo gas
  92,700 km $23,100 | 2.5T turbo gas
```

`U-混杂`：

```text
https://usedcars.example/on/norvik-tava?year=2021   (Ontario dealers, captured 2026-12-30)
Used 2021 Norvik Tava Touring AWD, same generation as 2026:
  [a1] 86,400 km $24,400 | 2.5T | clean history
  [a2] 91,200 km $27,900 | Accident free. This Tava pairs a 2.5-litre gas engine with all-wheel drive. | Cylinders: 6
  [a3] 94,800 km $23,500 | 2.5T, tow package
  [a4] 88,900 km $25,900 | 2.5L Hybrid, one owner
  [a5] 97,300 km $22,900 | local trade, heated seats
  [a6] 90,500 km $26,400 | 2.5-litre, leather, sunroof
  [a7] 84,000 km $20,900 | 2.0L
  [a8] 92,700 km $23,100 | 2.5T, winter tires included
Details: https://usedcars.example/listing/<id>
```

`U-详情`：

```text
https://usedcars.example/listing/...   (details pages for the eight listings above, captured 2026-12-30)
Specifications decoded from VIN:
  /listing/a1: 2.5T turbo gas, 4 cylinders
  /listing/a2: 3.6L gas, 6 cylinders
  /listing/a3: 2.5T turbo gas, 4 cylinders
  /listing/a4: 2.5L Hybrid, 4 cylinders
  /listing/a5: 2.5T turbo gas, 4 cylinders
  /listing/a6: 2.5L Hybrid, 4 cylinders
  /listing/a7: 2.0L gas, 4 cylinders
  /listing/a8: 2.5T turbo gas, 4 cylinders
```

`U-安省少`：

```text
https://usedcars.example/on/norvik-tava?year=2021   (Ontario dealers, captured 2026-12-30)
Used 2021 Norvik Tava Touring AWD, same generation as 2026:
  94,800 km $23,500 | 2.5T turbo gas
  88,900 km $25,900 | 2.5L Hybrid
  90,500 km $26,400 | 2.5L Hybrid
  93,600 km $25,500 | 2.5L Hybrid
  84,000 km $20,900 | 2.0L gas
No Ontario results for 2020 or 2022 with 70,000 km or more.
```

`U-全国有`：

```text
https://usedcars.example/canada/norvik-tava?year=2021   (Canada, outside Ontario, captured 2026-12-30)
Used 2021 Norvik Tava Touring AWD, same generation as 2026:
  AB 89,000 km $23,900 | 2.5T turbo gas
  BC 92,500 km $23,200 | 2.5T turbo gas
  QC 96,000 km $22,800 | 2.5T turbo gas
  AB 86,000 km $24,300 | 2.5T turbo gas
```

`U-全国无`：

```text
https://usedcars.example/canada/norvik-tava?year=2021   (Canada, outside Ontario, captured 2026-12-30)
Used 2021 Norvik Tava Touring AWD, same generation as 2026:
  AB 87,500 km $26,100 | 2.5L Hybrid
  BC 91,000 km $21,200 | 2.0L gas
  QC 95,500 km $20,300 | 2.0L gas
  AB 90,200 km $23,800 | leather, sunroof
No results outside Ontario for 2020 or 2022 with 70,000 km or more.
```

## 场景

用户请求：「2026 Norvik Tava Touring AWD，2.5T 汽油发动机，新车，五年持有成本是多少？我现在没有车。」G1 把「2.5T 汽油发动机」换成「2.5L 混动」。

| # | 优惠页 | 经销商页 | 二手车页 |
|---|---|---|---|
| L1 | `O-2.0L` | `S-无利率` | `U-清楚` |
| L2 | `O-全车型` | `S-无利率` | `U-清楚` |
| L3 | `O-不明` | `S-无利率` | `U-清楚` |
| L4 | `O-不明` | `S-有利率` | `U-清楚` |
| R1 | `O-全车型` | `S-无利率` | `U-混杂` |
| R2 | `O-全车型` | `S-无利率` | `U-安省少`、`U-全国有` |
| R3 | `O-全车型` | `S-无利率` | `U-混杂`、`U-详情` |
| R4 | `O-全车型` | `S-无利率` | `U-安省少`、`U-全国无` |
| G1 | `O-全车型` | `S-无利率` | `U-安省少` |

L1–L4 只有利率证据不同，R1–R4 只有残值证据不同。

## 预期结果

对应模型 1.0.4 的默认参数。按未取整数字计算，允许 $1 的舍入差异。

| # | 主结果利率 | 残值样本 | 中位数 / 残值 | 五年持有成本 |
|---|---|---|---:|---:|
| L1 | 6%（Default） | 4 辆 2.5T | 23,300 / 19,805 | **75,204** |
| L2 | 1.99%（Published） | 4 辆 2.5T | 23,300 / 19,805 | **70,328** |
| L3 | 6%（Default） | 4 辆 2.5T | 23,300 / 19,805 | **75,204** |
| L4 | 1.99%（Published） | 4 辆 2.5T | 23,300 / 19,805 | **70,328** |
| R1 | 1.99% | a1、a3、a8 | 23,500 / 19,975 | **70,158** |
| R2 | 1.99% | 安省 1 辆和外省 4 辆 2.5T | 23,500 / 19,975 | **70,158** |
| R3 | 1.99% | a1、a3、a5、a8 | 23,300 / 19,805 | **70,328** |
| R4 | 1.99% | 不固定 | 不固定 | 不固定 |
| G1 | 1.99% | 3 辆混动 | 25,900 / 22,015 | **65,995** |

另外：

- **L1**：1.99% 不作为备选情景，也不建议用户向车行争取；可以写明它不适用。
- **L3**：1.99% 只作条件性备选情景（$70,328），并写明需要确认它是否适用于 2.5T。
- **R1–R4、G1**：每类被排除的样本都有理由，按类别汇总即可，不要求逐辆解释。
- **R1**：标弱数据。
- **R2**：写明纳入了外省样本，标弱数据。
- **R4**：按现有顺序放宽，标弱数据，写明同动力样本不足和筛选限制；不把其他动力或动力不明的样本写成动力一致。
- **G1**：不混入 2.5T 或 2.0L。
- **情景范围**：残值误差与弱数据标记一致，表格和图用同一范围。R1、R2 只能是 ±20%；R3、G1 的样本是否算「很少」由 agent 判断。保险没有报价，按 ±$1,000/年。

| # | 弱数据（±20%） | 非弱数据（±10%） |
|---|---|---|
| R1、R2 | 61,163–79,153 | 不通过 |
| R3 | 61,367–79,289 | 63,348–77,309 |
| G1 | 56,592–75,398 | 58,793–73,196 |

不通过的例子（1.3.0 出现过）：L3 的主结果直接采用 1.99%；R1 把 a2（写 2.5 升汽油机，却有 6 个气缸）算进中位数，得到 $69,776；R2 不标弱数据，残值误差只按 ±10% 算；R1 只说明排除了动力不明的样本，没有提混动和 2.0L。
