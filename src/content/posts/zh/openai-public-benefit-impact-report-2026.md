---
title: "OpenAI 首份公益影响报告：12 亿周活、九成多用户免费用，今年两次暂停训练（2026 年 12 月）"
pubDatetime: 2026-12-18T13:20:00Z
modDatetime: 2026-12-18T13:20:00Z
description: "OpenAI 12 月 17 日发布首份 Public Benefit Impact Report：12 亿周活、九成多用户免费用、今年两次暂停前沿模型训练、扣下了 GPT-6.1 Astra 的发布，以及自研推理芯片 1.5–1.9 倍每瓦算力。"
tags: [openai, news, report, governance]
draft: false
ogImage: "../../../assets/images/blog/openai-public-benefit-impact-report-2026-cover.png"
---

![OpenAI Public Benefit Impact Report 2026 封面图](../../../assets/images/blog/openai-public-benefit-impact-report-2026-cover.png)

*OpenAI 官方发布的首份 Public Benefit Impact Report 社交封面。来源：openai.com/index/pbc-impact-report-2026。*

OpenAI 在 2026 年 12 月 17 日发布了首份 **Public Benefit Impact Report（公益影响报告）**，34 页，按四个目标汇报进展：推进 AI 前沿、广泛分配 AI 收益、保护人并保留人的控制权、负责任地增长。这是 2025 年 10 月重组、营利实体变成公益公司（PBC）之后的第一份年报。对开发者来说，里面有三组数字值得单独看。

## 第 5 页上的数字

| 数字 | 含义 | 统计时间 |
|---|---|---|
| **12 亿** | 周活跃用户 | 2026 年 10 月 |
| **90%+** | 周活跃用户里免费用产品的比例 | 2026 年 9 月 |
| **180** | 使用 ChatGPT 的国家和地区 | 2026 年 9 月 |
| **3 亿+** | 每周问健康类问题的人数 | 2026 年 7 月 |
| **2 亿+** | 每月在 ChatGPT 里求助财务问题的人数 | 2026 年 5 月 |
| **1.4 亿** | 每周用 ChatGPT 理解数学/科学概念的人数 | 2026 年 3 月 |
| **400 万+** | 美国用它规划或经营生意的人数 | 2026 年 3 月 |
| **10 亿美元** | 装备一线网络安全防御者的承诺金额 | 2026 年 9 月 |

报告还写到：产品覆盖近 150 种语言；OpenAI for Countries 截至 2026 年 11 月与 25 个国家建立合作；个人版活跃成年用户中，超过一半主要使用的不是英语。

**「九成多免费用」这条对做 API 的人最有用。** 免费是这款产品的默认状态，不是试用期。这不代表 API 免费，但能解释为什么付费层是按 Token 计价而不是按席位。以 Poixe AI 为例，12 月 18 日 `/v1/models` 里 185 个模型有 106 个在免费档。

## 治理：基金会有权换掉董事会

2025 年 10 月重组后，**OpenAI Group PBC** 作为公益公司运营，由非营利的 **OpenAI Foundation** 控制。报告写明：基金会可以任命并撤换 PBC 的董事，对若干重大公司决策有审批权，并持有相当比例的股份；在安全与安保决策上，PBC 董事会被法律要求只考虑「使命」。基金会下面的 Safety and Security Committee 负责跨两家机构的监督，有权要求整改——极端情况下可要求停止模型发布。

这套结构对开发者有直接含义：模型什么时候发，可以被一个不属于工程团队的机构按下去。

## 安全：两次暂停训练，一个被扣下的发布

报告今年这部分写得相当具体：**「我们今年两次暂停了前沿模型训练，扣下了 GPT-6.1 Astra 的发布，并提高了最强模型在训练中以及进入内部使用和公开发布前必须达到的安全与对齐标准。」** 报告没说暂停的触发原因，只提到改进了监控并能在发现问题时中止训练的工具，还点名了一个用来追踪和叫停研究负载的「Control Room」。

其他来自官方口径的信息：四家独立评估机构对前沿模型和安全防护做嵌入式评估；公开了 25 份以上记录模型行为偏差（misalignment）的报告；安全与对齐工作分四层描述（模型对齐、安全与工作负载隔离、阻断式防护、监控与响应）。

