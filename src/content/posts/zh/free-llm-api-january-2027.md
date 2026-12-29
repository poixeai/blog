---
title: "免费 LLM API 还能用几天：Sybil 71 个开源模型、AMD Token Factory 18 个模型，1 月 2 日之后怎么办"
pubDatetime: 2026-12-29T12:30:00Z
modDatetime: 2026-12-29T12:30:00Z
description: "两个还在开放的免费 OpenAI 兼容 API：Sybil 的 71 个开源模型免费用到 2027 年 1 月 1 日 9:00（太平洋时间），AMD 中国站 Token Factory 按每日 pts 额度免费调 18 个托管模型。截止时间、base URL、模型 ID 和几个坑，一次说清。"
tags: [free-api, api-gateway, openrouter-alternative, pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/free-llm-api-january-2027-cover.png"
---

![Sybil 定价页：Usage is free until January 1, 2027 at 9:00 AM Pacific Time，之后 Starter $20、Pro $100、Max $200](../../../assets/images/blog/free-llm-api-january-2027-cover.png)

*Sybil 定价页（2026-12-29 截图）：免费到 2027 年 1 月 1 日 9:00（太平洋时间），之后没有免费档。*

这周还能用的免费 OpenAI 兼容 API 有两个，而且都卡在元旦前后到期或变规则。一个是 Sybil，整个开源模型目录在 1 月 1 日前都是 $0；另一个是 AMD 中国站的 Token Factory，按每天的点数（pts）额度免费调 18 个托管模型，不用开 GPU 实例，也不用绑卡。

下面把两家的截止时间、确切地址、模型 ID 和该注意的坑列清楚。

## 两家放在一起看

| | Sybil | AMD Token Factory |
| --- | --- | --- |
| 给什么 | **71 个模型在线**，另有 3 个 coming soon；每一行价格都是 `Free` | AMD 中国站控制台 18 张模型卡：**17 个带 Free 标**，1 个标 Fast（`Qwen3.8-Flash-Next`） |
| 何时结束 | **2027 年 1 月 1 日 9:00（太平洋时间）**，即北京时间 1 月 2 日 01:00 | AMD 页面没印截止日；第三方追踪站说新用户活动到 2027 年 1 月 3 日 |
| 结束之后 | 没有免费档：Starter $20、Pro $100、Max $200 每月，或 $10 起的预付费额度 | 免费档继续有每日额度，北京时间 0 点（UTC+8）重置 |
| 接口 | `https://api.hub.sybil.com/v1`（OpenAI 兼容） | `https://developer.amd.com.cn/radeon/api/v1`（OpenAI + Anthropic Messages） |
| 注册 | 账号 + `sybil.com/keys` 建 key，只显示一次 | AMD 中国站开发者账号，登录后才能看，key 以 `rc-` 开头 |

两家都是字面意义上的免费——不用绑卡——但都不是无限量，也都有附加条件，迁工作负载前先看清楚。

## Sybil 免费池里有什么

![Sybil 模型目录：71 models · 3 coming soon，每一行价格为 Free，状态分 Live 和 Checkpointed](../../../assets/images/blog/free-llm-api-january-2027-2.png)

*2026-12-29 的 Sybil 目录：71 个模型、3 个 coming soon，价格列全是 `Free`。*

目录里只有开源权重模型，默认按 Live 优先排序，主力现在都在线：

| 模型 | 参数 | 上下文 |
| --- | --- | --- |
| DeepSeek V4.1 Flash 1214 | 763B | 256K |
| GLM 5.3 Flash（Z.ai） | 321B | 256K |
| Nemotron 3.5 Super VL（NVIDIA） | 124B | 1M |
| Qwen3.6 35B A3B | 36B | 256K |
| Qwen3.8 27B | 28B | 256K |
| Gemma 4 26B A4B / 4 31B | 26B / 31B | 256K |
| MiniMax M3.1 Flash | — | 512K |
| Qwen3 8B | 8B | 40K |

其余是小号指令模型（Mistral Nemo、Phi-4-mini、gpt-oss 20B、Granite 4.2 3B）、视觉模型（Qwen3-VL 2B/4B、MiniCPM-V）、OCR（`dots.ocr`）以及几个标 18+ 的社区无审查微调。标 **Checkpointed** 的是被挂起释放 GPU 的，按站方说明首个请求会从快照唤醒，通常几秒。

## AMD Token Factory 里有什么

Token Factory 页面本身要登录 AMD 中国站才能看（提示「请登录后继续」），不带 key 请求 `GET /v1/models` 返回 `401 {"detail":"Login required"}`——这两点我在 2026-12-29 都实测过。页面上给的是各模型卡的价格，单位是 **pts**（用量单位，不是钱，也不是 Radeon Cloud 的积分）：

| 模型 | 标记 | 输入 /1M | 输出 /1M | 缓存读 /1M |
| --- | --- | --- | --- | --- |
| DeepSeek-V4.1-Flash | Free | 0.28 pts | 0.56 pts | 0.0056 |
| DeepSeek-V4-Flash | Free | 0.14 | 0.28 | 0.0028 |
| GLM-5.3-Flash | Free | 0.14 | 0.28 | 0.0028 |
| MiMo-V2.6-Flash | Free | 0.14 | 0.28 | 0.0028 |
| Hy4.1-flash | Free | 0.07 | 0.14 | 0.0014 |
| Qwen4-35B-A3B | Free | 0.035 | 0.07 | 0.0007 |
| Gemma-4-31B-IT | Free | 0.035 | 0.07 | 0.0007 |
| Qwen3.8-27B | Free | 0.035 | 0.07 | 0.0007 |
| Qwen3-Embedding-8B | Free | 0.035 | — | — |
| d3 / d3-flash / Clef | Free | 0.035 | — | — |
| Qwen3.8-Flash-Next | Fast | 0.03666 | 0.07333 | 0.00073 |

两个细节比表格重要。第一，`Qwen3.8-Flash-Next` 是唯一没有 Free 标的卡（写的是 Fast），别默认它在免费桶里就跑批处理。第二，三个分类器卡（`d3`、`d3-flash`、`Clef`）在退役名单上，社区追踪给出的时间是 2026-12-31 16:00 UTC，也就是北京时间 1 月 1 日 0 点。

调用写法，文档原样：

```bash
curl https://developer.amd.com.cn/radeon/api/v1/chat/completions \
  -H "Authorization: Bearer rc-..." \
  -H "Content-Type: application/json" \
  -d '{"model":"DeepSeek-V4-Flash","messages":[{"role":"user","content":"你好"}]}'
```

另外还有 Anthropic 兼容的 Messages 接口 `/radeon/api/v1/messages`（`x-api-key` 头），Claude Code 那类客户端指向这里。

## 几个坑

**1. Sybil 免费档有数据条款。** 它的计费文档写得很直白：「未付费的请求在免费活动期间可能被存储。」付费套餐卡上写的是「Your requests are not stored」。这周的实验如果涉及不方便贴到公开论坛的东西，要么等，要么别用。

**2. 免费档的 429 是共享限流。** Sybil 的错误文档专门列了免费账号相关的原因：`free_tier_rate_limit`、`free_tier_concurrency`、`free_tier_network_rate_limit` / `free_tier_network_concurrency`（同一网络下的免费账号共享额度），新账号还有 `free_tier_new_account_hold`、`free_tier_daily_tokens`、`free_tier_capacity_new_accounts`。AMD 文档同理：按账号和 key 分别限 RPM 和并发，每日按 pts 封顶，超了返回 `429` + `Retry-After`。第三方清单说 12 月 21 日起非活动期账号的基础档 RPM 从 20 降到 4，每日基础额度有人实测是 5 pts——按 5 pts 算，大概能跑 17.8M 输入的 DeepSeek-V4.1-Flash，或者 142M 的 Qwen4-35B-A3B。AMD 官方不给这个数，所以当量级看，别当承诺。

**3. 1 月 1 日之后 Sybil 完全没有免费档。** 额度用完的请求返回 `402`（`insufficient_balance` 或 `allowance_exhausted`）。套餐是倍数打包：$20 买 $60 用量（3 倍）、$100 买 $400（4 倍）、$200 买 $1,000（5 倍），每周最多用掉月度额度的三分之一，不结转。算下来 Starter 相当于列表价 33%，比多数中转站的折扣都狠——但前提是你真的在一个账单周期内用掉。

**4. AMD 免费档按官方条款是试用性质。** Radeon Cloud 文档写明 Token Factory 是免费试用和开发用途、不适合生产环境、禁止转售访问权限；只有中国站提供。应用得自己处理 `429` 退避，别指望 SLA。

## 同一个模型，三家三种写法

同一个开源模型，三个 ID：`DeepSeek V4.1 Flash 1214` 是 Sybil 的展示名（实际 id 去 `/v1/models` 拿）；AMD 写 `DeepSeek-V4.1-Flash`，精确大小写、不带构建号，所以 1214 构建得去掉后缀；Poixe 上是 `deepseek-v4-flash`。ID 一定从各家自己的 `/v1/models` 复制，别照抄文章——包括这篇。

## 不想被截止日牵着的话

Poixe AI 目前 **188 个模型里约 106 个免费**（免费页口径 57%+），其余按官方列表价 × 0.8 计费，$5 起充，一个 key 同时有 Chat Completions、Responses 和 Anthropic Messages 三种协议——OpenAI 形态的端点是 `https://api.poixe.com/v1`，Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`）。

| | Sybil（免费窗口） | AMD Token Factory | Poixe |
| --- | --- | --- | --- |
| 计费 | 1 月 1 日前 $0，之后 3–5 倍套餐 | 每日 pts 免费额度 | 官方价 × 0.8，无订阅 |
| 截止日 | 2027-01-01 9:00 PT | 活动据第三方到 1 月 3 日；d3 卡北京 1 月 1 日下 | 无 |
| 数据处理 | 未付费请求可能被存储 | AMD 试用条款 | 见自身文档 |
| 适合 | 这周免费试大号开源模型 | 国内不绑卡、接 Claude Code/OpenAI 客户端 | 活动结束后继续干活 |

免费周拿自己的 prompt 测模型没问题，只要把 endpoint 放进配置项——1 月 2 日改个环境变量就行，别写成重写代码。

## 参考来源

- Sybil 定价页与 `https://sybil.com/models`（71 models · 3 coming soon），2026-12-29 实查
- Sybil 文档：接口、错误码与 Billing & Credits（`docs.sybil.com/guides/billing`）
- AMD Radeon Cloud Token Factory 控制台 `https://developer.amd.com.cn/radeon/tokenfactory`（18 张模型卡、pts 计价、Anthropic Messages 示例），2026-12-29 实查；无 key 请求 `GET /v1/models` 返回 401
- Radeon Cloud 文档：Token Factory 用量限制、限流与使用条款
- 第三方：社区台账（FreeLLM-API-KeyHub，2026-12-12）、12 月 21 日 RPM 调整与 1 月 3 日活动截止说法（Lingliaome，2026-12-29）
- Poixe AI：`GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29）、`price_v2` 0.8 档、免费模型页
