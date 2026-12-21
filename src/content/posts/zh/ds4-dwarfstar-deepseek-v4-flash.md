---
title: "antirez 的 ds4（DwarfStar）：本地跑 DeepSeek V4 Flash，还能给 Codex CLI、Claude Code 当后端（2026）"
pubDatetime: 2026-12-21T13:50:00Z
modDatetime: 2026-12-21T13:50:00Z
description: "Redis 作者 antirez 写的 C 语言推理引擎 ds4 这周冲上 GitHub Trending，2.5 万星。它支持哪些模型和硬件、README 里的真实 token/s 数字、自带的 OpenAI/Anthropic 兼容本地服务，以及 Codex CLI、Claude Code、OpenCode、Pi 的现成配置，最后算一笔本地跑和调 API 的账。"
tags: [deepseek, 本地部署, 推理引擎, coding-agent, openai-compatible]
draft: false
ogImage: "../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-cover.png"
---

![antirez/ds4 在 GitHub 上的仓库页，25.2k star](../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-cover.png)

*`antirez/ds4` 的 GitHub 仓库页，2026-12-21 截图：25.2k star、2.5k fork，还没有发布任何 release，要自己编。*

Redis 作者 Salvatore Sanfilippo（antirez）今年大部分时间在做一个跟 llama.cpp 反着来的东西：**ds4**，也叫 **DwarfStar**，一个用 C 写的本地推理引擎。它不追「所有 GGUF 都能跑」，而是只服务一小撮模型——DeepSeek V4 Flash 和 V4.1 Flash、DeepSeek V4 PRO、GLM 5.2/5.3 与 5.3 Flash、Mistral 5 Nano/Flash、Qwen3.8 Flash Next、Qwen4-35B-A3B——并且只吃自己产出的 GGUF。

这个仓库 12 月中旬挂上 GitHub Trending。2026-12-21 用 GitHub API 查：**25,180 star、2,462 fork、1,192 次提交、74 位贡献者**，MIT 协议，最后一次 push 是 2026-12-19；**没有任何 release**，克隆下来 `make` 就行。

## README 说的硬件，和能跑多快

目标写得很直白：让普通人自己买得起的硬件跑得动几个真正好的大模型。后端三套：

| 后端 | 硬件 | 说明 |
|---|---|---|
| Metal | Apple Silicon Mac，Qwen3.8 Flash Next 要 64 GB，DeepSeek 和 GLM 要 96 GB 以上 | 主目标；小内存机器用 SSD streaming |
| CUDA | 主力是 NVIDIA DGX Spark，也支持多张 Ada/Lovelace 卡（如 L40S） | 8 张 L40S 跑 16 个会话，README 给的数字是约 **126 t/s 总吞吐** |
| ROCm | AMD Strix Halo（如 Framework Desktop） | 跑带视觉的 Qwen3.8 Flash Next 等 |

两台 128 GB 的 Mac 用 RDMA 连起来，可以做 4-bit DeepSeek Flash 或 GLM 5.3 Flash 的张量并行；流水线并行还能把多台机器的内存拼起来跑更大的模型。

README 里有一张自己的速度表：**Qwen4-35B-A3B Q4**，三台机器，喂《约婚夫妇》前 8,192 个 token、生成 96 个 token、贪心解码、硬盘缓存已热：

| 机器 | 读 prompt（t/s） | 生成（t/s） | 加 `--mtp` |
|---|---:|---:|---:|
| M5 Max，40 核 GPU（Metal） | 1,832 | 69.2 | 79.3 |
| DGX Spark（CUDA） | 2,300 | 35.7 | 40.5 |
| Gorgon Halo，Radeon 8065S（ROCm） | 1,445 | 25.5 | 30.1 |

这是项目自测基线，不是第三方评测。DeepSeek V4 Flash Q2 在 128 GB M5 Max 上的成绩，README 只给了 `speed-bench/` 里的曲线，没写进正文表格。

## 它同时是个本地 API 服务

