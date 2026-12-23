---
title: "美国芯片管制法案 331-0 通过：AI API 价格会被推高吗？Kimi 同一天说新模型跑在华为昇腾 950DT 上"
pubDatetime: 2026-12-23T02:25:00Z
modDatetime: 2026-12-23T02:25:00Z
description: "2026 年 12 月 20 日参议院无异议、21 日众议院 331-0 通过《Export Controls Modernization Act of 2026》，已送交特朗普。22 日 Kimi 发布 K3.2 Flash，并称模型已适配华为昇腾 950DT 与平头哥镇武 M890。法案包含什么、没包含什么，以及它和 token 价格的关系。"
tags: [ai-chips, export-controls, api-pricing, kimi]
draft: false
ogImage: "../../../assets/images/blog/ai-chip-export-controls-cover.png"
---

![美国众议院外交事务委员会新闻稿：Chairman Mast 欢迎众议院通过 2026 年出口管制现代化法案](../../../assets/images/blog/ai-chip-export-controls-cover.png)

*众议院外交事务委员会 2026 年 12 月 21 日新闻稿：法案在众议院以 331-0 通过。*

美国国会在 12 月 20–21 日把芯片管制这件事收了尾：参议院 20 日无异议通过《Export Controls Modernization Act of 2026》（S. 6088），众议院 21 日走「暂停议事规则」程序以 331-0 通过，法案已送交特朗普总统，截至 21 日众议院投票时还没有公布签署日期。就在第二天（12 月 22 日），中国的 Moonshot 发布 Kimi K3.2 Flash，发布博客里写了一句：模型「已在多种芯片上完成适配与优化（包括华为昇腾 950DT 和平头哥镇武 M890）」。

这两句话其实是同一件事的两头。下面说清楚法案管什么、不管什么，以及它和你的 token 账单是什么关系。

## 法案里有什么

最干净的版本来自众议院外交事务委员会的[新闻稿](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-house-passage-of-the-export-controls-modernization-act-of-2026)：

- **AI OVERWATCH Act**：把最先进的美国 AI 芯片（新闻稿点名 NVIDIA 的 Blackwell）挡在中国之外，并给国会对先进芯片出口许可的监督权；对运往武器禁运国家的 NVIDIA H200 级芯片，写入严格安全条件和国会审查。媒体报道称最终文本用的是「推定拒绝」（商务部可豁免），不是一刀切禁止，批许可前至少提前 15 天通知国会。
- **Remote Access Security Act**：把政府对 AI 芯片「远程访问」的限制写进法律——也就是云这条路。
- **Chip Security Act**：要求安全措施防止先进美国 AI 芯片被走私到中国，包括位置验证类技术。
- **MATCH Act**：禁止向中国出售关键节点上的芯片制造设备，并推动盟友跟进同等管制；若盟友 150 天内不对齐，行政部门要对齐实施管制。
- **BLADE Act**：点名窃取美国 AI 模型的外国主体，并授权总统制裁。

![2026 年出口管制现代化法案的条款](../../../assets/images/blog/ai-chip-export-controls-2.png)

*同一份新闻稿里的条款列表：OVERWATCH、Remote Access Security、Chip Security。*

委员会还说明：这套内容原本塞在国防授权法案（NDAA）里，谈崩后被拆出来单独打包过关。如果特朗普签字，很大一部分出口管制会从行政令变成法律——以后要改不是换个总统，而是国会改法。

## 芯片法案为什么会出现在你的 API 账单里

token 价格在营销里像软件问题，实际的三项成本是算力供给、电力和利用率。美国这轮规则打的就是第一项：顶尖 NVIDIA 硬件进中国，以及 MATCH 卡住造先进芯片的设备。最便宜那档硬件变难拿，下游通常会出三件事：

1. **中国实验室在能拿到的卡上训练和推理**——国产加速卡、仍旧合规的旧 GPU、或者经第三国加价转手。和 Blackwell 集群比，每 token 成本会更高，或者每秒生成的 token 更少，或者两样都发生。
2. **国产卡的软件生态拿到钱和注意力。** 每一轮管制都会让昇腾、镇武、寒武纪更值得专门优化；Moonshot 那句「已完成适配优化」，等于公开宣布这件事进了发布清单。
3. **云访问变成许可问题。** Remote Access Security Act 对租海外算力的人有直接影响，这一条正好落在 API 中转/转售这条产业链上。

但也别忘了：现在这批非常便宜的中国模型，是在出口管制**期间**发出来的，不是解除之后。算法效率的贡献不比硬件小——Kimi K3.2 Flash 每百万输入 $0.30、输出 $1.20，而同一批的 K3.1 Pro 输出每百万 $10，同样一类活，单价差 8 倍多。

