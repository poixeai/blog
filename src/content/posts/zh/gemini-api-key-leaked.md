---
title: "Gemini API Key 泄露怎么办：403「reported as leaked」是什么意思、轮换顺序与防再泄露的设置（2026 年 12 月）"
pubDatetime: 2026-12-29T17:30:00Z
modDatetime: 2026-12-29T17:30:00Z
description: "Gemini 返回 403 PERMISSION_DENIED 并写着「Your API key was reported as leaked. Please use another API key.」，意思是 Google 已经把这把 Key 封了。本文讲它为什么是 403 而不是 401、Google 官方的四步泄露处理清单与删除后 30 天可恢复、Developer API 拿不到逐请求日志这件事，以及怎么用额度、过期时间、模型范围和限制项把下一次泄露的损失压到最小——Google 原生 Key 与中转令牌都讲。"
tags: [gemini, api-key, security, error-fix]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-key-leaked-cover.png"
---

![Google AI Studio 文档的「Leaked or blocked API keys」小节与 403 PERMISSION_DENIED 报错](../../../assets/images/blog/gemini-api-key-leaked-cover.png)

*Google 故障排查页里讲 403 的这一节，截于 2026-12-30。来源：aistudio.google.com/docs/troubleshooting。*

Gemini 的调用突然开始返回 `403 PERMISSION_DENIED`，正文是那句 **「Your API key was reported as leaked. Please use another API key.」**——这时候不用再排查了：Google 的系统已经在公开来源里发现了你的 Key，并把它在 Gemini API 上停用。这把 Key 不会恢复。

下面讲 Key 泄露之后到底处于什么状态，以及大多数教程跳过的部分：泄露之后你到底能查什么、查不到什么。

## 为什么是 403 而不是 401

Key 写错或无效是 400；Key 有效但项目有账单问题是账单错误。「reported as leaked」在 Google 的故障排查页里是单独一条，归在 *Leaked or blocked API keys* 下面，原因写在同一份文档里：

> We have identified a vulnerability where some API keys may have been publicly exposed. To protect your data and prevent unauthorized access, we have proactively blocked these known leaked keys from accessing the Gemini API.

也就是说，封禁是 Google 侧、自动的，触发条件是 Key 出现在了公开的地方——GitHub 仓库、截图、前端打包产物、粘贴出去的日志。要确认哪些 Key 被封、以及生成替代 Key，入口都是 Google AI Studio。

## 按这个顺序轮换

Google 的 API Key 文档给了一份四步泄露处理清单，顺序比步骤本身重要：

| 步骤 | 做什么 | 为什么是这个顺序 |
|---|---|---|
| 1 | 在 Google AI Studio 或 Cloud 控制台生成新的 Key | 得先有能用的 Key，再动旧的 |
| 2 | 把应用切换到新 Key 并部署 | 更新环境变量与密钥存储，确认流量正常 |
| 3 | 禁用或删除泄露的那把 Key | 文档写得很明确：新 Key 完全生效之前不要删旧 Key，避免服务中断 |
| 4 | 审计用量：账单报表 + AI Studio 与 Cloud 控制台的 API 用量 | 旧 Key 花掉的钱还是在你账上 |

第 3 步有个保险：Google Cloud 的 API Key 删除后 **30 天内**可以恢复（undelete）；过了 30 天就真没了。

## 事后能查到什么，查不到什么

这是预期最容易落空的地方。Gemini Developer API（`generativelanguage.googleapis.com`）只提供**聚合**的项目级与 Key 级用量指标——没有 Cloud Audit Logs 的 `DATA_READ` 类逐请求日志，没有调用方 IP（`callerIp`），Cloud Logging 里也没有 user-agent 之类的遥测。换句话说：你能看到用量发生了、花了多少钱，但看不到某一条请求是谁发的。如果确实需要逐请求审计日志、IAM 或 VPC Service Controls，Google 给的答案是换 Gemini platform API（`aiplatform.googleapis.com`）。

在 Developer API 上有三个地方值得看：

- **Billing → Reports**，按服务筛到 Gemini API、按 SKU 分组。能看出峰值形状和开始的日期。
- **AI Studio 的 Usage 页面**，按 API Key 分组。
- **「(unknown keys)」这一桶。** Google 匹配不到具名 Key 的请求会掉进这里：删除超过 30 天的 Key、创建时没填显示名的 Key、以及用 OAuth 等其他凭据发的请求。看到里面有记录，本身不等于被盗刷。

另外，**在 Cloud 控制台设置账单告警**——这是 Google 列在密钥管理最佳实践里的那条控制项，最好在收到 403 之前就配好。

## 让下一次泄露变便宜

2026 年 Google 一直在收紧「一把泄露的 Key 能干什么」。规则出自官方文档：

