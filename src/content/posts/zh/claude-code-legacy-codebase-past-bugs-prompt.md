---
title: "Claude Code 大型遗留项目怎么用：让 AI 复盘全部历史 Bug 的提示词，实测 60 个老 Bug 只多逮 2–4 个（2026）"
pubDatetime: 2026-12-28T01:15:00Z
modDatetime: 2026-12-28T01:15:00Z
description: "Claude Code 作者 Boris Cherny 的提示词：让 Agent 翻遍仓库历史，为每个历史 Bug 补上能拦住它的检查。两个人真跑了：一个把覆盖率从 69% 提到 77%，另一个把 60 个真实老 Bug 放回去重跑，原始代码 32 个，Codex 版 36 个，Claude Code 版 34 个。附提示词、分数口径与为什么 90% 达不到。"
tags: [claude-code, codex-cli, coding-agents, workflow, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-cover.png"
---

![Sulat 2026-12-28 的实测文章页面：Boris Cherny 给老代码库的那条提示词，在 Codex 与 Claude Code 上各跑一遍](../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-cover.png)

*news.sulat.com/2026/12/28/cherny-past-bugs-prompt，2026-12-28 抓取：作者 JP Caparas 在一个 7 年历史的记账 App 上实跑，并用 120 个真实 Bug 打分。*

**Claude Code 跑大型遗留项目**是所有人都在问、却很少有干净数字的场景。2026 年 12 月 26 日，Claude Code 作者 Boris Cherny 在一个「哪些大活值得交给 Agent」的讨论下回了一条被他称为「1b」的提示词——它火起来的原因是要求高得离谱：把项目历史上每一个 Bug 都翻出来，然后补上能拦住它们的检查。

## 那条提示词

```text
Look at every past bug and regression, and implement the ci checks that
would have prevented them. Prefer simple checks like using types and lint
rules where possible. Make sure your fixes are robust and won't quickly
regress as the codebase evolves. Hill climb until you find the guardrails
that would have prevented 90% of past breakages.
```

Cherny 在同一条帖子里的补充才是诚实的那部分：「Claude 很难冲到 90%，但在 Claude Code 自己的代码库上挂机跑一夜，30–40% 还是轻松做到的。」所以 90% 是给它爬坡的目标，不是承诺。

## 第一个公开结果：69% → 77%

产品设计师 Vivian Cromwell（前 Google）当晚就拿去跑了一个「每次修复都自带测试」的项目，回报说历史 Bug 的覆盖率从 **69% 提到 77%**，新增 **18 条检查**。其中一条新检查在合并前就抓出了另一条新检查里的错误——这大概正是护栏该有的样子。

## 一次独立的对照实验

12 月 28 日，Sulat 的 JP Caparas 发了一个更严格的版本。对象是开源记账 App Actual Budget：公开历史从 2019 年开始，**5,600 多次提交、2,200 多个代码文件**，大部分代码已经开了严格类型，自己还有 13 条 lint 规则和一大套测试。作者把时钟冻结在 **2026 年 10 月 31 日**，并封掉 GitHub，让两个 Agent 都看不到 11–12 月的修复。

| | Codex（GPT-6.3 Astra） | Claude Code（Opus 5.6） |
|---|---|---|
| 耗时 | 45 分钟 | 3 小时出头 |
| 改动文件 | 45 个 | 315 个（其中约 230 个只是删掉了关闭严格类型的注释） |
| 做了什么 | 给共享核心补测试；日历测试同时在纽约和奥克兰时区跑 | 全量开严格类型、新增 8 条 lint 规则、不变量属性测试、978 次点击的浏览器机器人 |
| 自报成绩 | 92 个选定核心回归里抓到 84 个（91%），承认无法证明全仓 90% | 放回 347 个历史 Bug，抓到 55 个（16%），并自称「这个数字还有点虚高」 |

两个头条数字（91% 和 16%）不能直接比：Codex 用的是自己挑的核心子集，还把原本就有的测试算进来了；Claude 用的是全 App 的 Bug，只算自己新增的检查。于是作者做了个中立测试：**随机挑 60 个老 Bug，一个个放回代码**，三份代码分别跑。

| 代码版本 | 60 个老 Bug 抓到的数量 |
|---|---|
| 原始版本（没跑 Agent） | 32 |
| 加了 Codex 的检查 | 36 |
| 加了 Claude Code 的检查 | 34 |

Codex 多抓的 4 个全对；Claude 多抓的 2 个，报警的是同一段代码里的别的问题。至于 **11–12 月才修好的 60 个 Bug**——两个 Agent 都没见过的——新检查一个都没响。这个结果最值得记住：新检查落地前必须是通过状态，所以只要 Agent 写检查时没撞见那个活 Bug，它就会一直沉默。

![Sulat 的柱状图「一条检查能抓多少 Bug」：通用检查约 40%、脚本化浏览器测试约 20%、找不到合理检查的约 30%（Claude Code 读完 1,523 个历史 Bug 后的估计）](../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-2.png)

*同一篇实测里的图：Claude Code 把 1,523 个真实历史 Bug 按「什么能拦住它」分了类。*

## 真正值回 token 的部分

两个 Agent 都挖出了**没人报过的活 Bug**，项目后来确实都修了：Windows 风格空行导致银行账单导入失败（Codex 自己顺手修了）、只有空格的行同样导入失败、报表页永远转圈、把预算设成 6 或 12 个月均值时数字还没存就提示完成、筛选器里一个 `%` 会匹配所有内容（以上 Claude Code）。6 个里 5 个在 12 月 3–16 日被项目修掉；剩下一个——时区在 UTC 以西时日程可能起始日算错，Codex 发现——到 12 月 26 日仍存在。

这里还有一个关于严格类型的警示。一次性开严格类型会冒出大约 **3,500 个错误**，于是 Claude 把它们全丢进一个「只许减少的老错误清单」。清单里有两行其实是真 Bug：删除路径里少写了一个 `await`，以及某个银行导入会把缺失金额变成 0.00。Bug 躺在清单里，检查自然是绿的。

## 为什么 90% 达不到

很多 Bug 是「合法代码干错事」：意大利语下菜单太窄、按钮显示错词。Claude 读完 1,523 个历史 Bug 后的拆解是：约 **40%** 能靠通用检查（类型、规则、自动生成的测试）拦住，约 **20%** 每条需要一个脚本化浏览器测试，约 **30%** 压根找不到合理的自动检查。这和更早的研究对得上：2017 年有研究拿了 400 个真实 JavaScript Bug，结论是加类型只能拦住 **15%**；2018 年一项研究把三种 Bug 查找器跑在 594 个 Java Bug 上，加起来找到 **27** 个。

## 想跑的话，怎么少浪费一夜

- 用在合适的地方：**历史长、测试薄**的仓库。每次修复都自带测试的项目，便宜的果子早被摘完了——光靠这个习惯，原始代码就抓住了 32/60 个老 Bug。
- **先看活 Bug 清单**，它比分数值钱。
- **问清楚分数怎么算的**，并且自己动手把老 Bug 放回去验。
- **把改动拆开**：315 个文件没人能一次评审完。
- 可以加上 Sulat 建议的几句：先扣下最近两个月的修复不看，每条检查都要演示「放回旧 Bug 变红、修好变绿」，只统计现有检查漏掉的 Bug。

用 **Poixe AI** 跑这套流程，接线方式不变：Claude Code 设 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不带 `/v1`）加 Poixe 令牌；Codex CLI 用 OpenAI 兼容 base `https://api.poixe.com/v1`。2026-12-28 查到目录里 **188 个模型 ID**，按平台 8.0 折计费、$5 起充：Opus 5.6 折后 **$3.20 / $16** 每百万 in/out（官方 $4 / $20），Sonnet 5.6 **$1.60 / $8**，Codex 那边 GPT-6.3 Astra **$6.40 / $32**（官方 $8 / $40）。Opus 跑几个小时就是几百万 token，预算要有数。另外长任务会吃订阅的每周额度：实测里两个 Agent 都跑在订阅上，Cherny 说他们「整周拿个人 Ultra 套餐折腾」也没跑到上限。

## 参考来源

- [Boris Cherny 的 X 帖子（2026-12-26）：提示词 1b 与 30–40% 那句补充](https://x.com/bcherny/status/2136639215517786301)
- [Sulat：Boris Cherny 给老代码库的提示词，在 Codex 与 Claude Code 各跑一遍（2026-12-28）](https://news.sulat.com/2026/12/28/cherny-past-bugs-prompt)
- [Vivian Cromwell 的结果（69% → 77%，18 条新检查）](https://x.com/viviancromwell/status/2136687102658220108)
- To Type or Not to Type（Gao, Bird & Barr, 2017）；How Many of All Bugs Do We Find?（Habib & Pradel, 2018）——经 Sulat 转引
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格表](https://backend.poixe.com/api/tool/price_v2)（2026-12-28 查询，188 个 ID）；[poixe.com/pricing](https://poixe.com/pricing)