## Kimi 到底说了什么、没说什么

[Kimi K3.2 Flash 技术博客](https://www.kimi.ai/blog/kimi-k3-2-flash)的原文是：模型「has been adapted and optimized on a variety of chips (including Huawei Ascend 950DT and T-Head Zhenwu M890) to fully leverage their compute capacities to generate tokens」。媒体报道则更进一步：Euronews 说这个模型可以跑在中国产的处理器上，「质量没有下降」。

两句话摆一起，差距很清楚。Moonshot 自己说的是适配和优化；「质量不下降」是媒体转述。博客和报道都没给出昇腾与 NVIDIA 上的吞吐、延迟、每 token 成本对比。还有一个实际问题：截至 12 月 23 日，Kimi API 平台仍没有 `kimi-k3.2-flash` 这个条目——Moonshot 说 API 和开源权重「未来几周」上线。所以芯片这件事目前外人还没法实测。

另外，便宜也要拆开看：每个任务的成本不等于每 token 单价。Artificial Analysis 测得 K3.2 Flash 平均每任务输出约 27.7 万 token，是 K3.1 Pro 的约 3.4 倍，这把原本 8 倍的账面便宜压到了约 2.4 倍。

## 值得放在对面的几个反向观点

- **「推定拒绝」不是禁止。** 商务部可以豁免，H200 级是许可制而不是禁售。最后起作用的是执行，不是法条文字。
- **国产卡自己也有瓶颈。** HBM 供给、良率、工具链成熟度，是国产加速卡厂商自己都在讲的约束；「为昇腾优化」不等于昇腾算力无限。
- **盟友比美国的票数更关键。** MATCH 的 150 天时钟指向荷兰和日本。ASML 的维修服务一收紧，造中国 AI 芯片的晶圆厂会先感受到，云客户还在后面。
- **价格下降另有原因。** 2026 年降价的主要推手是 DeepSeek、Kimi、Qwen、GLM、MiniMax 之间的竞争，不是某一次出口管制决定。

## 今天你能买到的价格

这部法案本周不会改变任何一个 OpenAI 兼容端点上 token 的价格。Poixe AI（2026-12-23，188 个模型 ID，官方价 8.0 折）：

| Poixe 上的国产模型 | 原价 输入 / 输出（每百万） | 8.0 折后 |
| --- | --- | --- |
| DeepSeek V4 Flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| DeepSeek V4 Pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| Kimi K2.7 Code | $0.96 / $3.97 | $0.768 / $3.176 |
| Kimi K3 | $2.94 / $14.71 | $2.352 / $11.768 |
| Qwen3 Coder 480B | $0.82 / $3.28 | $0.656 / $2.624 |
| 豆包 Seed 1.6 | $0.11 / $1.10 | $0.088 / $0.880 |

base URL 是 `https://api.poixe.com/v1`，5 美元起充；Claude 和 Gemini 另有原生端点（Anthropic Messages 是 `https://api.poixe.com`，不带 `/v1`）。

## 接下来看什么

三个日期加一个条目：特朗普是否签署 S. 6088（截至 12 月 22 日没有公布日期）；MATCH 法案给盟友设备管制的 150 天时钟；以及 `kimi-k3.2-flash` 什么时候出现在 Kimi API 和各网关的模型列表里。真上线那天，该看的不是 $0.30/$1.20 这个挂牌价，而是每任务 token 数和昇腾那句声明能不能扛住第三方实测。

## 参考来源

- [众议院外交事务委员会：Chairman Mast 欢迎众议院通过 2026 年出口管制现代化法案（2026-12-21）](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-house-passage-of-the-export-controls-modernization-act-of-2026)
- [众议院外交事务委员会：参议院通过新闻稿（2026-12-20）](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-senate-passage-of-landmark-chip-export-control-legislation)
- [CNBC：House passes AI export control bills, sending them to Trump（2026-12-21）](https://www.cnbc.com/2026/12/21/house-ai-chip-export-control-nvidia.html)
- [Kimi：Kimi K3.2 Flash 技术博客（2026-12-22）](https://www.kimi.ai/blog/kimi-k3-2-flash)
- [Euronews（雅虎转载）：China's Moonshot unveils AI model built for homegrown chips（2026-12-22）](https://news.yahoo.com/chinas-moonshot-unveils-ai-model-081556758.html)
- [Kimi K3.2 Flash 每任务成本](/blog/posts/zh/kimi-k3-2-flash-cost-per-task/)
- [Poixe AI 定价](https://poixe.com/pricing)
