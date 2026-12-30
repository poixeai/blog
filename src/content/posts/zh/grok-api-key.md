---
title: "Grok API key 怎么申请：console.x.ai 建 Key、api.grok.com 新地址与 grok-4.7 价格（2026 年 12 月）"
pubDatetime: 2026-12-30T07:20:00Z
modDatetime: 2026-12-30T07:20:00Z
description: "Grok API Key 还是去 console.x.ai 建，但文档已经搬家：docs.x.ai 现在 301 跳到 docs.grok.com，文档里公司名改叫 SpaceXSI，示例里的 base URL 全部换成 https://api.grok.com/v1。本文给出完整申请步骤、grok-4.7 全部价格行，以及官方价 8 折的一站式接法。"
tags: [grok, xai, api-key, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-api-key-cover.png"
---

![Grok API 文档 Quickstart 页：第 1 步在 console.x.ai 注册 SpaceXSI 账号，第 2 步生成 API key，第 4 步用 grok-4.7 发第一条请求](../../../assets/images/blog/grok-api-key-cover.png)

*2026 年 12 月 30 日截取的 docs.grok.com Quickstart 页。文档里公司名写作 SpaceXSI，控制台仍然是 console.x.ai。*

搜「Grok API key」搜到旧教程的话，有两处已经和官网对不上了。2026 年 12 月，`docs.x.ai` 开始 301 跳转到 **docs.grok.com**，文档里把公司写作 **SpaceXSI（xAI）**，所有代码示例的 base URL 都换成了 **`https://api.grok.com/v1`**。Key 本身的申请入口没变，仍然是 **console.x.ai**。

下面是从注册到跑通 `grok-4.7` 的完整步骤、官方价目表，以及走中转按 8 折买同一个模型时要留意的地方。

## Grok API key 在哪里建

docs.grok.com 的 Quickstart 只列了四步，前两步要开浏览器：

1. **在 console.x.ai 注册账号**并充值额度。文档里产品名是 SpaceXSI，控制台域名还是 x.ai。
2. **在 API Keys 页面生成 Key**（`console.x.ai/team/default/api-keys`），然后导出环境变量：

```bash
export XAI_API_KEY="your_api_key"
```

3. **装 SDK。** xAI 自家的库现在是 `@grok/sdk`（JavaScript）和 `xai-sdk`（Python）；想继续用 OpenAI SDK，把 `base_url` 改掉即可。
4. **发第一条请求**，走 Responses API：

```bash
curl https://api.grok.com/v1/responses \
  -H "Authorization: Bearer $XAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","input":"Fix this function and explain the bug"}'
```

## 新地址 api.grok.com，旧地址 api.x.ai 还能通

截至 2026 年 12 月 30 日，两个域名都在服务。用假 Key 分别请求 `api.grok.com/v1/models` 和 `api.x.ai/v1/models`，都返回 HTTP 400，报错正文完全一样：`Incorrect API key provided. You can obtain an API key from https://console.x.ai.`（12 月 30 日实测）。也就是说写死 `api.x.ai` 的老脚本今天不会挂，但官网示例、SDK 默认值和文档都已经切到 `api.grok.com`，新代码直接写新域名。

计费是预充值制：控制台先买 credits，可以开自动充值（每次最低 **5 美元**）；如果「月结开票额度」保持默认的 **$0**，余额一清零请求就被拒。月结开票默认关闭，要联系销售开通。银行转账要 2–3 个工作日到账；印度发卡的卡只能走 Guest Checkout。

## grok-4.7 多少钱

定价页（12 月 30 日读取）很短，可以直接列全。每一档都有一个 **20 万 prompt token 的长上下文悬崖**：请求一达到 200k，整条请求的所有 token 都按高价计费，不是只算超出部分。

| 模型 | 上下文 | 输入 / 百万 | 缓存输入 / 百万 | 输出 / 百万 | ≥200k prompt |
|---|---|---|---|---|---|
| grok-4.7 | 500k | $2.00 | $0.50 | $6.00 | $4.00 / $1.00 / $12.00 |
| grok-4.6 | 500k | $2.00 | $0.50 | $6.00 | $4.00 / $1.00 / $12.00 |
| grok-4.5 | 500k | $2.00 | $0.30 | $6.00 | $4.00 / $0.60 / $12.00 |
| grok-4.3 | 1M | $1.25 | $0.20 | $2.50 | $2.50 / $0.40 / $5.00 |

另外还有四条加价/折扣规则：

- **Batch API 打 8 折**（标准价基础上省 20%），grok-4.7、4.6、4.5、4.3 都适用，一般 24 小时内返回，请求不计入速率限制。
- **Priority 优先处理是 2 倍价**。
- **美国区域端点按全球价 1.1 倍**计费。
- **Grok 4.7 Fast** 是同一模型跑在更快的基建上，价格是标准价的 2 倍（长上下文 1.5 倍），但**不在公开 API 上**，只在 Grok Build 里按套餐计费。

图像、视频、语音各有各的计量：`grok-imagine-image-2.0` 从 1K-Low 的每张 $0.04 到 2K-Medium 的 $0.08，视频每秒 $0.020–$0.080，`grok-voice-3.0` 语音对语音每分钟 $0.08，语音转文字 REST 每小时 $0.10、流式 $0.20，文字转语音每百万字符 $15。服务端工具按次计费：网页搜索、代码执行每 1000 次 $5，X 搜索每 1000 条帖子 $5。

## 有没有免费的 Grok API key

截至 2026 年 12 月 30 日，官方定价页没有列任何免费 API 额度，文档只讲预充值；唯一提到免费层的是 Grok Build 套餐，而它的免费层明确**不含** Grok 4.7 Fast。所以搜到的「免费 Grok API key」页面，要么是 Grok App（不是 API），要么是第三方转售。

## 一个 Key 按 8 折用

Poixe AI 的 `/v1/models` 里同样有 `grok-4.7`（12 月 30 日共 188 个模型 ID），价格数据在 xAI 官方价基础上打 8.0 折：

| 渠道 | 输入 / 百万 | 缓存 / 百万 | 输出 / 百万 |
|---|---|---|---|
| xAI 官方原价 | $2.00 | $0.50 | $6.00 |
| Poixe（8.0 折） | $1.60 | $0.40 | $4.80 |

OpenAI 兼容地址是 `https://api.poixe.com/v1`；给 Claude Code 用的 Anthropic 风格地址是 `https://api.poixe.com`，不带 `/v1`。最低 5 美元起充。两点要说清楚：Poixe 的价格表每个模型只列一档，xAI 那个 ≥200k 长上下文翻倍没有单独列出来，长请求建议自己看账单核对；8 折只覆盖它列出的文本模型，xAI 的图像、视频、语音计量在 Poixe 的 `/v1/models` 里没有对应模型。

## 文档里的两个坑

- **会跳转的文档站。** `docs.x.ai/docs/...` 现在 301 到 `docs.grok.com/developers/...`，收藏的深链会落到新路径上；老教程里写死的 `api.x.ai` 也已经是官网不再印的域名。任意文档页在 URL 后加 `.md` 就能拿到 Markdown 原文，拿它和教程逐行对最省事。
- **限速斜坡会回 429。** 12 月的 release notes 新增了一类失败：某个模型请求量突然暴涨会返回 `429`，错误码 `slow_down`。这是 ramp limit，不是余额不足。

![docs.grok.com 定价页：grok-4.7 输入 $2.00、缓存输入 $0.50、输出 $6.00，超过 200k prompt 后为 $4.00 / $1.00 / $12.00](../../../assets/images/blog/grok-api-key-2.png)

*2026 年 12 月 30 日截取的 docs.grok.com 文本 API 价格表。右侧长上下文两列只在 prompt 达到 200k token 时生效。*

## 参考来源

- [Grok API Quickstart](https://docs.grok.com/developers/quickstart) 与 [Get started 总览](https://docs.grok.com/overview)（docs.grok.com，2026-12-30 读取）
- [Grok API 定价页](https://docs.grok.com/developers/pricing) 与 [Release notes](https://docs.grok.com/developers/release-notes)
- [管理账单](https://docs.grok.com/console/billing)：预充值、$5 自动充值、月结开票
- [grok.com/product/api](https://grok.com/product/api) 官方产品页与 og:image
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与价格数据 `backend.poixe.com/api/tool/price_v2`（2026-12-30 核对：188 个模型 ID，grok-4.7 为 8.0 折）
- [Poixe AI 定价](https://poixe.com/pricing) · [Poixe 文档](https://docs.poixe.com)
