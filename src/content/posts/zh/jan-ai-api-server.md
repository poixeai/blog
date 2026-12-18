---
title: "Jan AI API Server 怎么用：在 127.0.0.1:1337 开一个本地 OpenAI 兼容接口，还能接 185 个云端模型（2026）"
pubDatetime: 2026-12-18T19:20:00Z
modDatetime: 2026-12-18T19:20:00Z
description: "Jan 桌面端自带 Local API Server：默认 http://127.0.0.1:1337/v1，提供 /v1/models、/v1/chat/completions 和 Anthropic 兼容的 /v1/messages。启动步骤、必须先有本地模型的坑、全部服务端设置，以及把 Poixe AI 加为自定义 Provider 的方法。"
tags: [jan, local-api, openai-compatible, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/jan-ai-api-server-cover.png"
---

![Jan 官方文档 Local API Server 页面与设置界面截图](../../../assets/images/blog/jan-ai-api-server-cover.png)

*Jan 官方文档的 Local API Server 页面（2026-12-19 截图）：Settings > Local API Server，包含 Start Server、默认模型、服务状态和日志。*

Jan 是一个开源桌面聊天客户端（janhq/jan，最新版 v0.8.8），但它不只用来聊天：应用里内置了一个 **OpenAI 兼容的本地 API 服务器**，能把用 llama.cpp 或 MLX 加载的本地模型通过 HTTP 交给脚本、SDK 和 agent 调用，默认地址是 `http://127.0.0.1:1337/v1`。这就是大家说的「Jan AI API server」——比为了一个 OpenAI 风格接口去折腾 vLLM 省事得多。

下面按 Jan 官方文档（2026-12-19 查阅）走一遍，包括那个最容易踩的前提条件。

## 启动本地 API 服务器

1. 先在 Jan 里下载或导入一个本地模型：llama.cpp 模型，或 Apple Silicon Mac 上的 MLX 模型。
2. 打开 **Settings > Local API Server**，在 **Default Model Local API Server** 里选一个模型。
3. 点 **Start Server**。如果已有模型在加载，Jan 会直接复用；否则会先加载选中的默认模型再启动。
4. 等 **Server Status** 显示运行中。默认 Base URL 是 `http://127.0.0.1:1337/v1`。

容易忽略的前提是：**服务器必须先有一个 Jan 能加载的本地模型才能启动。** 启动之后，它也能把请求路由到已配置的远程或自定义 Provider，但这些 Provider 不能替代本地模型的启动要求；而且路由到远程的请求并不离线，也不会留在你的电脑上。macOS 上两种引擎都要 Apple Silicon：自带的 llama.cpp 引擎截至 v0.8.5 无法在 Intel Mac 上加载模型，MLX 同样只支持 Apple Silicon。

## 服务端设置

配置都在界面右上角的 **Configuration** 里：

| 设置 | 默认值 | 说明 |
|---|---|---|
| Server host | `127.0.0.1` | 仅本机可访问；`0.0.0.0` 会暴露到局域网，谨慎使用 |
| Server port | `1337` | 任意空闲端口都行 |
| API prefix | `/v1` | 改成 `/` 则端点挂在根路径；清空会重置为 `/` |
| API key | 空 | 任意字符串。设置后每个请求都要带 `Authorization: Bearer <key>`；文档不建议在 `0.0.0.0` 下留空 |
| Trusted hosts | 空 | 允许访问服务器的主机名列表，暴露到网络时多一层保护 |
| Request timeout | 文档未给默认值 | 等待本地模型响应的秒数；大模型跑在慢硬件上可调大 |

## 支持的端点

| 端点 | 作用 |
|---|---|
| `GET /v1/models` | 列出当前已加载或可用的模型 |
| `POST /v1/chat/completions` | OpenAI 风格聊天；支持流式、工具调用、多轮对话 |
| `POST /v1/messages` | Anthropic 兼容的 Messages 端点，Jan 会自动转换格式，请求用 `x-api-key` 头 |
| `POST /v1/responses` | 文档标注「即将支持」 |

用 curl 测一下：

```bash
curl http://127.0.0.1:1337/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"model":"YOUR_MODEL_ID","messages":[{"role":"user","content":"Hello"}]}'
```

把 OpenAI SDK 的 `base_url` 指向 `http://127.0.0.1:1337/v1` 就能直接用。Jan 的文档还给出了把 Claude Code 接到本地 `/v1/messages` 的集成页，所以只会说 Anthropic 协议的客户端也能调用本地模型。

## 把云端模型接到同一个服务器

Jan 的本地服务器也能做远程 Provider 的前端。在 **Settings > Model Providers** 里点 **Add Provider (+)**，先选 **API format**：

- **OpenAI-compatible**（默认）：vLLM、Ollama、LiteLLM 以及大多数第三方中转。
- **Anthropic-compatible**：暴露 Anthropic Messages API 的端点。

然后填 Provider 名称、**Base URL** 和 API Key（必填；不校验鉴权的本地服务器可以填任意占位符，比如 `sk-no-key`）。Base URL 必须带版本路径——是 `http://localhost:8000/v1` 而不是 `http://localhost:8000`，末尾斜杠会自动去掉。保存时 Jan 会尝试从 `{base_url}/models` 拉取模型列表；拉不到就手动添加模型 ID。工具、视觉等能力不会自动检测，需要逐个模型设置。

![Jan 官方文档 Custom Endpoints 页面：API format 与 Add Custom Provider 弹窗](../../../assets/images/blog/jan-ai-api-server-2.png)

*Jan 官方文档的 Custom Endpoints 页面（2026-12-19 截图）：OpenAI-compatible 与 Anthropic-compatible 的选择，以及添加 Poixe AI 这类网关时需要填写的字段。*

接 Poixe AI 的话就是：API format 选 **OpenAI-compatible**，Base URL 填 `https://api.poixe.com/v1`，API Key 填你的 Poixe Token。2026-12-18 实测其 `/v1/models` 有 185 个模型（约 106 个免费），按官方价 8 折计费，$5 起充。保存后这些模型会和本地模型一起出现在 Jan 里，本地 API 服务器的请求也可以路由过去——脚本和 SDK 只需要记一个 base URL，本地和云端模型随便混用。

## 高级设置与常见报错

高级设置里有三个开关。**Execute Tools on Server** 默认关闭：开启后，通过 `/v1/chat/completions` 触发的 MCP 工具调用会在服务端执行，而不是返回给客户端自行处理；客户端自己执行工具的话保持关闭。**CORS** 默认开启，方便浏览器应用调用；只给脚本用可以关掉。**Verbose Server Logs** 默认开启，排查问题时正好用得上。

官方列出的报错都很直白：没有选中本地模型时服务器启动失败；`Connection refused` 说明服务没开或主机端口填错；`401 Unauthorized` 是 Bearer Key 缺失或不对；`404` 通常是请求体里的 `model` ID 在 Jan 里不存在，或者 URL 少了 API prefix；浏览器里报 CORS 就是 CORS 开关没开。

## 什么场景适合这么用

- 你有个只认 OpenAI 协议的小脚本、聊天机器人或 IDE 插件，不想再搭一套推理基础设施。
- 想要隐私友好的默认配置（本地模型），遇到难题再回退到云端模型。
- 某个工具要求 Anthropic 兼容的 `/v1/messages`，Jan 同一个端口就能提供。

两点注意：路由到远程的请求会离开本机（「离线」只对本地模型成立）；服务器绑定 `0.0.0.0` 时，API key 和 Trusted hosts 就是唯一的防护，除非确实需要别的设备访问，否则保持 `127.0.0.1`。

## 参考来源

- [Jan 文档 — Local API Server](https://docs.jan.ai/desktop/api-server)（2026-12-19 查阅）
- [Jan 文档 — API Reference](https://docs.jan.ai/desktop/api-preference)（端点、SDK 用法、Claude Code 集成）
- [Jan 文档 — Custom Endpoints](https://docs.jan.ai/desktop/remote-models/custom-endpoint)（API format、Base URL 规则、模型拉取）
- [janhq/jan GitHub Releases](https://github.com/janhq/jan/releases)（v0.8.8，2026-10-28）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、[价格页](https://poixe.com/pricing)、[免费模型](https://poixe.com/products/free)（2026-12-18 查阅）
- 本站相关：[Open WebUI 接入 OpenAI 兼容 API](/blog/posts/zh/open-webui-openai-api-setup/)、[Cherry Studio 接入 Poixe AI](/blog/posts/zh/cherry-studio-poixe-ai-setup/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
