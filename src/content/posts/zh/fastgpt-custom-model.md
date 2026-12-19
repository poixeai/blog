---
title: "FastGPT API Key 与自定义模型配置：接入 Poixe AI 中转（模型渠道 + 代理地址教程，2026）"
pubDatetime: 2026-12-19T11:20:00Z
modDatetime: 2026-12-19T11:20:00Z
description: "FastGPT 接入 Poixe AI 全流程：管理员 → 系统模型 → 新增渠道，代理地址填 https://api.poixe.com/v1，自定义模型 ID 怎么加、渠道怎么测、401/404 怎么排，以及 FastGPT 还缺一个向量模型这件事。"
tags: [fastgpt, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/fastgpt-custom-model-cover.png"
---

![labring/FastGPT 的 GitHub 仓库页，2026-12-19 截图](../../../assets/images/blog/fastgpt-custom-model-cover.png)

*labring/FastGPT 仓库，2026-12-19 截图时 30.2k star。*

FastGPT 是开源的 AI 知识库 + 工作流编排平台（labring/FastGPT，GitHub 约 30.2k star，至今每天都有提交）。私有化部署的 FastGPT 不直接连厂商：所有模型请求都走它自带的网关 **AI Proxy**，渠道、密钥、负载均衡、调用日志都在这里管。官方文档已经给 OpenAI 兼容网关写过完整的接入示例（词元跳动 TokenDance、硅基流动、MiniMax、Voyage AI），Poixe AI 走的是同一条路。

一个 Key 同时覆盖 Claude、GPT、Gemini、DeepSeek、Qwen、Kimi，按官方价 8 折计费，配置量就是「一个渠道 + 几个模型」。下面是具体步骤。

## 开始之前

| 项目 | 内容 |
|---|---|
| FastGPT | 私有化部署（root 管理员账号），或商业版 / 云服务版 |
| API 密钥 | Poixe AI 后台的 Key |
| 代理地址 | `https://api.poixe.com/v1` |
| 模型 ID | 从 `https://api.poixe.com/v1/models` 逐字复制 |
| Poixe 口径（2026-12-19） | 186 个模型、约 106 个免费、官方价 8 折、$5 起充 |

## 配置入口在哪

私有化部署：用 root 管理员登录，左侧 **管理员 → 系统资源 → 系统模型**（社区版是 **管理员 → 系统模型**）。页面有五个标签：模型配置、模型渠道、调用日志、监控、模型探测。

有一个前提容易踩：**渠道里只能选「模型配置」里已经存在的模型**。系统内置的只是主流型号，想用的 ID 不在列表里，得先新增模型（或者在渠道表单里点「新增模型」）。

商业版与云服务版把这套管理放在 **账号 → 模型提供商**；团队级模型管理的标签页要开启 `feConfigs.enable_team_model` 才会出现，云服务版没有「管理员」入口。

## 第一步：新增渠道

**模型渠道 → 新增渠道**，按下面的值填：

| 字段 | 填法 |
|---|---|
| 渠道名 | `Poixe AI`（仅作标识） |
| 协议类型 | **OpenAI**（大多数聚合网关都是 OpenAI 协议） |
| 模型 | 选「模型配置」里已有的模型 |
| 模型映射 | 可空，JSON 写法如 `{"fastgpt-fast": "deepseek-v4-flash"}`：键是 FastGPT 请求的名字，值是真正发给上游的模型名 |
| 代理地址 | `https://api.poixe.com/v1`，填 Base URL，不要填完整的 `/chat/completions` |
| API 密钥 | Poixe AI 的 Key |

![FastGPT 官方文档里的渠道配置弹窗](../../../assets/images/blog/fastgpt-custom-model-2.webp)

*FastGPT 文档里的渠道配置弹窗（示例是阿里百炼的渠道）。代理地址一栏填的是 Base URL，文档特意提醒「注意是否需要增加 /v1」。*

文档写得很直白：代理地址要填 BaseUrl，**不要填完整的模型请求地址**。把 `https://api.poixe.com/v1/chat/completions` 贴进去，每一次调用都会 404。Poixe 上所有 OpenAI 格式的模型共用这一个 Base URL，Claude 系列也在其中：Poixe 同时把 Claude 暴露成 Chat Completions 协议，所以这里选 OpenAI 协议就能用。

## 第二步：注册自定义模型

内置列表里没有的模型，到 **模型配置 → 新增模型**，选模型类型，填提供商、调用标识（`model`，也就是 FastGPT 发出去的字符串）、展示名称、价格能力标记。文档里的 JSON 字段说明最清楚：

- `pricing.tiers[]`：`inputPrice` / `outputPrice`，单位是每百万 Token（还能配 `cacheReadPrice`、`cacheCreationPrice`）
- `config.maxContext`、`maxResponse`、`quoteMaxToken`
- `config.vision`、`reasoning`、`toolChoice`、`functionCall`

文档提醒「避免 ID 和系统模型的 ID 重复」。如果走「配置文件」JSON 编辑器批量导入，点确认会**整体替换全部系统模型配置**，数组里要把还想用的模型都保留下来。

## 第三步：测试、启用与监控

渠道列表每一行都有「模型测试」入口，点批量测试会逐个模型发请求，给出结果和耗时。测通之后启用模型，再按类型跑一遍页面自带的测试。之后每次请求都会出现在 **调用日志** 里：输入输出 Token、耗时、上游地址、错误详情；默认只保留 1 小时，由 AI Proxy 容器的 `LOG_DETAIL_STORAGE_HOURS` 控制。

还有两个实用开关：

- **渠道优先级 1–100**：同一个模型挂了多个渠道时数值大的优先，最简单的故障切换手段。
- **模型探测**：定时健康检查（间隔 5–60 分钟，一轮最多重试 3 次，响应超过 30 秒标黄、连续全失败标红），给 48 小时状态图和 webhook 告警（`model_status_error` / `model_status_recovered`）。

老版本用 OneAPI 的，可以调 `POST {{host}}/api/channels/import/oneapi` 传 MySQL 的 DSN 把渠道迁到 AI Proxy，脚本迁移的是代理地址、模型和 API 密钥这几个字段。

## 注意：FastGPT 还必须要一个向量模型

文档给的最低配置是：**至少一个语言模型 + 一个索引模型（Embedding）**，语音识别模型只生效一个。

而 2026-12-19 在 Poixe 的 `/v1/models` 里核对了 186 个模型 ID，全是对话、推理、视觉和图片输出模型，没有 `embedding`、`rerank` 或语音类 ID。所以干净的拆法是：语言模型渠道全部接 Poixe，向量模型另外配（OpenAI、硅基流动，或本地 Ollama 的 embedding 模型，FastGPT 文档都有示例）。知识库建好之后再换向量模型会触发重建索引，维度不一致是文档里列出的典型故障（「向量维度不匹配」）。

## 费用参考

Poixe 按官方价 8 折计费，$5 起充。每百万 Token 输入 / 输出，2026-12-19 核对：

| 模型 | 官方价 | Poixe 8 折 |
|---|---|---|
| `deepseek-v4-flash` | 免费 | 免费 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.5-flash` | $1.50 / $9.00 | $1.20 / $7.20 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |

## 常见报错

| 现象 | 大概率原因 |
|---|---|
| 401 / 渠道鉴权失败 | Key 贴错，或把别家的 Key 填进了 Poixe 地址 |
| 404 | 代理地址里带了 `/chat/completions`，或者 `/v1` 重复拼接 |
| 模型响应为空 / 模型报错 | 模型不认某个参数（temperature 取值、max_tokens、工具调用）；用 curl 只带 `messages` 重测，再看调用日志 |
| 向量检索得分大于 1 / 维度不匹配 | 建库后换过 Embedding 模型 |
| 当前分组上游负载已饱和 | 重试，或给第二个渠道调高渠道优先级 |

## 参考来源

- FastGPT 文档「模型配置说明」：https://doc.fastgpt.cn/self-host/config/model/intro
- FastGPT 文档「词元跳动接入示例」（OpenAI 兼容网关范例）：https://doc.fastgpt.cn/self-host/config/model/tokenDance
- FastGPT 文档「模型问题排查」：https://doc.fastgpt.cn/self-host/troubleshooting/model-errors
- FastGPT 文档「模型提供商」（商业版 / 云服务版）：https://doc.fastgpt.cn/guide/workspace/models
- FastGPT 仓库：https://github.com/labring/FastGPT
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格页：https://poixe.com/pricing
