---
title: "Codex for OSS 怎么申请：开源维护者免费领 6 个月 ChatGPT Pro，API 额度最高 $25,000（2026）"
pubDatetime: 2026-12-20T06:30:00Z
modDatetime: 2026-12-20T06:30:00Z
description: "OpenAI 的 Codex for Open Source 计划：核心维护者申请可拿 6 个月含 Codex 的 ChatGPT Pro、按项目审核的 Codex Security 和独立申请的 API 额度（单项最高 $25,000）。申请条件、表单字段、条款红线，以及它不包含什么。"
tags: [codex, open-source, chatgpt-pro, free-tier, openai]
draft: false
ogImage: "../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-cover.png"
---

![OpenAI Codex for Open Source 官方横幅](../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-cover.png)

*Codex for Open Source 官方申请页的横幅图（2026-12-20 抓取）。*

OpenAI 有一个很多开发者不知道的福利计划：**Codex for Open Source（Codex for OSS）**。只要你是公开仓库的核心维护者，就可以申请 6 个月含 Codex 的 ChatGPT Pro、按情况开放的 Codex Security，以及给维护自动化用的 API 额度。滚动审核，没有公布截止日期。这个计划 2026 年 9 月续期过一次：名额从 5,000 翻倍到 10,000，套餐换成 $100 档 Pro；到 12 月仍在开放申请。

下面把官方页面的内容拆开讲：到底给什么、谁会被挑中、怎么填表、条款红线在哪，以及它**不**包含什么。事实全部对照官方页面核对于 2026-12-20。

## 到底给什么

来自官方 Codex for Open Source 页面：

| 权益 | 内容 | 是否自动给 |
|---|---|---|
| ChatGPT Pro（含 Codex） | 6 个月，用于日常写码、Issue 分类、PR 审查、发版等维护工作 | 入选维护者直接给 |
| Codex Security | 对需要深度安全排查的仓库开放更深的安全覆盖 | 有条件，逐案审核 |
| API 额度 | 来自 Codex Open Source Fund，用于 PR 审查、维护自动化、发版流程 | 单独审核，按项目给 |

有两点要特别划重点。第一，API 额度和 Codex Security 属于**可选附加权益**，不会跟着 Pro 一起打包发放——官方条款写明 OpenAI 会单独批准，可能还要补材料和资格核验。第二，API 额度不是从 Pro 订阅里出的，而是来自 **Codex Open Source Fund**：一个已经跑了一年多的 100 万美元基金，**单个项目最高 $25,000 API 额度**，有单独的申请表单。

## 哪些人适合申请

OpenAI 的原话是：如果你是核心维护者、或者手里有被广泛使用的公开项目，就申请；哪怕项目不完全符合标准，只要在生态里确实被依赖，也鼓励提交并写明理由。

- **没有公布 Star 门槛。** 审核看的是仓库使用量、生态重要性、持续维护的证据（PR 审查、Issue 分流、发版管理）以及你在仓库里的权限。
- **主要维护者或核心维护者**——表单里要你二选一。
- **可以替别人提名。** 官方说明既能为自己的项目申请，也能提名别的维护者。
- **滚动审核。** 入选者会收到邮件通知，不用等某个统一日期。

## 怎么申请

表单位于 [openai.com/form/codex-for-oss/](https://openai.com/form/codex-for-oss/)，要填的东西不多：

1. 名、姓
2. 邮箱——必须和你 ChatGPT 账号绑定的邮箱一致
3. 公开主页链接（比如 GitHub 个人页；记得把可见性设为公开）
4. 公开仓库链接（仓库必须是公开的）
5. 你的角色：主要维护者还是核心维护者

提交即视为同意 Codex for Open Source Program Terms。条款建议先看一遍：权益仅限本人使用、不可转让、没有现金价值，禁止出售、共享或用多个账号重复领取；核验阶段 OpenAI 可能会要求身份或仓库控制权证明；Codex Security 权限只能用于你自己拥有、维护或获得明确授权的仓库。

如果项目需要 API 额度来跑 Codex 驱动的 PR 审查或发版自动化，可以另外去填 [Codex Open Source Fund 申请表](https://openai.com/form/codex-open-source-fund/)，最高 $25,000 的额度走这条线。

![OpenAI Developers 的 Codex for Open Source 官方页面：计划包含什么、谁应该申请](../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-2.png)

*OpenAI Developers 的 Codex for Open Source 页面（2026-12-20 截图）：三项权益与「谁应该申请」的原文。*

## 它不包含什么

- **不是免费 API Key。** 那 6 个月是含 Codex 的 ChatGPT Pro 订阅；用你自己的 API Key 跑 Codex CLI，费用照样记在 API 账户上。
- **和 ChatGPT Pro 自带的 API 额度是两码事。** 符合条件的 Pro / Business 订阅每月能领 $100–$500 的 API 额度，但 OpenAI 文档写得很清楚：这笔额度**不覆盖用 API Key 跑 Codex**，也不会提高你登录态下的 Codex 用量上限。
- **不绑工具。** 官方明确说开发者想用哪个工具就用哪个——点名了 Codex、OpenCode、Cline、pi、OpenClaw——这个计划支持你在这些工具里干活，不强制用某一家的 CLI。

## 不够格，或者等不及

同样的工具接任何 OpenAI 兼容端点都能跑。在 [Poixe AI](/blog/posts/zh/openrouter-vs-poixe-ai-2026/) 上，一个 Key、一个 base URL（`https://api.poixe.com/v1`）后面是 186 个模型 ID，按官方价 8 折计费、$5 起充，Claude、Gemini、GPT、DeepSeek 同一张账单，还有大约 106 个免费模型可以先拿来把自动化跑通再花钱。对维护者机器人（自动审 PR、分流 Issue）这种用法，一个便宜默认模型加一个旗舰 fallback，一个月通常比一份 Pro 订阅还便宜。

## 参考来源

- [Codex for Open Source — OpenAI Developers](https://developers.openai.com/community/codex-for-oss)：三项权益、支持的工具、谁该申请（2026-12-20 核）
- [Codex for Open Source 申请表单](https://openai.com/form/codex-for-oss/)：字段、滚动审核、可提名他人、申请对象（2026-12-20 核）
- [Codex Open Source Fund](https://openai.com/form/codex-open-source-fund/)：100 万美元基金、单项最高 $25,000 API 额度（2026-12-20 核）
- [Codex for Open Source Program Terms](https://developers.openai.com/codex/codex-for-oss-terms)：权益仅供本人、不可转让；核验；Codex Security 适用范围（2026-12-20 核）
- [API credits for ChatGPT subscribers — OpenAI Developers](https://developers.openai.com/api/docs/guides/chatgpt-api-credits)：Pro/Business 额度表，以及「不覆盖 API Key 跑 Codex」的说明（2026-12-20 核）
- [Charlie Marsh 在 X 的帖子，2026-09-15](https://x.com/charliermarsh/status/2099965140233847246)：计划续期、换 $100 Pro、名额 5,000 → 10,000
- [Poixe AI 文档 — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [模型列表](https://api.poixe.com/v1/models)（186 个 ID，2026-12-20 核）· [价格](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）
