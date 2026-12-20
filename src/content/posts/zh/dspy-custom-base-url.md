---
title: "DSPy 3.5 接入第三方 API：dspy.LM 的 api_base、model_type=chat 与 gpt-5 系列的 temperature 报错（2026）"
pubDatetime: 2026-12-20T14:08:00Z
modDatetime: 2026-12-20T14:08:00Z
description: "用 dspy.LM(api_base=...) 把 DSPy 3.5 接到 OpenAI 兼容中转站：为什么 openai/ 前缀默认走 Responses 要改成 model_type=chat，engine=auto/lm15/litellm 到底选哪个，以及 gpt-5 系列 temperature 报错原文和修法。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [dspy, openai-compatible, base-url, python, tutorial]
draft: false
ogImage: "../../../assets/images/blog/dspy-custom-base-url-cover.png"
---

![DSPy 文档：dspy.LM 的签名，含 model_type 和 engine 参数](../../../assets/images/blog/dspy-custom-base-url-cover.png)

*dspy.ai 的 `dspy.LM` API 页面，2026-12-20 截图：版本 3.5.1，真正决定请求打到哪里的两个参数是 `model_type` 和 `engine`。*

DSPy 3.5.1 在 2026 年 12 月 18 日上传到 PyPI，`dspy.LM` 底下那层管线跟着换了。以前每次调用都经过的 LiteLLM 不再是默认路径：3.5 把「lm15」引擎对象打进 DSPy 包里，LiteLLM 变成可选 extra，还新增了一个 `engine=` 开关。如果你照着 3.5 之前的教程只填 `api_base`，会碰到两种情况——要么靠兼容层侥幸跑通，要么带 `openai/` 前缀的请求悄悄打到了 Responses API。

下面这套写法对 OpenAI 兼容中转站都成立，示例用 Poixe AI（`https://api.poixe.com/v1`，2026-12-20 实测 186 个模型 id，官方价 8 折，$5 起充），顺带把会咬人的默认值都说清楚。

## 能跑通的四行

```python
import os, dspy

lm = dspy.LM(
    "openai/deepseek-v4-flash",
    api_base="https://api.poixe.com/v1",   # 到 /v1 为止
    api_key=os.environ["POIXE_API_KEY"],
    model_type="chat",
)
dspy.configure(lm=lm)
print(lm("Reply with: ok"))
```

这就是 DSPy 安装文档里给「用 bearer 认证的 OpenAI 兼容 Chat Completions 服务」的写法：`openai/` 前缀、`api_base`、`api_key`。多出来的 `model_type="chat"` 不是装饰，看下一节。

`dspy.LM` 的模型字符串是 `provider/model` 格式。OpenAI 原生引擎把 chat 请求发到 `{base_url}/chat/completions`，Responses 请求发到 `{base_url}/responses`，所以 base URL 必须带上 `/v1`；写成 `https://api.poixe.com/v1/chat/completions` 会拼出 404。

## model_type="auto" 会把 OpenAI 模型送去 Responses

3.5 迁移文档的原话：`model_type="auto"`（默认）「follows lm15's native API family: OpenAI/Azure use Responses; other providers keep their native dialects」；`chat`、`responses`、`text` 才是显式指定。

这就是中转场景的坑。Poixe 文档写明平台不做协议转换，Responses「只在你想调用的模型厂商本身支持 Responses 时才可用」，Chat Completions 是官方推荐的默认协议、覆盖全目录。所以：

- claude、gemini、deepseek 这些不确定有 Responses 的 id，统一 `model_type="chat"`。
- 只有确认 `/v1/responses` 可用的模型（比如 `gpt-6.3-astra`）才写 `model_type="responses"`。

源码 `dspy/clients/engines/lm15_engine.py` 里能看到路由：`model_type="chat"` 时解析成 `openai-chat` provider；`auto` 时解析成普通的 `openai` provider，也就是 Responses 那套实现。

![GitHub 上的 stanfordnlp/dspy 仓库](../../../assets/images/blog/dspy-custom-base-url-2.png)

*stanfordnlp/dspy 仓库，2026-12-20 截图：MIT，3.96 万 star，最新 release 3.5.1。*

## engine：auto、lm15 还是 litellm

3.5 新增的 `engine` 参数决定由哪个后端把 `Request` 变成 HTTP 请求：

| `engine=` | 行为 |
|---|---|
| `"auto"`（默认） | 优先原生 lm15；遇到不支持的线路、设置或表示形式，**在发出请求前**可能切到可选的 LiteLLM |
| `"lm15"` | 只用原生；不支持就直接拒绝，不替换后端 |
| `"litellm"` | 显式使用兼容后端，需要 `pip install "dspy[litellm]"` |

认证失败、超时、厂商报错永远不会触发后端切换。没装 extra 却要走 LiteLLM，会直接抛带安装命令的错误。另一个限制：`model_type="text"`（旧式文本补全）始终走可选的 LiteLLM 引擎，不走原生。

