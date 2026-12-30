---
title: "Kimi 生命科学插件上线：20 个科研技能、10 多个生物医学数据库，还能通过 Kimi API 挂到 Agent 上（2026-12-30）"
pubDatetime: 2026-12-30T14:20:00Z
modDatetime: 2026-12-30T14:20:00Z
description: "2026-12-30 月之暗面在 Kimi Work 和 Kimi.ai 上线 Kimi Life Science Plugin：约 20 个科研技能，连接 PubMed、ChEMBL、RCSB PDB、AlphaFold DB 等 10 多个生物医学数据库；同时它已上 Kimi Hosted Agents，可以通过 Kimi API 挂到 Agent 上。附公告里那两组开放权重成绩——Benchling 后训练 K3 在 BenchBench-Protocol 从 46.9% 到 71.8%、Periodic Labs 把 FrontierXRD 从 2.7% 提到 55.3%——以及 KHA 计费公式公开了什么、没公开什么。"
tags: [kimi, moonshot, api, life-sciences, agents]
draft: false
ogImage: "../../../assets/images/blog/kimi-life-science-plugin-cover.webp"
---

![Kimi Life Science Plugin 发布主视觉](../../../assets/images/blog/kimi-life-science-plugin-cover.webp)

*月之暗面 Kimi Life Science Plugin 的发布主视觉（kimi.ai/news/open-model-for-science，2026-12-30）。*

**2026 年 12 月 30 日，月之暗面发布的是一个科研产品，不是新模型。** Kimi Life Science Plugin 可以装进 Kimi Work 或 Kimi.ai，带 **约 20 个专门科研技能** 和 **10 多个生物医学数据库** 的连接器；而且按发布文顶部的更新说明，它已经上了 **Kimi Hosted Agents（KHA）**，也就是说可以写进 `plugin_id` 挂到 Agent 上、通过 Kimi API 调。下面说清楚它里面有什么、怎么装、计费页公开了什么没公开什么，以及公告里用来推「开放权重」的两组成绩。

## 插件里到底有什么

明说会连的数据库：

| 数据库 | 用来干什么 |
|---|---|
| PubMed | 生物医学与生命科学文献检索 |
| Open Targets | 靶点—疾病关联证据、打分和靶点优先级 |
| ClinicalTrials.gov | 临床试验注册、分期、状态与已公布结果 |
| ChEMBL | 化学结构、生物活性（IC50、Ki、Kd）、药物化学数据 |
| RCSB PDB | 实验测定的生物大分子三维结构 |
| AlphaFold DB | 预测的蛋白结构与置信度分数 |
| UniProt | 序列、功能、结构域、翻译后修饰注释 |

技能分四组：生物信息学与科学计算（bulk RNA-seq、单细胞与空间转录组，可接到研究者自己的服务器和 Slurm 集群）；靶点评估与结构分析（通过本地 ChimeraX 做 3D 可视化）；蛋白设计与筛选（BoltzGen、Chai-1、Boltz-2、ESM，做 de novo 设计和跨模型结构互验）；科研可视化与论文写作（按包括 Nature 在内的期刊格式出多面板图、写稿、以及可复现的绘图代码）。官方演示的任务是给 PD-1 设计结合蛋白：从设计、候选筛选、结构互验一路到可视化。

## 怎么装

1. 打开 Kimi Work，或者访问 Kimi.ai。
2. 进 **Plugins → Industry Solutions**，装 **Kimi Life Science Plugin**。
3. 在输入框敲 `/`，选 **Kimi Life Science**，描述你的科研任务。

文档里就这三步。ChimeraX 需要另外安装，插件不打包。

## 开发者那条路：Kimi Hosted Agents

对开发者最要紧的是 12 月 30 日那条更新：插件已上 Kimi Hosted Agents，走 Kimi API，文档在 `platform.kimi.ai/docs/hosted-agents/plugins`。在 KHA 里，一个 plugin 就是一组 MCP 服务器加技能的打包，挂到 Agent 上；官方插件按 `plugin_id` 引用，版本不能自己钉（平台在创建 Agent 版本时锁定当时的官方版本）。想看现在有哪些官方插件：

```bash
curl "https://api.moonshot.ai/v1/plugins?scope=official" \
  --header "Authorization: Bearer $KIMI_API_KEY" \
  --header "kimi-api-version: 2026-09-01-beta"
```

