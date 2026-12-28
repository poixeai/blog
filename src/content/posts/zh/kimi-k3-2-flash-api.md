---
title: "Kimi K3.2 Flash API 上线：模型 ID、5 档 reasoning_effort、¥2/¥8 价格与接入代码"
pubDatetime: 2026-12-28T19:25:00Z
modDatetime: 2026-12-28T19:25:00Z
description: "12 月 28 日 Kimi K3.2 Flash 正式上线开放平台，模型 ID kimi-k3.2-flash：100 万上下文、始终开启思考并用 reasoning_effort 选五档强度、输入 ¥2 / 输出 ¥8 每百万 token、缓存命中 ¥0.04。附 curl 调用、固定参数、已知限制，以及权重和 Poixe 中转的进度。"
tags: [kimi, moonshot, kimi-k3-2-flash, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-api-cover.png"
---

![Kimi 开放平台 Kimi K3.2 Flash 文档页](../../../assets/images/blog/kimi-k3-2-flash-api-cover.png)

*Kimi 开放平台的 Kimi K3.2 Flash 页面，截图于 2026-12-29。模型 ID 是 `kimi-k3.2-flash`，文档目前只有中文。*

月之暗面 12 月 22 日发布 Kimi K3.2 Flash，12 月 28 日把它正式挂上了 Kimi 开放平台的 API。这个区别很关键：上周去调的人拿不到 ID，模型只在 Kimi App 和 Kimi Code 里跑；六天后 API 才算落地。

## 模型 ID、端点、上下文

- **模型 ID**：`kimi-k3.2-flash`
- **Base URL**：`https://api.moonshot.cn/v1`（OpenAI 兼容，官方 Python 示例直接用 `openai` SDK）
- **上下文**：1,048,576 token，全长度统一单价
- **输出**：`max_completion_tokens` 默认 131,072，最大 1,048,576
- **输入**：文本、图片、视频（不支持公网图片 URL，见下文）
- **起充**：开放平台最低 10 元，累计充值决定账户等级与限速

```bash
curl https://api.moonshot.cn/v1/chat/completions \
  --header "Authorization: Bearer $MOONSHOT_API_KEY" \
  --header "Content-Type: application/json" \
  --data '{
    "model": "kimi-k3.2-flash",
    "reasoning_effort": "high",
    "messages": [{"role": "user", "content": "用一句话介绍 Kimi K3.2 Flash。"}]
  }'
```

## 价格：一刀切，缓存价是重点

| 计费项 | 每百万 token |
| :- | -: |
| 输入（未命中缓存） | ¥2.00 |
| 缓存命中输入 | ¥0.04（输入价的 2%） |
| 缓存写入 | 按 TTL 单独计费（5min / 1h） |
| 输出 | ¥8.00 |

缓存命中只要输入价的 2%，官方说法是省 98%；缓存写入单独收费，价格看你选哪档 TTL。缓存对重复的请求前缀**自动开启**，默认有效期 5 分钟——如果追问间隔超过 5 分钟，记得传 `prompt_cache_options.ttl` 选 1 小时档，否则每次都要重新付一遍写入费。

另外两点：K3.2 Flash 不按上下文长度分档（我们 12-22 写价格时它还没有 API ID）；批量推理（Batch API）六折只写了 `kimi-k3.1-pro` 和 `kimi-k3`，K3.2 Flash 目前不在批量名单里。

## reasoning_effort：五档，默认是最贵的 max

K3.2 Flash **始终开启思考模式**，官方 FAQ 明确说关不掉。你能控制的是推理强度，用请求顶层的 `reasoning_effort` 字段，五档：`low`、`medium`、`high`、`xhigh`、`max`。

默认是 `max`。官方自己提醒 `max` 档容易过度思考，日常高频任务建议显式设成 `low`、`medium` 或 `high`，只有最难的复杂任务才用 `xhigh` 或 `max`。从 K2 代码直接搬过来的调用如果不设这个字段，等于默认为你选了最长的思考路径，账单和延迟都会涨。

流式响应分两路：`reasoning_content` 是思考增量，`content` 是最终答案。

## 容易踩的细节

- **采样参数是固定的**：`temperature=1.0`、`top_p=0.95`、`n=1`、`presence_penalty=0`、`frequency_penalty=0`，文档明确说不要显式传。
- **多轮对话和工具调用**要把 API 返回的完整 assistant message 原样回传，不能只留 `content`。
- **视觉输入不支持公网图片 URL**：用 base64 或 files 接口拿到的 `ms://<file-id>`，且 `content` 必须是对象数组。
- **联网搜索工具正在更新**，官方不建议近期用于生产流程。
- **越界探索**：官方列出的已知局限之一，编程/Agent 场景下偶尔会访问任务范围外的文件或目录，需要在 prompt 或 `AGENTS.md` 里写清边界。
- **话多**：往往解释得比要求的长，要短答案就明确长度，或用 `json_schema` 结构化输出。

## 官方基准成绩，以及怎么测的

![Kimi K3.2 Flash 官方基准测试表：对比 DeepSeek V4.1 Flash、MiniMax M4、GPT 6.2 Sol、Claude Opus 5.5](../../../assets/images/blog/kimi-k3-2-flash-api-benchmark.jpg)

*官方文档里的基准表，分 Coding、Agentic、Reasoning/Knowledge/Multimodal 三大类。脚注很重要：所有成绩都在 `max` 推理强度下取得，K3.2 Flash 的编程类基准用的是 Claude Code harness。*

官方主打数字：APEX-Agents 76.2、AutomationBench-AA 76.0、GDP.pdf v1.1 - AA 49.0、SWE-sweep 13.8，内部 Kimi Coding Bench 3.3b 74.0；GPQA-Diamond 93.2、MMMU-Pro 83.9、OSWorld v2.1 82.1 属于「不拔尖但稳定」。同一张表里输的地方也很清楚：Claude Opus 5.5 在 FrontierSWE v2（62.3 对 46.2）、SWE-Marathon v1.2（72.5 对 48.3）领先，GPT 6.2 Sol 在 BenchCAD 2.1（73.1 对 42.3）和 HLE-Diamond（64.0 对 39.0）领先。SWE-sweep 的脚注还说明竞品分数取自 MiniMax M4 的技术博客，可能用了不同的 harness。

## 现在能从中转调吗？

Poixe 还不行：12 月 29 日查 `GET https://api.poixe.com/v1/models` 共 188 个 ID，Kimi 系列是 `kimi-k3`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k2.5`、`kimi-k2.6`，还没有 `kimi-k3.2-flash`。开源权重同样没出：同一天在 Hugging Face 的 `moonshotai` 名下能查到 Kimi K3.1 Pro 和 K3，没有 K3.2。想自己部署就再等等，想调 API 目前得用 Kimi 开放平台的 key。

## 参考来源

- Kimi 开放平台：Kimi K3.2 Flash 模型介绍（模型 ID、reasoning_effort、限制）— https://platform.kimi.com/docs/guide/kimi-k3-2-flash-quickstart
- Kimi 开放平台：模型定价 — https://platform.kimi.com/docs/pricing/chat · 上下文缓存 — https://platform.kimi.com/docs/guide/context-caching
- API 上线时间（2026-12-28）：IT之家 https://www.ithome.com/1/048/778.htm · 界面新闻 https://jiemian.com/article/15497353.html
- Hugging Face `moonshotai` 模型列表（无 K3.2 Flash 仓库，2026-12-29 查询）— https://huggingface.co/moonshotai
- Poixe AI：`GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 查询）· 价格 — https://poixe.com/pricing
