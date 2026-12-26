---
title: "中文 token 到底怎么算：同一段 108 个字，11 个模型上 67 到 146 个 token（2026 年 12 月实测）"
pubDatetime: 2026-12-26T18:10:00Z
modDatetime: 2026-12-26T18:10:00Z
description: "同一段 108 字的中文，加上它的英文、日文版本，2026 年 12 月 27 日发给 api.poixe.com 上的 11 个模型。正文本身只有 61–75 个 token，但每条请求的对话模板开销从 1 个到 83 个 token——在 deepseek-v4-pro 上，模板比内容还贵。附 token 数、8 折输入价与每千汉字的真实美元成本表。"
tags: [token-count, api-pricing, chinese, poixe, testing]
draft: false
---

所有 API 价目表都用 token 报价，几乎所有「哪家便宜」的对比也都停在每百万 token 那一列。但你付的钱不是「每个 token」，而是「token 数 × 你的文本和平台对话模板一起产出的数量」。

所以我们用三种语言、在 11 个模型上量了一遍。

## 发出去的是什么

一条 user 消息，同一个故事的中文、英文、日文版本：报销系统迁移、三十二张发票、一个四舍五入的 bug。不带 system prompt，不带工具，不带历史。

| 文本 | 字符数 | UTF-8 字节 |
| :--- | ---: | ---: |
| 中文 | 108 | 324 |
| 英文 | 390 | 390 |
| 日文 | 148 | 444 |

每段文本对每个模型发一次 `POST https://api.poixe.com/v1/chat/completions`，`max_tokens: 16`，`temperature: 0`，读回 `usage.prompt_tokens`。为了把「消息正文」和「包装」分开，我们又给每个模型发了一条单字符消息（`a`），再减掉 1 个 token——差值就是**对话模板开销**：角色标记，以及某些模型上平台替你注入的那行 system。

测试窗口：**2026 年 12 月 27 日 01:50–02:20 CST**，一个付费账号，当天网关上有 188 个模型 ID。有 11 个模型给出 200；整个 Claude 家族在这个窗口里全部返回 `503 This model is currently under heavy load`，所以不在表里。

## 数字

| 模型 | 模板开销 | 中文 108 字 | 英文 390 字符 | 日文 148 字 | 输入价 $/M（8 折后） | 每千汉字成本 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| qwen-plus | 8 | 77 | 77 | 111 | 0.088 | $0.00006 |
| gpt-4o-mini | 7 | 82 | 75 | 124 | 0.12 | $0.00009 |
| gpt-oss-120b | 71 | 146 | 139 | 188 | 0.12 | $0.00016 |
| qwen-max | 8 | 77 | 77 | 111 | 0.26 | $0.00019 |
| deepseek-v4-flash | 30 | 91 | 99 | 125 | 0.24 | $0.00020 |
| gemini-3.8-flash | 1 | 67 | 72 | 82 | 0.60 | $0.00037 |
| gpt-5.4-mini | 6 | 81 | 74 | 123 | 0.60 | $0.00045 |
| gemini-helium | 34 | 97 | 104 | 110 | 1.20 | $0.0011 |
| deepseek-v4-pro | 83 | 144 | 152 | 178 | 1.08 | $0.0014 |
| gemini-4-neon | 34 | 97 | 104 | 110 | 2.40 | $0.0022 |
| gpt-6.3-astra | 6 | 81 | 74 | 123 | 6.40 | $0.0048 |

中间三列是接口返回的 `prompt_tokens` 原始值。价格是网关标价乘 0.8 折扣；最后一列是把第三列换算到 1,000 个汉字。

## 发现一：模板能比你的正文还大

**模板开销从 1 个 token 到 83 个 token 不等。** `gemini-3.8-flash` 几乎裸挂你的消息（1 个 token）；GPT 系列加 6–7 个，Qwen 加 8 个，`deepseek-v4-flash` 加 30 个，Gemini Helium / Neon 加 34 个，`gpt-oss-120b` 加 71 个，`deepseek-v4-pro` 加 **83 个**。

在那条 108 字中文上，`deepseek-v4-pro` 的 144 个 token 里有 83 个是模板——你付的钱里有 58% 是包装，不是故事。V4 Pro 和 V4 Flash 的正文都是 61 个 token，短请求上两者的全部差距来自模板。

如果你每次请求都挂一整段 system prompt，这点开销是噪声。但分类、抽取、路由这类一天几千条一句话请求的场景，它直接就是账单：每天 1,000 条短请求走 `deepseek-v4-pro`，光是模板就消耗 83,000 个 token，你的数据一个字还没算进去。

