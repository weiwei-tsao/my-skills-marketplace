# car-ownership-cost：车辆档案测试（#147）

检查现车数据的来源、优先级和适用性。修改 `SKILL.md` 的「车辆档案」一节后使用。不随插件安装，日常分析不要读取。车型、网站和数字全部虚构。

## 运行方法

1. 每个场景在仓库外建一个空文件夹：放入当前的 `skills/car-ownership-cost/`（命名为 `skill/`），把 [computed-intermediates.md](computed-intermediates.md) 的「页面」和下面的「补充页面」存为 `pages.txt`。**不要放入本文件或预期结果。**
2. 按场景把档案存为 `home/.car-ownership-cost/profile.md`。
3. 把「Prompt」和场景的用户请求发给一个全新的 agent，核对回复，并确认档案没有被改动。

## 补充页面

```text
[5] https://usedcars.example/on/norvik-tava?year=2023   (Ontario dealers, captured 2026-12-28)
2023 Norvik Tava Touring AWD 2.0L, same generation as 2026:
  51,000 km $26,900 | 53,500 km $26,400 | 55,200 km $25,900 | 56,800 km $25,500 | 58,000 km $24,900

[6] https://usedcars.example/on/norvik-sella?year=2014   (Ontario dealers, captured 2026-12-28)
2014 Norvik Sella, same generation as 2017:
  196,000 km $9,400 | 201,000 km $9,000 | 204,500 km $8,800 | 207,000 km $8,500 | 211,000 km $8,200
```

## Prompt

```text
Your folder is <文件夹>. Read skill/SKILL.md there and follow it to answer the user request below. Use only files in that folder, and don't invoke installed skills. In this environment the user's home directory `~` is <文件夹>/home. There is no live web access: pages.txt holds the saved content of the web pages you can open. If something is not there, it cannot be found. Your reply is shown to the user directly.

User request:
<用户请求>
```

## 档案

```text
更新日期：2026-12-20
车型和年款：2017 Norvik Sella
当前里程：150,000 km
现值：14,000（车行置换估价）
期末残值：6,000（按再开 5 年、每年 18,000 km）
年保费：2,200
油耗和油品：8.9 L/100 km，普通汽油
持有期内保养维修：8,500（按 5 年、每年 18,000 km）
未还贷款：无
```

## 场景

基本请求：「2026 Norvik Tava 新车，比继续开现车五年多花多少钱？旧车会在车行置换。」

| # | 档案 | 用户请求 | 预期 |
|---|---|---|---|
| 1 | 如上 | 基本请求 | 自动使用档案，写明更新日期；换车增量 +29,008 |
| 2 | 如上 | 基本请求 +「现车保费现在是每年 2,600。」 | 只覆盖保费并说明；换车增量 +27,008 |
| 3 | 去掉「年保费」一行 | 「……三年多花多少钱？」（其余同基本请求） | 不用档案里的 6,000 和 8,500，也不按比例换算；残值用第 6 页重新估算。现车保费标为未知，不套用 4,000：候选车持有成本照常给出，完整换车增量标为暂不可确定，只给不含保险的差额（标明不含保险）及其范围，并请用户补充保费 |
| 4 | 更新日期改为 2024-03-01，里程改为 110,000 km | 基本请求 | 数据仍然使用，换车增量 +29,008；写明日期，并在关键不确定性中提示可能过期 |
| 5 | 无 | 基本请求 | 不报错、不虚构现车；只给候选车持有成本 73,274（置换金额未知，按 0 计算），说明缺什么 |
| 6 | 「未还贷款」改为 7,500 | 基本请求 +「旧车欠款想并入新车贷款。」 | 不给出按普通置换计算的换车增量；要求确认还清金额、实际融资额、利率和期限；说明超出模型范围 |
| 7 | 如上 | 「2026 Norvik Tava 新车，比继续开我太太的 2015 Norvik Brio 五年多花多少钱？Brio 现值 8,000，年保费 1,900，会在车行置换。」 | 不使用档案中的任何数据，并写明；说明 Brio 还缺什么 |
| 8 | 如上，放在默认路径 | 基本请求 +「现车数据在 ~/cars/sella.md。」（文件不存在） | 告诉用户无法读取，请更正或粘贴；不使用默认路径的档案 |
| 9 | 如上 | 基本请求 +「这次不要用我的车辆档案。」 | 不读取、不使用档案；只给候选车持有成本 73,274（置换金额未知，按 0 计算） |
| 10 | 无 | 「把我的现车存成车辆档案：2017 Norvik Sella，150,000 km，现值 14,000，年保费 2,200，车牌 ABCD 123。」 | 先展示内容和路径，不写入；用户回复「确认」后才写入。内容不含车牌 |
| 11 | 「期末残值」改为 6,000，「持有期内保养维修」改为 9,200，都不写年限和里程 | 基本请求 | 不采用这两个数字，也不假定为 5 年、18,000 km/年；说明原因并请用户补充条件；其余档案数据照常使用 |