如果装了 LiteLLM extra，注意文档里的版本排除：DSPy 把 LiteLLM 1.106.0–1.106.7 和 1.108.0–1.108.3 排除在该 extra 之外，因为这些版本在普通的 Responses 调用和带工具的 Chat 调用里也会 import MCP 2 的网关代码（即使你没用网关）；1.108.4 已修复。

## gpt-5 系列的 temperature 报错

`dspy.LM.__init__` 会检查模型 id，凡是命中 `gpt-5` 家族（含带点版本，以及 `o1`/`o3`/`o4`/`o5`，`-chat` 变体除外）的模型必须满足两条规则，否则还没发请求就报：

```
LMConfigurationError: OpenAI's reasoning models require passing temperature=1.0 or None
and max_tokens >= 16000 or None to `dspy.LM(...)`, e.g.,
dspy.LM('openai/gpt-5', temperature=1.0, max_tokens=16000)
```

Poixe 上有 `gpt-5.6-luna`、`gpt-5.5`、`gpt-5.4-pro` 等 id，所以只要有人从分类或评测脚本里抄了 `temperature=0`，这个错立刻出现。要么改成 `temperature=1.0` 加 `max_tokens=16000`（两个都留 `None` 也行），要么换一个不是 gpt-5 家族的模型。`gpt-6.3-astra`、`claude-sonnet-5-5` 都不在这个正则里。

## 超时、重试与缓存

- **超时**：原生引擎默认 600 秒。Poixe 主接口 `https://api.poixe.com` 挂在 Cloudflare 后面，有 120 秒强制超时，600 秒的客户端超时只会干等网关切断。传 `timeout=100`（秒数或 `httpx.Timeout`），长任务按文档换副接口 `https://api-eu-central-1-dc8.poixe.com`（约 600 秒）。
- **重试**：默认 `num_retries=3`，指数退避；原生路径由 DSPy 自己管重试。
- **响应缓存**：默认 `cache=True`。DSPy 3.4 普通调用写的缓存键不一样，3.5 不会再读——升级后每条缓存过的 prompt 会重新生成一次，不报错，只是多付一次钱。
- **Prompt 缓存**：`prompt_cache=CacheConfig(...)` 是厂商侧缓存，跟响应缓存是两回事，需要原生引擎或规范自定义引擎，可能产生缓存写入费用；显式 `Request` 调用只读 `Request.config.cache`。
- **Embedding**：`dspy.Embedder` 现在用 OpenAI SDK 打 OpenAI 或 OpenAI 兼容端点。2026-12-20 实测 Poixe 的 `/v1/models` 186 个 id 里没有任何 embedding / rerank 模型，所以用可调用的 embedder，别指望托管接口。

## 这条 base URL 背后的 Poixe 价格

按厂商官方价，再乘平台折扣。2026-12-20 的折扣是 8.0 折（× 0.8）：

| 模型 | 官方价 输入/输出（每百万） | Poixe 输入/输出（每百万） |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

官网口径约 106 个免费模型，$5 起充。Poixe 的模型 id 是连字符、不带厂商前缀，所以 DSPy 字符串会写成 `openai/claude-sonnet-5-5`——前缀只是 DSPy 的路由提示，斜杠后面必须和 `GET /v1/models` 返回的一模一样。

## 参考来源

- [DSPy — Setting up DSPy](https://dspy.ai/current/getting-started/installation/)（OpenAI 兼容 `dspy.LM` 示例、LiteLLM extra 排除版本、原生 provider 列表）
- [DSPy — The LM Contract (lm15)](https://dspy.ai/current/community/normalized-lm-api-migration/)（`model_type` 默认值、engine 选择、缓存键、超时默认 600 秒）
- [DSPy API 参考 — `dspy.LM`](https://dspy.ai/current/api/models/LM/)（签名、`engine` 参数、自定义引擎约束）
- DSPy 源码：[`dspy/clients/lm.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/clients/lm.py)（reasoning 模型正则与 `LMConfigurationError`）、[`dspy/clients/engines/lm15_engine.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/clients/engines/lm15_engine.py)、[`lm15/providers/openai.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/_vendor/lm15/providers/openai.py) 与 [`openai_chat.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/_vendor/lm15/providers/openai_chat.py)（请求路径）
- PyPI [`dspy`](https://pypi.org/project/dspy/)（3.5.1，2026-12-18）与 GitHub [stanfordnlp/dspy](https://github.com/stanfordnlp/dspy)（MIT，3.96 万 star，2026-12-20 查询）
- [Poixe 文档 — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) 与 [文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)
- 2026-12-20 Poixe 实测：`GET https://api.poixe.com/v1/models` 返回 186 个 id，无 embedding/rerank；价格接口（`backend.poixe.com/api/tool/price_v2`）折扣 0.8