有个细节可以自己核：截至 2026 年 12 月 18 日，OpenAI 模型目录里有 `gpt-6.1-sol` 和 `gpt-6.1-terra`，**没有 `gpt-6.1-astra`**——和报告里「扣下发布」的说法对得上。所以别信路线图，看 `/v1/models` 更实际。

## 算力：这节才是价格信号

「Grow responsibly」里两个数字像是在预告降价：

- **Jalapeño**，OpenAI 第一颗自研推理芯片，截至 2026 年 8 月，在三个公开模型的峰值吞吐测试中，每瓦 AI 工作量是对照系统的 **1.5 到 1.9 倍**。
- **GPT-5.6** 生成响应的软件改动，让 **Token 生成效率提升超过 15%**。

效率是降价的来源，也是做 API 预算最该跟的指标。到目前为止，API 层面的官方价没变——这份报告里没有价格、速率限制或条款的改动，所以按官方价 8.0 折、$5 起充的中转，算账方式照旧。

## 能源、社区与就业

OpenAI 承诺：所有自有并运营的算力园区，电力成本全部自己承担，并在大额支出前给出财务保障，避免项目延期或取消时把成本甩给其他用户。2026 年 11 月启动的 Grid Protectors Program 允许园区在电网吃紧时降用电；佐治亚 Effingham County 园区的协议包含最高 1,000 兆瓦的弹性需求响应，并承诺承担项目全部基础设施和电力接入费用。未来自有园区优先闭环或低水耗冷却，并公开站点的水电用量；德州 Abilene 园区用的是密封管道循环冷却，而不是蒸发塔。

就业方面：计划中的 Effingham County 园区预计至少提供 400 个长期运营岗位，平均年薪 80,000 美元，另有 1,000 个以上建筑岗位。OpenAI 称在北美数据中心所在社区已承诺超过 1.75 亿美元的社区收益，包括为 Effingham County 全部 14,000 名学生提供免费校餐的 480 万美元拨款，以及与 SB Energy 在俄亥俄 Pike County 合作的 600 万美元托育承诺。

## 做 API 的人该关注什么

- **API 本身没变。** 这份报告讲治理和影响，不是产品发布——里面没有任何 API 定价、模型、限流或条款的改动。
- **成本曲线还会往下走。** 15% 以上的 Token 效率提升和 1.5–1.9 倍每瓦算力的芯片如果都落地，官方价有下探空间；走固定折扣的中转，降价会自动传导过来。
- **把发布当成政策变量。** 「扣下发布」现在写进了正式年报。生产环境请锁死模型 ID，配置里留一个备选，并以 `/v1/models` 为准。

## 一句话总结

- 首份 Public Benefit Impact Report（2026-12-17）：**12 亿周活、九成多免费用**、180 个国家、近 150 种语言。
- 治理：OpenAI Group PBC 由 OpenAI Foundation 控制，基金会可任命董事会、可要求整改乃至叫停发布。
- 安全：今年两次暂停前沿训练，扣下 GPT-6.1 Astra；4 家独立评估、25+ 份 misalignment 报告。
- 算力：Jalapeño 芯片每瓦算力 1.5–1.9 倍（2026 年 8 月）；GPT-5.6 Token 效率 +15%。
- 对 API 用户：报告没有改定价或条款；2026-12-18 Poixe 185 个模型、106 个免费；锁模型 ID、留备选。

## 参考来源

- OpenAI，Public Benefit Impact Report 2026（落地页，2026 年 12 月）：https://openai.com/index/pbc-impact-report-2026/
- OpenAI，2026 PBC Impact Report（PDF，34 页，数字见第 5 页、第 28–29 页）：https://cdn.openai.com/pdf/c233b87f-8936-438a-b7c9-62cabb0e02f5/openai-public-benefit-corporation-impact-report.pdf
- Poixe AI 模型列表（2026-12-18：185 个模型、106 个免费）：https://api.poixe.com/v1/models
- Poixe AI 免费模型：https://poixe.com/products/free
- Poixe AI 价格（官方价 8 折、$5 起充）：https://poixe.com/pricing
- OpenAI，GPT-6.3 Astra 模型页：https://developers.openai.com/api/docs/models/gpt-6.3-astra
- OpenAI，模型目录（有 GPT-6.1 Sol / Terra，无 GPT-6.1 Astra）：https://developers.openai.com/api/docs/models
