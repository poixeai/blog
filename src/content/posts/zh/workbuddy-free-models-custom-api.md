---
title: "腾讯 WorkBuddy 三款模型限免到 1 月 14 日：DeepSeek-V4.1-Flash、GLM-5.3-Flash 免费规则、API 价格与自定义模型接 Poixe（2026-12）"
pubDatetime: 2026-12-31T09:30:00Z
modDatetime: 2026-12-31T09:30:00Z
description: "腾讯 WorkBuddy 12 月 31 日宣布 DeepSeek-V4.1-Flash、GLM-5.3-Flash 限免至 2027 年 1 月 14 日，Hy4.1 flash 限免至 1 月 31 日：每日赠送额度、官方 API 价格、Poixe 8 折价，以及把 WorkBuddy 自定义模型指向 api.poixe.com 的填法。"
tags: [workbuddy, tencent, api-pricing, free-models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/workbuddy-free-models-custom-api-cover.png"
---

![WorkBuddy 官网首页，2026-12-31 截图](../../../assets/images/blog/workbuddy-free-models-custom-api-cover.png)

*截图：workbuddy.cn 首页，2026-12-31，「腾讯出品的全场景 AI 办公工作台」。*

12 月 31 日中午，腾讯 WorkBuddy 宣布把 **DeepSeek-V4.1-Flash、GLM-5.3-Flash 拉进限免**，一直到 **2027 年 1 月 14 日**；原本在免的 **Hy4.1 flash** 延长到 **1 月 31 日**。IT之家 11:40 的稿子是这轮消息的源头，WorkBuddy 官方文档的「内置模型」表里也已经列上这三款。

公告写得短，数字给得少。已经确认的是：WorkBuddy 个人版、企业旗舰版全量开放，企业专享版「稍后上线」；12 月 31 日至 1 月 14 日**每日赠送免费额度**，订阅用户配额更高；**没有公布具体 token 数**。客户端模型列表里，这三款统一打「限时免费」标签。

## 免的是 App 额度，同一模型的 API 多少钱

先把两件事分清楚：WorkBuddy 里的限免，和这两家官方 API 的价目表没关系。下面是 12 月 31 日 17:00 抓的官方价，以及 Poixe 上的模型 ID 和 8 折价。

| 模型 | WorkBuddy 限免到 | 官方 API 价（每百万 token） | Poixe 模型 ID 与 8 折价（每百万） |
|---|---|---|---|
| DeepSeek-V4.1-Flash | 2027-01-14 | 高峰 $0.30 输入 / $1.20 输出；空闲 $0.15 / $0.60；缓存命中 $0.006 / $0.003 | `deepseek-flash`：高峰 $0.2388 / $0.9552，空闲 $0.1194 / $0.4776 |
| GLM-5.3-Flash | 2027-01-14 | ¥0.8 输入 / ¥2.8 输出；缓存命中 ¥0.23 | Poixe `/v1/models` 里没有（当天 188 个 ID 逐个 grep 过） |
| Hy4.1 flash | 2027-01-31 | 走腾讯云 TokenHub（另一套 key） | Poixe 里没有 |

DeepSeek 的数字取自官方 **Models & Pricing** 页（12 月 31 日读）。API 上模型名就是 `deepseek-flash`，现在实际服务的是 **DeepSeek-V4.1-Flash-1214**：1M 上下文、最多 384K 输出、支持图片输入、JSON 输出、工具调用，还能走 Responses API 和 Anthropic 格式端点，并发上限 2500。旧名字 `deepseek-v4-flash` 仍然收，按 Flash 价计费。

GLM 的数字取自智谱 **API 定价**页：`GLM-5.3-Flash` 输入 ¥0.8、输出 ¥2.8、缓存命中 ¥0.23，缓存存储限时免费，1M 上下文，输入支持图片、视频、文件和文本。

## 免费额度是 WorkBuddy 的，不是你 API Key 的

这一条最容易搞错。WorkBuddy 自己的文档写得很清楚：「自定义模型产生的全部费用（Token、订阅等）由您向第三方支付」。你把自家 key 填进 WorkBuddy，**不会**因此蹭到限免——它只是把你的输入转发到你配的那个服务；限免覆盖的是客户端里的内置模型条目。

这也**不是 API 降价**。DeepSeek 和智谱都没有在这里调价，限免只发生在 WorkBuddy 的赠送额度里。1 月 14 日窗口一关，内置条目回到正常计费。

## 把 WorkBuddy 的自定义模型指向 Poixe

WorkBuddy 支持在界面里管自定义模型，流程和同门 CodeBuddy 基本一样。按官方文档：

1. **设置 → 模型 → 自定义模型 → 添加模型**。
2. 提供商选 **自定义 / Custom**，填 **接口地址**、**API Key**、**模型名称**。
3. 接 Poixe：接口地址写 `https://api.poixe.com/v1/chat/completions`（Poixe 兼容 OpenAI 协议；Anthropic 格式的 base 是 `https://api.poixe.com`，不带 `/v1`），模型名称照 `/v1/models` 里的 ID 原样填，比如 `deepseek-flash`，Key 用你的 Poixe 令牌。
4. 按模型真实能力勾「工具调用 / 图片输入 / 推理模式」。`deepseek-flash` 按 DeepSeek 官方表，工具调用和图片输入都支持。
5. 如果你的地址是网关封装过的非标准路径，在高级配置里打开 **自定义协议**：跳过路径校验和自动补全，按你填的 URL 原样发请求。

两个坑：没填地址或没填 Key 的自定义模型在选择器里是灰的，硬发会报错误码 **4100**；配置（含 API Key）只存在本机 `workbuddy/models.json`，不上传。另外，之前在 `~/.codebuddy/models.json` 里配的模型，升级后仍会在界面里显示、可编辑。

我用 WorkBuddy 会走的同一个地址实测了一条（17:04 CST）：`POST https://api.poixe.com/v1/chat/completions`，`model: deepseek-flash`，返回 **HTTP 200**，响应里的 `model` 字段是 `deepseek-flash`，usage 为 `prompt_tokens: 33`、`completion_tokens: 8`。这只能说明路径和模型 ID 对得上，不等于把桌面客户端的完整流程跑通——客户端我没有实际点。

![WorkBuddy 文档「模型配置」页：自定义模型在界面里配置，配置存本地 models.json](../../../assets/images/blog/workbuddy-free-models-custom-api-2.png)

*截图：workbuddy.cn 文档「模型配置」，自定义模型的配置只存在本地 `workbuddy/models.json`。*

## 这笔「免费」账哪里容易算错

- **高峰和空闲差一倍。** DeepSeek 高峰是 UTC 01:00–04:00、06:00–10:00（周一到周五），也就是北京时间 9:00–12:00 和 14:00–18:00，空闲半价。上班干活基本都在贵的那一档。
- **中转的价格源比官方价低千分之五。** Poixe 价格源里 `deepseek-flash` 折前是 $0.2985 输入 / $0.005970 缓存 / $1.1940 输出，正好是官方 $0.30 / $0.006 / $1.20 的 99.5%。按 8 折那一列做预算，但别指望折前数字和厂商页面一分不差。
- **智谱价格页和它自己的 FAQ 不一致。** docs.bigmodel.cn 的定价表现在只显示标准价（¥0.8 / ¥2.8），open.bigmodel.cn 的问答里还写着「限时五折」（¥0.4 / ¥1.4）。以账单为准；第三方价格站记录价格卡片 12 月 6 日起就不再显示折扣。
- **模型下线自动切换不包括自定义模型。** WorkBuddy 文档说内置模型下线会自动切到同系列新模型；已添加的自定义模型不会被替换成默认模型。你钉死一个旧 ID，出问题得自己换。
- **每日额度没有公开数字。** 公告只写「每日赠送免费额度」，没有 token 数，跑长任务跑到一半没额度是没法预估的。

## 参考来源

- IT之家，「腾讯 WorkBuddy 推出 DeepSeek-V4.1-Flash、GLM-5.3-Flash 大模型限免活动」，2026-12-31 11:40 — https://m.ithome.com/html/1050193.htm
- WorkBuddy 官网 — https://www.workbuddy.cn/
- WorkBuddy 文档「模型配置」 — https://www.workbuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Model
- DeepSeek API 文档 Models & Pricing（2026-12-31） — https://api-docs.deepseek.com/quick_start/pricing/
- 智谱 AI 开放文档 API 定价（2026-12-31） — https://docs.bigmodel.cn/cn/guide/start/pricing
- 智谱 BigModel 定价页（GLM-5.3-Flash 问答） — https://open.bigmodel.cn/pricing?model=glm-5.3-flash
- Poixe `/v1/models`（188 个 ID）与价格源 `backend.poixe.com/api/tool/price_v2`，2026-12-31 17:00 CST — https://poixe.com/pricing
- Poixe 三种协议接入文档 — https://docs.poixe.com/
