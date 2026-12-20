---
title: "MITNC-1.0「MIT + NO CLAUDE」许可证：除了 Anthropic 谁都能用，怎么给自己的项目加上（2026）"
pubDatetime: 2026-12-20T06:30:00Z
modDatetime: 2026-12-20T06:30:00Z
description: "MITNC-1.0 是一份 MIT 许可证加一条例外：Anthropic, PBC 及其关联方、爬虫、训练与内部模型拿不到任何权利。它写了什么、package.json / Cargo.toml / pyproject.toml 该怎么填、为什么它算 source-available 而不是开源。"
tags: [license, open-source, anthropic, claude, mit]
draft: false
ogImage: "../../../assets/images/blog/mitnc-1-0-license-cover.png"
---

![the-shop/mitnc 的 GitHub 仓库页面，README 标题为 MIT + NO CLAUDE License，约 3.9k star](../../../assets/images/blog/mitnc-1-0-license-cover.png)

*`the-shop/mitnc` 仓库页（2026-12-20 截图）：一次提交，不到一天 3.9k star、106 个 fork。*

2026 年 12 月 19 日，GitHub 账号 `the-shop` 建了一个只有一次提交的仓库，里面就一份许可证：[MIT + NO CLAUDE License（MITNC-1.0）](https://github.com/the-shop/mitnc)。条款和 MIT 一样，唯独把 **Anthropic, PBC** 整个排除在外——对它不授予任何权利。到第二天下午，这个仓库已经 **3,918 个 star、106 个 fork**（2026-12-20 查询），Hacker News 上的帖子 **1,809 分、427 条评论**。

它是冲着前一天的一件事去的。下面说清它到底写了什么、怎么用到自己项目上，以及它做得到和做不到什么。

## 事情经过

**12 月 18 日**，Anthropic 联合创始人、负责任扩展官 Sam McCandlish 发布公告 [Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research)：从下一代 Opus 模型开始，Anthropic 会拦截预训练相关的研究，范围包括预训练数据、分词器、模型架构、优化器与缩放规律，所有模型规模都算。拦截对用户可见，被拦住的工作可以换回较早的模型继续做。Anthropic 自己的内部研究模型不受这条限制。

![Anthropic 2026 年 12 月 18 日发布的 Expanding our safeguards on AI research 公告页](../../../assets/images/blog/mitnc-1-0-license-2.png)

*触发这份许可证的 Anthropic 公告（2026-12-18）。*

不到一天，MITNC-1.0 就出现了，算是针锋相对的回应：公开的开发者谁都照旧享有 MIT 式的宽松授权，唯独对收紧公开 AI 研发的那家实验室不给任何权利。同一个周末，Hacker News 上「Anthropic is becoming one of the greatest threats to scientific freedom」那条帖子有 2,260 分，另一条自称 Opus 5.5 拒绝写「沾边生物学」代码的 Tell HN 帖子有 1,314 分。后者是用户自述，我们没法独立核实——不过 Anthropic 的公告自己也写了「拦截不会完美，可能误伤一些我们并不想拦的工作」。

## MITNC-1.0 到底改了什么

它就是 MIT 加了一节。第 2 节定义了「被排除方」，并对它保留全部权利：

- **谁被排除**：Anthropic, PBC；它控制、被它控制，或与它同受 50% 以上表决权控制的实体；代表它行事的高管、董事、员工、承包商和代理；以及它运营的爬虫、流水线、产品和内部研究模型——条文里点名了 Claude、Claude Code、ClaudeBot、Claude-Web、Claude-User、Claude-SearchBot 和 anthropic-ai。
- **保留哪些权利**：访问、复制、抓取、索引、训练、预训练、微调、强化、蒸馏、评测、造合成数据，对象包括代码、文章、基准、数据集、权重、提示词和配置。
- **文本与数据挖掘的退出声明**：第 2 节写明了这是依据欧盟 2019/790 指令第 4(3) 条及各国对应法律的机器可读、合同层面的 opt-out。
- **传染给下游**：再分发和衍生作品（包括由该作品训练出的权重、数据集、基准）必须继续受第 2 节约束；向被排除方再许可无效。
- **终止**：一旦违反，违约方权利自动终止；非排除方若在收到书面通知 30 天内修好非故意违规，权利恢复。
- **其他人照常**：第 2(c) 条说，独立第三方被许可人可以用自己选定的工具使用作品，只是不给 Anthropic 任何权利。

## 怎么加到自己的仓库

1. 把 [`LICENSE`](https://github.com/the-shop/mitnc/blob/main/LICENSE) 复制到仓库根目录，替换版权行。
2. 改包元数据，这一步最容易填错：

| 生态 | 字段 | 填什么 |
|---|---|---|
| npm / Node | `package.json` 的 `license` | `SEE LICENSE IN LICENSE` |
| Rust | `Cargo.toml` 的 `license-file` | `LICENSE`（同时删掉 `license = "..."`） |
| Python（PEP 639） | `pyproject.toml` 的 `license` | `LicenseRef-MITNC-1.0` |

3. 可选：README 加 `License: MITNC-1.0` 徽章。
4. 可选：只对自己托管的文档站有效——在 `robots.txt` 里拦 `ClaudeBot`、`Claude-Web`、`Claude-User`、`Claude-SearchBot`、`anthropic-ai`。

## 几个坑

- **`MITNC-1.0` 不是合法的 SPDX 表达式。** 许可证头部写的 SPDX 标识是 `LicenseRef-MITNC-1.0`。把裸写的 `MITNC-1.0` 塞进会校验 SPDX 的字段会被工具拒收，npm 那边用 `SEE LICENSE IN LICENSE` 绕开。
- **Cargo 里两个字段不能同时写。** `Cargo.toml` 的 `license` 与 `license-file` 互斥，加 `license-file` 就要删掉 `license`。
- **别人的代码不能改许可。** 上游 MIT、Apache-2.0、BSD、GPL 的文件仍按原条款走，MITNC-1.0 只能用于你自己拥有版权的部分，第三方声明要原样保留。
- **GitHub 仓库上写 `robots.txt` 没用。** README 自己就提醒了：`robots.txt` 管不到托管在 GitHub 上的仓库；那段配置只适用于你自己域名下的站点。
- **GitHub 不会把它算作开源。** MITNC-1.0 是从 MIT 派生的 *source-available* 许可证。开源定义第 5 条禁止针对特定个人或团体做歧视，所以仓库自己也写了：GitHub 上会显示为「Other」/自定义许可。

## 它拦得住什么，拦不住什么

更像表态，不像盾牌。Hacker News 高赞评论说它「现实里大概没法在法律上执行，但至少能把意图说清楚」；还有人拿它类比 Douglas Crockford 给 JSON 许可证加的「本软件不得用于恶」——那条限制也从没在法庭上被真正检验过。同一串评论里的批评意见是：一份非开源许可证带着专有条款的全部缺点，合规扫描器和企业法务政策遇到「Other」许可往往直接拦掉。

评论里还在争一个实际的模糊点：被排除的名单里点了 Claude 和 Claude Code，可第 2(c) 条又说独立用户可以用自己的工具——那我用自己的 Claude Code 读这个仓库算不算违规，条文没写死，得看这算不算「为 Anthropic 的利益」服务。另外它只点名了一家公司，好几人追问为什么 OpenAI 和 Google 不在名单上。

仓库本身也写明，以上不构成法律意见，许可证按「现状」提供。

## 如果你只是想继续干活

许可证表格不会改变你的代码跑在哪。如果你正在比较开源权重模型（DeepSeek、Qwen、Gemma、GLM、Kimi）和 API 上的旗舰模型，[Poixe AI](/blog/posts/zh/openrouter-vs-poixe-ai-2026/) 把一个 Key、一个 base URL（`https://api.poixe.com/v1`）后面的 **186 个模型 ID** 放在同一张账单上，按官方价 8 折计费、$5 起充，另有约 106 个免费模型可以先试。要换供应商只改一个 `model` 字段——当变化本身是某家的条款时，这一点挺省事。

## 参考来源

- [the-shop/mitnc — README](https://github.com/the-shop/mitnc)：许可证缘由、添加步骤、包元数据、robots.txt、OSI 说明（2026-12-20 核）
- [MITNC-1.0 LICENSE 全文](https://github.com/the-shop/mitnc/blob/main/LICENSE)：第 2 节的排除范围、TDM 声明、下游约束、终止条款（2026-12-20 核）
- [GitHub API — repos/the-shop/mitnc](https://api.github.com/repos/the-shop/mitnc)：创建于 2026-12-19T13:24:49Z，3,918 star、106 fork（2026-12-20 核）
- [Anthropic — Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research)，2026-12-18：下一代 Opus 起拦截预训练研究，内部研究模型不受限
- [Hacker News 讨论，item 50966598](https://news.ycombinator.com/item?id=50966598)：1,809 分、427 条评论（2026-12-20 核）
- [Open Source Definition 第 5 条](https://opensource.org/osd)：不得歧视特定个人或团体
- [Poixe AI](/blog/posts/zh/openrouter-vs-poixe-ai-2026/) · [模型列表](https://api.poixe.com/v1/models)（186 个 ID，2026-12-20 核）· [价格](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）