## 发现二：中文正文本身是 0.56–0.69 token/字

把模板减掉之后，11 个模型比总数看起来要一致得多：

| 正文 token 数 | 11 个模型区间 | 每字符 |
| :--- | ---: | ---: |
| 108 个汉字 | 61 – 75 | 0.56 – 0.69 |
| 390 个英文字符 | 68 – 71 | 0.174 – 0.182 |
| 148 个日文字 | 76 – 117 | 0.51 – 0.79 |

所以「一个汉字约等于一个 token」在这里每一个模型上都是错的；「中文一定更便宜」也错：同一段 108 字，GPT 家族是 75 个 token，DeepSeek V4 是 61 个，在价格进来之前就差 23%。

## 发现三：哪种语言最便宜，看厂商

| 厂商 | 中文 | 英文 | 结论 |
| :--- | ---: | ---: | :--- |
| GPT（`gpt-6.3-astra`、`gpt-5.4-mini`、`gpt-4o-mini`） | 75 | 68 | 英文便宜 10% |
| Gemini（`helium`、`4-neon`、`3.8-flash`） | 63–66 | 70–71 | 中文便宜 7–10% |
| DeepSeek（`v4-flash`、`v4-pro`） | 61 | 69 | 中文便宜 12% |
| Qwen（`plus`、`max`） | 69 | 69 | 打平 |

日文几乎在所有模型上都是三种里最贵的——GPT 上 148 个字符要 117 个 token，Qwen 103 个，DeepSeek 95 个——只有 Gemini 例外，76 个，接近它的英文水平。用 GPT 系列做日本客户的应用，同样的段落比英文客户多付约 70% 的输入 token。

## 发现四：每 token 单价一样，真实成本差 1.8 倍

`gpt-4o-mini` 和 `gpt-oss-120b` 在这个网关上的输入价完全相同：**每百万 token $0.12**。但同一千个汉字，`gpt-4o-mini` 是 759 个 token，`gpt-oss-120b` 是 1,352 个——同样的文本成本是 **$0.00009** 对 **$0.00016**。按每 token 排的价目表看不出这件事，按每字符排的能。

这 11 个模型的完整跨度是 80 倍：从 `qwen-plus` 的 $0.00006 到 `gpt-6.3-astra` 的 $0.0048（每千汉字）。这个排序随时会变——价格和通道每周都在动——但方法不会。

## 用三次请求量自己的文本

```python
import requests
txt = open("sample.txt").read()
H = {"Authorization": "Bearer " + key}
def toks(t):
    r = requests.post("https://api.poixe.com/v1/chat/completions", headers=H,
        json={"model": m, "messages": [{"role": "user", "content": t}], "max_tokens": 8, "temperature": 0})
    return r.json()["usage"]["prompt_tokens"]
overhead = toks("a") - 1
content  = toks(txt) - overhead          # 你的文本每条请求真正占的 token
per_char = content / len(txt)
cost_1000 = per_char * 1000 / 1e6 * price_in   # price_in = 8 折后输入价（$/M）
print(m, overhead, content, round(per_char, 3), round(cost_1000, 5))
```

拿你自己数据的真实样本，对候选模型各跑一次就行。注意新版 GPT 模型要传 `max_completion_tokens` 而不是 `max_tokens`；Claude 自己的计数接口是另一回事。

## 这次实测的边界

一段话、一组三语文本、每个格子一次请求，`max_tokens: 16` 让输出侧保持可忽略。英文长度由内容决定而不是词数，换一种文体每条比例都会小幅变化。模板开销是「每个模型、这个网关、这一天」的实测值；同一个模型 ID 后台换供应商就可能变。不是偶然的东西：1–83 的区间、厂商之间中文 23% 的差距，以及同一 $/M 单价的两个模型为同一页文本收你相差 78% 的钱。

## 参考来源

- 自测数据：11 个模型 × 4 次请求（中、英、日、`a`）发往 `https://api.poixe.com/v1/chat/completions`，2026-12-27 01:50–02:20 CST
- `https://api.poixe.com/v1/models` — 2026-12-27 共 188 个模型 ID
- `https://backend.poixe.com/api/tool/price_v2` — 含 0.8 折的输入价，2026-12-27
- [Poixe 文档 — 计费](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- [poixe.com/pricing](https://poixe.com/pricing) — 官方价 8 折，$5 起充
