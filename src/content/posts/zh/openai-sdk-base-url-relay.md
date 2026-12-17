---
title: "OpenAI SDK 改 base_url 接中转 API：Python、Node、curl 写法与 5 个常见报错（2026）"
pubDatetime: 2026-12-17T17:20:00Z
modDatetime: 2026-12-17T17:20:00Z
description: "OpenAI Python / Node SDK 的 base_url 与 OPENAI_BASE_URL 怎么设、/v1 为什么不能丢、OPENAI_API_BASE 为何无效，以及切换到中转后最常遇到的 5 个报错。"
tags: [openai, api-gateway, sdk, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openai-sdk-base-url-cover.png"
---

![Poixe 文档的文本接口协议兼容页：Chat Completions、Responses、Anthropic Messages、Gemini Content 共用同一个入口地址](../../../assets/images/blog/openai-sdk-base-url-cover.png)

*中转网关不转换协议，只替换请求地址；四种协议各按官方格式收发。截图：docs.poixe.com，2026-12-18。*

把已有的 OpenAI 项目切到中转站，本来应该只改一行：设好 `base_url`，Key 留在环境变量里，继续调 `client.chat.completions.create`。实际踩坑大多出在这一行上——两个名字相近的环境变量、不能丢的 `/v1`、以及返回码和 SDK 预期对不上的报错。下面以 Poixe AI（`https://api.poixe.com/v1`）为例，把 Python、Node 和 curl 三种写法一次讲清。

## 各客户端 base_url 写在哪

| 客户端 | 代码里怎么设 | 同时会读的环境变量 | 都没设时的默认值 |
|---|---|---|---|
| OpenAI Python | `OpenAI(base_url="...")` | `OPENAI_BASE_URL` | `https://api.openai.com/v1` |
| OpenAI Node | `new OpenAI({ baseURL: "..." })` | `OPENAI_BASE_URL` | `https://api.openai.com/v1` |
| curl / HTTP | 直接拼在路径前 | — | `https://api.openai.com` |
| Anthropic Python | `Anthropic(base_url="...")` | `ANTHROPIC_BASE_URL` | `https://api.anthropic.com` |

环境变量名来自 SDK 源码：Python 在 `src/openai/lib/_client_auth.py` 里读 `os.environ.get("OPENAI_BASE_URL")`，Node 在 `src/client.ts` 里用 `readEnv('OPENAI_BASE_URL')` 初始化 `baseURL`；两者在参数和环境变量都为空时回落到 `https://api.openai.com/v1`。

![OpenAI 官方开发者快速上手：导出 OPENAI_API_KEY 后 SDK 自动读取；接中转时只需再加一个 OPENAI_BASE_URL](../../../assets/images/blog/openai-sdk-base-url-2.png)

*OpenAI 官方快速上手只要求一个环境变量；接中转时再导出 `OPENAI_BASE_URL`，或者在代码里传 `base_url`。截图：developers.openai.com，2026-12-18。*

## Python：传参或者导环境变量

```python
import os
from openai import OpenAI

client = OpenAI(
    api_key=os.environ["POIXE_API_KEY"],
    base_url="https://api.poixe.com/v1",
)

resp = client.chat.completions.create(
    model="deepseek-flash",
    messages=[{"role": "user", "content": "回复 ok"}],
)
print(resp.choices[0].message.content)
```

优先级是固定的：显式 `base_url` > `OPENAI_BASE_URL` > 官方默认值。这个顺序也能用来排查——如果请求还是发去了 `api.openai.com`，打印一下 `client.base_url`，看是参数、变量还是默认值在生效。

## Node 和 curl

```js
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.POIXE_API_KEY,
  baseURL: "https://api.poixe.com/v1",
});
const r = await client.chat.completions.create({
  model: "gpt-6.3-astra",
  messages: [{ role: "user", content: "回复 ok" }],
});
console.log(r.choices[0].message.content);
```

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"ok"}]}'
```

Key 不要写进源码，也不要留在 shell 历史里，用 `export POIXE_API_KEY=...` 放进 profile 或密钥管理工具。中转站的 Key 跟 OpenAI Key 一样，是直接扣余额的凭证。

## Chat Completions 还是 Responses

两个协议都能用同一个地址。Poixe 的协议文档写得很明确：平台不做协议转换——Chat Completions 请求直接走厂商官方的 Chat Completions 兼容实现，Responses 请求则要求该厂商本身支持 Responses。普通对话和工具调用用 `client.chat.completions.create` 覆盖面最广；明确要吃 Responses 新结构（比如 Codex CLI 和较新的 OpenAI 工具链）时再用 `client.responses.create`。

## 切换之后最常遇到的 5 个报错

**1. 写 `OPENAI_API_BASE` 完全不生效。** SDK 只读 `OPENAI_BASE_URL`。在现行 Python SDK 源码和 README 里搜 `OPENAI_API_BASE` 是 0 条命中；还在导出旧变量名的项目会悄悄继续请求 `api.openai.com`，然后拿中转 Key 换来一个 401。

**2. 少写 `/v1` 会得到 404 而不是 JSON 报错。** 直接 POST `https://api.poixe.com/chat/completions` 返回的是纯文本 `404 page not found`（2026-12-18 实测）。两个 SDK 都把 `base_url` 当作「已包含版本段的前缀」，所以正确写法是 `https://api.poixe.com/v1`，不能只写域名。

**3. Key 错了在 Poixe 上是 400，不是 401。** 返回体是 `{"error":{"message":"Incorrect API key provided...","type":"invalid_request_error","source":"system"}}`，HTTP 状态 400。Python SDK 会抛 `BadRequestError`，`except AuthenticationError` 抓不到——应该捕获 `APIStatusError` 再看 `status_code` 和 message。

**4. 同时带两个鉴权头会被拒。** Poixe 接受 `Authorization: Bearer <key>`、`x-api-key: <key>`、`x-goog-api-key: <key>` 任意一种；但如果两个头里的 Key 不一样，平台不知道该扣哪个，会返回 400 `Conflicting API keys found across multiple auth headers`。常见原因是中间件注入了 `x-api-key`，而 SDK 自己发的是 `Authorization`。

**5. 模型名要从 `/v1/models` 取，别抄别家的目录。** Poixe 的模型 ID 不带厂商前缀、用连字符：`gpt-6.3-astra`、`claude-sonnet-5-5`、`gemini-4-neon`、`deepseek-flash`、`kimi-k3`。从路由类平台抄来的 `anthropic/claude-sonnet-5.5` 这种写法解析不了。

## 两个需要提前设计的上限

- **主接口 120 秒强制超时。** 主入口 `https://api.poixe.com/` 走 Cloudflare，有 120 秒限制。长时间推理和慢速流式建议改走副接口（`api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com`）或备用域名，裸机直连、没有这个上限。
- **计费是「官方价 × 平台折扣」。** 先按官方价算出官方费用，再乘平台折扣（8.0 折），从美元余额里扣。`GET /v1/models` 不需要鉴权，充值前就能先确认模型 ID。

## 参考来源

- OpenAI Python 库 README 与源码（`src/openai/lib/_client_auth.py`）：https://github.com/openai/openai-python
- OpenAI Node 库源码（`src/client.ts`）：https://github.com/openai/openai-node
- Anthropic Python SDK（`src/anthropic/_client.py`）：https://github.com/anthropics/anthropic-sdk-python
- Poixe 文档 —— 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 —— 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 —— 多个鉴权头冲突：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict
- Poixe 文档 —— 模型价格：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型列表与报错实测：https://api.poixe.com/v1/models（2026-12-18 CST）
