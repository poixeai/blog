---
title: "Msty Studio 自定义模型与 API Key 配置：用 Open AI Compatible 接入 Poixe AI 中转（2026）"
pubDatetime: 2026-12-19T14:05:00Z
modDatetime: 2026-12-19T14:05:00Z
description: "Msty Studio 接 Poixe AI 中转教程：Add Provider 选 Open AI Compatible，Inference Endpoint 填 https://api.poixe.com/v1（必须带 /v1），Fetch Models 或 Add Custom Model 填模型 ID，附 401、404、模型不显示等排查。"
tags: [msty, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/msty-custom-model-cover.png"
---

![Msty Studio 的 New Model Provider 抽屉：Provider、API Key、Add Custom Model 和 Save 按钮](../../../assets/images/blog/msty-custom-model-cover.png)

*Msty Studio 3.x 的 New Model Provider 面板：选服务商、填 Key、拉取或手动添加模型、起名保存（官方文档截图）。*

Msty Studio 是一个桌面客户端，本地模型（Ollama、llama.cpp、MLX）和在线模型可以放在一起用，每个对话单独挑模型。它是自带 Key（BYOK）模式：个人非商用免费，所有在线模型调用按 Token 向服务商付费，Msty 授权本身不含额度。

如果你已经在用一个聚合 API Key，整个配置就是加一条 provider。下面按 Msty Studio 3.x 的官方文档走一遍接 Poixe AI 的流程，再讲两个最容易翻车的点：`/v1` 和模型选择器。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | Msty Studio 3.x（桌面版，macOS / Windows / Linux） |
| API Key | Poixe AI 后台创建 |
| 服务商类型 | **Open AI Compatible**（不是内置的 OpenAI） |
| Inference Endpoint | `https://api.poixe.com/v1` |
| 模型 ID | 以 `https://api.poixe.com/v1/models` 的原始字符串为准 |
| Poixe 口径（2026-12-19 核对） | 186 个模型，约 106 个免费，官方价 8 折，$5 起充 |

## 第一步：打开添加服务商的面板

在 Msty Studio 里进 **Settings → Model Providers**，点 **Add Provider**。

列表里有两个 OpenAI 相关选项。普通的 **OpenAI** 固定指向 OpenAI 官方地址；**OpenAI Compatible** 分组下的 **Open AI Compatible** 才是可以填任意 base URL 和 Key 的通用入口。官方文档把它定位成接自建网关、企业推理平台和第三方 OpenAI 兼容服务的方式。

官方文档还有一句要留意："Some provider types and options require Aurum. The app marks restricted choices."——部分服务商类型和选项需要 Aurum 授权，App 会把受限项标出来。Aurum 是付费授权（价格见下文）；如果某项被锁，选择器里看得到标记。

## 第二步：填 Key 和 Endpoint

| 字段 | 填什么 |
|---|---|
| 底部 Name（可选） | `Poixe AI` |
| API Key | 你的 Poixe Key（`sk-...`） |
| Inference Endpoint | `https://api.poixe.com/v1` |

**一定要带 `/v1`。** 官方文档写的是 OpenAI 兼容服务商要填"该服务要求的推理端点，很多是以 `/v1` 结尾的 base URL"，外部服务器那篇又重复了"通常包含 `/v1`"。和 TypingMind 那种要求填完整 `.../chat/completions` 地址的客户端不同，Msty 要的是 base：拉模型时它自己拼 `/models`，聊天时拼 `/chat/completions`。填 `https://api.poixe.com`，两个请求都会打到不存在的路径报 404；填 `https://api.poixe.com/v1/chat/completions`，路径会重复。

## 第三步：拉取模型或手动添加

点 **Fetch Models**，Msty 会带着你的 Key 请求 `GET https://api.poixe.com/v1/models`，把 Poixe 当前提供的全部模型列出来——目前是 186 个 ID，覆盖 Claude、GPT、Gemini、Grok、Qwen、DeepSeek、Kimi。只勾选你真正会用的几个就行，勾太多只会让模型选择器变长。

拉取列表里找不到的模型，点 **Add Custom Model**，填 `/v1/models` 里的原始 ID，例如 `claude-sonnet-5-5`、`gpt-6.3-astra`、`gemini-helium`。官方文档把这一步列为"模型发现不可用时的兜底方案"。

起个名字、点 **Save**，然后开个对话，在模型选择器里选刚加的模型。

## 第四步：管理连接

- **Show in Model Selector** 控制这个服务商是否出现在聊天的模型选择器里。
- **服务商属于 workspace。** 如果你有多个 workspace，表单里可以把连接复制或同步到其它 workspace，否则只在当前 workspace 能看到模型。
- 回到 **Model Providers** 可以换 Key、改勾选的模型、刷新列表。

## 费用

Msty 官方定价页（2026-12-19）：**Studio Free $0**，个人非商用永久免费（含在线模型和本地模型）；**Aurum 年付 $149/用户/年**；**Aurum 买断 $349/用户**；新出的 Go 产品 beta 期间免费。文档明确写了"Msty 授权不提供 API Key，也不包含模型用量费"。

在 Poixe 这边，一个 Key 覆盖全部模型。折前是厂商官方价，Poixe 按 8 折计费（2026-12-19 核对）：

| 模型 ID | 官方价（输入 / 输出，每百万 Token） | Poixe（×0.8） |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

## 常见问题

**Fetch Models 或聊天报 404。** Endpoint 不对。必须是 `https://api.poixe.com/v1`，不带 `/chat/completions`、不带尾部斜杠，`/v1` 不能省。

**报 401 / 未授权。** 重新粘贴 Key，去掉引号和空格。Msty 自己会按 API Key 方式发送，不要手动加 `Bearer`。

**Key 没问题但模型列表是空的。** 不用等拉取，直接用 **Add Custom Model** 填 `/v1/models` 里的精确 ID——模型 ID 打错是 "model not found" 最常见的原因。

**保存了但聊天里选不到。** 检查 **Show in Model Selector** 开关，确认你在创建服务商的同一个 workspace。

**某个服务商选项是灰的、标着 Aurum。** 那是 Msty 的授权限制，不是 Poixe 的限制；用通用的 Open AI Compatible 入口即可。

## 参考来源

- [Msty Studio 3.x 文档 — Online Providers](https://docs.msty.ai/studio/v3/managing-models/online-providers)（Add Provider 流程、Add Custom Model、`/v1` 说明、Aurum 标记、workspace；2026-12-19 核对）
- [Msty Studio 3.x 文档 — External Model Servers](https://docs.msty.ai/studio/v3/managing-models/external-servers)（OpenAI 兼容 base URL 说明）
- [Msty Studio 3.x 文档 — Choose and Connect Models](https://docs.msty.ai/studio/v3/managing-models)
- [Msty 定价页](https://msty.ai/pricing/)（Studio Free / Aurum 年付 $149 / 买断 $349，Go beta 免费；2026-12-19 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-19 核对）
- 本站相关：[TypingMind 自定义模型配置](/blog/posts/zh/typingmind-custom-model/)、[Cherry Studio 接入 Poixe AI](/blog/posts/zh/cherry-studio-poixe-ai-setup/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