- **标准 Key 与 auth key。** 标准 Key 只标识项目、不标识调用者。自 **2026 年 5 月 28 日**起，AI Studio 新建的 Key 全部是 **auth key**：绑定一个 Google Cloud 服务账号，默认只限 Generative Language API（Gemini API），并且——文档原话——具备「fast-acting leaked key enforcement」（发现泄露后快速生效的封禁）。
- **不加限制的标准 Key 会被拒绝。** 加了显式限制的标准 Key 继续可用；从 **2026 年 5 月 7 日**起，长期无人使用的无限制 Key 会被标上 Blocked。
- **限制到只用 Gemini API：** 在 AI Studio 的 API Keys 页，鼠标悬停「Unrestricted」标签 →「Add restrictions」→「Restrict key」。这需要项目上的 `apikeys.keys.update` 权限。如果这把 Key 还给别的 Google API 用，就得去 Cloud 控制台限制——限制之后用它调 Gemini 会失败，需要另外建一把 Gemini 专用 Key。
- **来源限制**（IP 段、HTTP referrer、Android/iOS 应用 ID）能进一步限定这把 Key 能在哪里用。
- **生产环境绝对不要**把 Key 嵌进客户端代码，Google 的建议是走后端代理；本地用环境变量，生产用 Secret Manager。

顺手记一个时间坑：新建的 auth key **最长要 1 分钟才激活**。马上请求拿到 `401 UNAUTHENTICATED` 是正常现象，等一分钟再试。

## 走中转时，对应的那套开关

在 Poixe AI 这样的中转上（Anthropic Messages 走 `https://api.poixe.com`，OpenAI 格式走 `https://api.poixe.com/v1`），Google 的 Key 存在中转那边，不在你的应用里。你手里拿的是令牌，令牌自带一圈「损失范围」控制项：

| 控制项 | 作用 |
|---|---|
| 授权额度（USD） | 给这把令牌的预算上限；用完后该令牌自动禁用，账户余额不受影响 |
| 过期时间 | 临时测试设短一点 |
| 速率限制 | 单令牌限速（每 N 秒最多 M 次） |
| 模型限制 | 限定这把令牌能调哪些模型 |
| 禁用 / 删除 | 立刻停调；删除不可恢复 |

Poixe 自己也有防御性锁定。平台判断某把令牌有泄露风险时，返回的 `403` 的正文是系统生成的，不是上游厂商的：

```json
{"error":{"message":"Token locked due to a potential leak. Please generate a new token to continue. ...","type":"forbidden","source":"system"}}
```

只有被锁的那把令牌不能用——账户与余额不受影响，其它令牌照常工作。处理方法和 Google 那边同形：新建令牌、替换、删掉旧的。和 Gemini Developer API 不一样的是，中转保留了请求日志：`poixe.com/log` 保留**最近 3 天**已成功计费的请求，字段包括令牌名、请求模型与实际处理模型、token 数、费用、延迟，详情里还有请求来源信息（IP），并且可以按令牌名筛选。

![Poixe 文档「Token restrictions」：令牌的速率限制与模型限制](../../../assets/images/blog/gemini-api-key-leaked-2.png)

*Poixe 文档的令牌限制页，截于 2026-12-30：单令牌的速率限制与模型限制。来源：docs.poixe.com。*

## 速查表

| 现象 | 原因 | 处理 |
|---|---|---|
| `403 PERMISSION_DENIED`，「Your API key was reported as leaked」 | Google 在检测到公开暴露后封了这把 Key | 新建 Key、替换部署、删旧 Key、审计账单 |
| `403` 且带 `"source": "system"`、「Token locked due to a potential leak」 | 中转侧的防御性锁定 | 在控制台新建令牌；账户余额不受影响 |
| 刚建好 auth key 就 `401 UNAUTHENTICATED` | auth key 最长 1 分钟才激活 | 等一分钟重试 |
| `400`「API key not valid」 | Key 填错，或者环境变量里还是旧 Key | 检查 shell 或 `settings.json` 导出了哪一把 |

两边的规律是一样的：决定权在服务方，Key 已经死了，你真正还能操作的杠杆只有「这把死掉的 Key 最多能花多少」。这属于一次性配置——一个额度、一个过期时间、一份模型清单——最好在收到 403 之前就做完。

## 参考来源

- Google AI Studio，《Using Gemini API keys》（密钥类型、限制、泄露处理清单、auth key）：https://aistudio.google.com/docs/api-key
- Google AI Studio，《Troubleshoot AI Studio》（泄露或被封的 Key、403 报错文案）：https://aistudio.google.com/docs/troubleshooting
- Google Cloud，《Respond to abuse notifications and warnings》（API Key 疑似泄露的告警）：https://docs.cloud.google.com/docs/security/respond-to-abuse-misuse
- Google Cloud，《Authenticate by using API keys》（限制项、删除后 30 天内可恢复）：https://docs.cloud.google.com/docs/authentication/api-keys
- Poixe Docs，《Create a Token》（授权额度、过期时间、速率限制、模型限制）：https://docs.poixe.com/en/docs/dashboard/create-tokens
- Poixe Docs，《Token Locked (403)》：https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked
- Poixe Docs，《View logs》（保留 3 天、字段与请求来源）：https://docs.poixe.com/en/docs/dashboard/logs
- Poixe AI 定价（官方价 × 0.8、$5 起充）：https://poixe.com/pricing