返回是分页的（`items`、`next_page_token`）。插件里如果带需要第三方凭据的 MCP，凭据走 Vault 在运行时注入，不会写进 Agent 配置。

**多少钱是个没答的问题。** KHA 计费页写得很清楚，一共三块：沙箱运行 **$0.02/小时**、按所选模型价格算的推理 token 费，以及插件按 **请求数 × 单价** 计费。但那张插件价格表（页面最后修改 2026-12-08）里分组报价的全是金融类官方插件，**还没有生命科学这一行**，发布文也没写价格。所以任何跟你说这插件免费、或者报出具体数字的，都是猜的。先按沙箱 + 推理两行做预算，插件单价去问官方。

## 公告的另一半：开放权重

这篇文章本质上是在给「开放权重」找论据，摆了两家合作方的结果。

**Benchling**（服务 1,300 多家生物科技和药企的研发软件平台）联合 Applied Compute 和 NVIDIA，用两周、2,000 个真实湿实验任务对 Kimi K3 做后训练。在 **BenchBench-Protocol**（覆盖九个实验生物学领域）上，分数从 **46.9% 升到 71.8%**，比同期 Claude Opus 5.5 高 11.3 个百分点。

**Periodic Labs** 在 Kimi K2.6 上头训练了一个叫 Neon 的材料模型。在 **FrontierXRD**（134 个真实样品）上，XRD 分析成功率从 **2.7% 提到 55.3%**，约 20 倍，Neon 现在跑在他们自己的自动化实验室里。

![Periodic Labs 的 FrontierXRD 累积提升曲线](../../../assets/images/blog/kimi-life-science-plugin-2.webp)

*公告里的图 2，来源 Periodic Labs：Neon 基于 Kimi K2.6 在 FrontierXRD 上的累积准确率。图上自己也标注这是多轮训练后的累积增益，不代表每项改动的单独贡献。*

顺带开源的还有基础设施：**MoonEP**（MoE 训练的专家并行）、**Checkpoint Engine**（几千张卡上约 20 秒热更新万亿参数权重）、**AgentENV**（和清华 MADSys 实验室一起开源的 microVM 沙箱，单节点 400 个并发、约 10 倍内存超卖、快照/恢复约 100 毫秒），以及做分离式推理的 **Mooncake**，已经合进 verl、TorchTitan、SGLang、vLLM。

## 学术组可以申额度

**Kimi for Science Program** 给入选的申请者 **最高 $20,000 的 Kimi API 额度，约 70 亿 token**，后续还会开新的批次。项目页日期是 2026-11-26，联系邮箱 `ai4science@moonshot.ai`。

## 需要留个心眼的地方

- **成绩都是合作方自报的。** Benchling 和 Periodic Labs 自己做的后训练、自己跑的评测，71.8% 和 55.3% 目前没有第三方复现。
- **官方自己承认还有差距。** 原文写得很直接：Kimi 在复杂科学推理上跟前沿模型仍有差距，「今天最强的模型也会漏掉重要细节、得出错误结论」。
- **早期版本，没有插件经济模型。** 没价格、没用量限制、除 KHA 文档外没有插件专属 API 条款。如果实验室流程要依赖它，这既是技术问题也是合同问题。
- **别指望中转。** Kimi K3 在 Poixe AI 有 8 折，但这插件不是能从中转买的 API 商品：要程序化调用，要么走 KHA，要么自托管开放权重。

## 参考来源

- 月之暗面，[Open Models for Science: How Researchers Use Kimi](https://kimi.ai/news/open-model-for-science)（2026-12-30 发布；插件内容、安装步骤、Benchling 与 Periodic Labs 成绩、基础设施清单、KHA 更新说明）
- Kimi API Platform，[Plugins](https://platform.kimi.ai/docs/hosted-agents/plugins)（2026-12-30 查；官方与自定义插件、`scope=official` 列表接口、`plugin_id` 引用方式、Vault 凭据）
- Kimi API Platform，[Hosted Agents Pricing](https://platform.kimi.ai/docs/pricing/hosted-agents)（2026-12-30 查，页面最后修改 2026-12-08；$0.02/小时沙箱公式、插件请求价格表里没有生命科学一行）
- Kimi，[Kimi for Science Program](https://www.kimi.ai/news/kimi-for-science-program)（2026-12-30 查；最高 $20,000 API 额度、约 70 亿 token、联系邮箱）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models)（2026-12-30 拉取；188 个 ID，含 `kimi-k3`）