对写代码的人来说重点是这个：`./ds4-server --ctx 32768` 起在 `http://127.0.0.1:8000`，一口气说了四种协议，其中包括你手头工具已经在用的两种。

![DwarfStar 的 SERVER.md API 表：/v1/models、/v1/chat/completions、/v1/responses、/v1/completions、/v1/messages](../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-2.png)

*ds4 仓库的 `docs/SERVER.md`，2026-12-21 截图。服务端同时暴露 OpenAI 风格、Responses 风格和 Anthropic 风格路由。*

| 端点 | 用途 |
|---|---|
| `GET /v1/models` | 当前加载的模型信息与输入/输出模态 |
| `POST /v1/chat/completions` | OpenAI 风格对话（支持工具、SSE 流式，推理与正文分开返回） |
| `POST /v1/responses` | Responses 风格请求与续写 |
| `POST /v1/completions` | 纯文本补全 |
| `POST /v1/messages` | Anthropic 风格 Messages |

仓库的 `docs/CLIENTS.md` 给了可直接抄的客户端配置。**Codex CLI** 走 Responses：

```toml
[model_providers.ds4]
name = "DwarfStar"
base_url = "http://127.0.0.1:8000/v1"
wire_api = "responses"
stream_idle_timeout_ms = 1000000
```

然后 `codex --model deepseek-v4-flash -c model_provider=ds4`。**Claude Code** 走 Anthropic 路由，配个 shell 包装：

```sh
unset ANTHROPIC_API_KEY
export ANTHROPIC_BASE_URL="http://127.0.0.1:8000"
export ANTHROPIC_AUTH_TOKEN="***"
export ANTHROPIC_MODEL="deepseek-v4-flash"
```

OpenCode 在 `~/.config/opencode/opencode.json` 里加一段 `@ai-sdk/openai-compatible` 的 provider，Pi 在 `~/.pi/agent/models.json` 里加一条。所有客户端都要注意：客户端的上下文上限不能超过服务端的 `--ctx`，输出 token 也算在里面。

## 作者自己写明的坑

- **beta 品质、改得很快。** README 明说每次发版前有 QA，但依然可能出不稳定和回归。
- **不是通用 GGUF 加载器。** 只认项目自己出品的 GGUF，别处下载的量化文件不行。
- **模型支持是「见好就收」。** 有更合适的权重出现，旧模型可能被删掉。
- **没有鉴权和 TLS。** 默认只监听本地，公网部署要自己加认证和 TLS。
- **AI 参与开发，且公开说明。** README 专门有一节「AI full disclosure」：代码有很强的 AI coding agent 参与，思路、测试和调试由人主导。

## 本地跑，还是调 API？

如果你没有 96–128 GB 内存的机器，诚实的答案是：直接调同一个模型的 API。2026-12-21 的价格快照里，DeepSeek V4 Flash 在 Poixe AI 上的列表价是 **输入 $0.30 / 输出 $1.19 每百万 Token**，平台 8 折后大约 **$0.24 / $0.95**。按这个价，本地跑一个月的成本大头其实是电费，和一台装得下权重的机器本身。

ds4 稳赢的场景也很清楚：离线、数据不出本机、对量化和方向 steering 随便折腾。它不稳赢的：想要一个稳定、按量计费、不用自己编的团队端点——那就是 `https://api.poixe.com/v1` 这种中转该干的事，上面那些客户端配置改一个 URL 就能直接用过去。

## 参考来源

- antirez/ds4 仓库与 README：https://github.com/antirez/ds4 （star/fork 数 2026-12-21 经 GitHub API 查询）
- 服务端文档：https://github.com/antirez/ds4/blob/main/docs/SERVER.md
- 客户端配置：https://github.com/antirez/ds4/blob/main/docs/CLIENTS.md
- 模型与内存要求：https://github.com/antirez/ds4/blob/main/docs/MODELS.md
- 性能与基准：https://github.com/antirez/ds4/blob/main/docs/PERFORMANCE.md
- Poixe AI 模型列表与价格快照（2026-12-21 查询）：https://api.poixe.com/v1/models 、https://poixe.com/pricing
