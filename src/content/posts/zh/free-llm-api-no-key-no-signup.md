---
title: "不要 Key 也不要注册的免费 LLM API：实测 6 个端点，谁能真跑、限额多少（2026 年 12 月）"
pubDatetime: 2026-12-26T00:10:00Z
modDatetime: 2026-12-26T00:10:00Z
description: "2026-12-26 我们不带 Authorization、不注册账号、不绑卡，给 6 个公开端点发了一模一样的 chat 请求：5 个返回 200，1 个先列 34 个模型再回 401 要信用卡。附每个端点自报的每 IP 限额、第三方清单与 API 对不上的地方，以及这个月免费额度发生了什么变化。"
tags: [free-models, api, llm, openai-compatible, testing]
draft: false
ogImage: "../../../assets/images/blog/free-llm-api-no-key-cover.png"
---

![FLM 首页：免费的 OpenAI 兼容 chat completions API，每 IP 每分钟 60 次、每天 2 万次、每天 1000 万 token](../../../assets/images/blog/free-llm-api-no-key-cover.png)

*FLM 首页（2026-12-26 截图）：一个端点、不用账号、限额按 IP 算。来源：[flm.stonech.at](https://flm.stonech.at/)。*

「不用注册、不用 Key 的免费 LLM 端点」只有一个靠谱用途：在掏卡之前，先确认某个 SDK 或代理脚本能跑通。于是 **2026-12-26** 我们用一个 IP，往 6 个公开端点发了同一条请求——`Reply with exactly: PONG-1226`，`max_tokens: 32`——**全程没有 `Authorization` 头，也没有在任何一家注册账号**，然后把返回结果记下来。

5 个回了话。另外 1 个在不用鉴权的情况下能列出 34 个模型，但一个都不让跑。

## 实测记分表

限额一栏是端点自己或其官方文档在 2026-12-26 报出的数字，不是清单站写的。

| 端点 | Base URL | 不用 Key 能列出的模型 | 它自报的限额 | 我们的调用结果 |
|---|---|---|---|---|
| FLM | `https://flm.stonech.at/v1` | 1 个（`auto`） | 每 IP 60 次/分、2 万次/天、1000 万 token/天；输入 65,536 / 输出 8,192 | **200**，回复完全正确；6 个词的指令却计了 119 prompt tokens |
| APIsFreeLLM | `https://api.apisfreellm.com/v1` | 1 个（`free-ai`） | 每个地址每天 1 万次请求或 1000 万 token（先到为准），00:00 UTC 重置；32k 上下文 | **200**，回复正确；计了 740 prompt tokens |
| Free.ai | `https://api.free.ai/v1` | 14 个 id | 确认邮箱后 30,000 token/天（文档文案说这是匿名额度的 5 倍） | **200**，答对了——但返回的 `model` 字段是 `Qwen/Qwen3-30B-A3B-Instruct` |
| BlockRun | `https://blockrun.ai/api/v1` | 126 个条目，9 个标免费 | 免费模型约 10 次/分、100 次/时每 IP（第三方核对） | `nvidia/nemotron-3.5-lightning` **200**；32 个 token 全花在 `reasoning_content` 上，`content` 为空 |
| GrexLabs | `https://www.grexlabs.in/api/v1` | 304 个 id，30 个标免费 | 免 Key 每 IP 60 次/分、100 次/天 | **200**，但完全没按指令回答 |
| VLM Run | `https://gateway.vlm.run/openai` | 34 个 id（19 个支持纯文本） | 第三方说可匿名访问 | **401** `model_not_entitled`：「requires a credit card on file」 |

## 能跑的那些，质量如何

**FLM** 是这 6 家里最干净的。只有一个模型 id（`auto`），标准 OpenAI 兼容 `/v1/chat/completions`，限额直接写在返回 JSON 里：每分钟 60 次、每天 2 万次、每天 1000 万 token（按 IP），输入 64K、输出 8K。它会自己注入一段系统提示词——一句 6 个词的指令被记了 119 prompt tokens；首页也写明模型由服务端挑、你传的 `model` 会被忽略。接到 OpenAI SDK 里只是改一行 base URL。

**APIsFreeLLM** 的形态一样，注入的系统提示更长：一个 id（`free-ai`），每地址每天 1 万次请求或 1000 万 token，32K 上下文，答案最长 16,000 token，首页说服务器上跑的是个约 35B 的开源无审查微调模型。我们的回复是对的，但 6 个词的提问被记了 740 prompt tokens。

![APIsFreeLLM 首页标着「No API key needed」、OpenAI 兼容端点、32k 上下文、每天 1 万次请求](../../../assets/images/blog/free-llm-api-no-key-2.png)

*APIsFreeLLM 首页（2026-12-26）：「No API key needed」、32k 上下文、每天 1 万次请求。来源：[apisfreellm.com](https://apisfreellm.com/)。*

**Free.ai** 不带 Key 也能答，但返回体里露了个目录页没说的事：列表把 `auto` 标成「Qwen4 35B」，而补全响应里的 `model` 字段写的是 `Qwen/Qwen3-30B-A3B-Instruct`。文档说确认邮箱后每天 30,000 token，页面文案又说这是匿名额度的 5 倍——也就是匿名约 6,000 token/天。第三方文章说它有 577 个模型的目录，我们查的那天 `/v1/models` 只有 14 个 id，上下文全是 32,768，价格全写 0。

**BlockRun** 列了 126 个条目，其中 9 个标为免费（`nvidia/nemotron-3-super-120b`、`nemotron-3-ultra-550b`、`nemotron-3.5-lightning`、`minimax-m3.1-flash`、`poolside/laguna-xs-2.1`、`stepfun/step-5-preview`、`thinkingmachines/inkling-2-small` 等）。免费的不用 Key 就能调，付费的走 x402 用 USDC 结算。我们调 `nemotron-3.5-lightning` 返回 200，但 32 个输出 token 全用去思考了，`content` 是空的——「免费」不代表它会给短 `max_tokens` 优化。

**GrexLabs** 的免费池最大（304 个 id 里 30 个标免费，包括 `auto:free`、`deepseek/deepseek-v4:free`、`nvidia/nemotron-3-ultra-550b:free`），一个域名同时提供三种协议。文档写免 Key 是每分钟 60 次、每天 100 次每 IP。我们调 `auto:free` 拿到 200，但回了一句不相关的话，而不是要求的那串字符——拿来 curl 冒烟可以，指望它稳定输出就不行。

## 公开清单已经对不上的地方

- **VLM Run 目录能看，推理不能跑。** 不带鉴权 `GET /openai/models` 返回 34 个模型（19 个支持纯文本），所以清单站把它标成免 Key；但同一个不带 Key 的 `POST /openai/chat/completions` 回的是 **401**：「Model 'google/gemini-3.5-flash-lite' requires a credit card on file」。
- **清单站的模型数可能是官网文案，不是 API 返回的数。** Free.ai 的「577 个模型」和它自己 `/v1/models` 今天返回的 14 个对不上。
- **你要的模型不一定是回你的模型。** Free.ai 标 Qwen4 35B，补全里写的是 Qwen3-30B-A3B。
- **隐藏的系统提示词在吃你的免费额度。** 同一句 6 个词的请求，一家记 119 prompt tokens，一家记 740；按 token 计的每日上限算，这是几百次和几十次的差别。

## 这个月免费额度发生了什么

一个按厂商逐条复查的免费额度目录在 2026-12-22 报告：**Hetzner Inference API 的免费实验 12 月 8 日结束**，改成按 token 计费；**Hyperbolic** 和 **Arli AI** 被移出免费列表；**Inception Labs** 被列为已停服；**Cloudflare** 下架了 6 个旧模型；OpenRouter 又把免费清单重排了一遍（GLM 5.3、INTELLECT-4 这两个约 100 万上下文的进了免费池）。它新收录的免 Key / 免卡选项有：Vaaya（每天 20 万 token，但要求 GitHub 账号满 90 天）、GrexLabs、Plugsky、Hanzo（每天 50 次）和 OrcaRouter（每分钟 10 次、每天 50 次）。

这些端点的共同规律是：今天的免费额度只是「按 IP 给的临时配额」，不是合同。限额会变、模型会被换掉、端点会消失——Hetzner 按公告停了，但大多数都不会提前通知。

## 什么时候「带 Key 的免费额度」更省事

免 Key 很适合冒烟测试，其它场景都不合适：没有 Key 就没有你自己能查的用量记录，没有模型保证，没有支持，而且你整个办公室 NAT 后面都共用同一个配额桶。

想要一个 Key 加一张明确的配额表，[Poixe AI](https://poixe.com/pricing) 是另一种路子：2026-12-26 `/v1/models` 返回 **188 个模型 id**，免费页写约 **106 个免费模型**（覆盖率「57%+」），付费按官方价 0.8（八折），**5 美元起充**。它的免费额度把聊天模型和编程 Agent 分开算——免费页列了「大杯」「小杯」两档聊天配额，以及 CLI2API 给 Claude Code（Anthropic Messages，每天 200 次）和 Codex（Responses，每天 1,000 次）的额度，单次输入上限 4,000 token。这比 FLM 的每天 1000 万 token 严得多，换来的是 Key、模型清单和两个协议入口：OpenAI 兼容客户端用 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`。免 Key 的用来验证接线，要那个模型明天还认得你就用带 Key 的。

## 参考来源

- FLM 首页与 `/v1/models` 的 rate_limit 字段（60/分、2 万/天、1000 万 token/天、输入 64K、输出 8K），2026-12-26 查：https://flm.stonech.at/ · https://flm.stonech.at/v1/models
- APIsFreeLLM 首页与 `/v1/models`（每地址每天 1 万次请求或 1000 万 token）：https://apisfreellm.com/ · https://api.apisfreellm.com/v1/models
- Free.ai 文档（确认邮箱后每天 30,000 token；匿名额度为其五分之一）：https://free.ai/docs/
- BlockRun `/v1/models`（126 个条目，9 个标免费），2026-12-26 查：https://blockrun.ai/api/v1/models
- GrexLabs 文档（免 Key 60 次/分、100 次/天每 IP）与 `/api/v1/models`（304 个 id，30 个免费）：https://www.grexlabs.in/docs · https://www.grexlabs.in/api/v1/models
- VLM Run 网关 `/openai/models`（34 个 id）与 chat 接口的 401，2026-12-26 查：https://gateway.vlm.run/openai/models
- free-llm.com《Free LLM APIs in December 2026: What Changed》（2026-12-22 复查）：https://free-llm.com/guides/free-llm-apis-december-2026-what-changed
- dev.to《8 No-Signup, No-Key Free LLM APIs Tested (Late 2026)》（第三方限额与 577 模型说法）：https://dev.to/kiyoru365/8-no-signup-no-key-free-llm-apis-tested-late-2026-live-http-200-benchmarks-rate-limits-and-3ipo
- Poixe AI 免费额度与价格：https://poixe.com/products/free · https://poixe.com/pricing · https://api.poixe.com/v1/models
