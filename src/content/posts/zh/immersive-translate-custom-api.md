---
title: "沉浸式翻译自定义 API 怎么配：OpenAI 兼容接口、429 报错与模型选择（2026）"
pubDatetime: 2026-12-19T03:20:00Z
modDatetime: 2026-12-19T03:20:00Z
description: "沉浸式翻译自定义 API Key 怎么填：OpenAI（Azure OpenAI）服务、自定义 API 地址为什么要写到 /chat/completions、默认每秒 10 个请求导致的 429 怎么降、Pro/Max 会员价格对比，以及接中转站后每个 model 的真实单价。"
tags: [immersive-translate, openai-compatible, api-gateway, translation]
draft: false
ogImage: "../../../assets/images/blog/immersive-translate-custom-api-zh-cover.png"
---

![沉浸式翻译官网首页](../../../assets/images/blog/immersive-translate-custom-api-zh-cover.png)

*沉浸式翻译官网首页（2026-12-19 截取）：宣称 3000 万+ 用户，内置 OpenAI、Claude、Gemini、DeepSeek、DeepL 等翻译引擎，同时也支持填自己的 OpenAI 兼容 API。*

沉浸式翻译大概是很多人装完就再也不管的浏览器插件：网页逐段双语对照、保留原文，顺带还能翻 PDF、视频字幕和电子书。它的 Pro / Max 会员直接打包了 OpenAI、Claude、Gemini、DeepSeek 等模型，所以最常被问的就是——能不能换成自己的 API Key？能。翻译服务里选「OpenAI（Azure OpenAI）」，把自定义 API 地址改成你的中转站即可。下面是具体配置、最容易踩的报错，以及自备 Key 和买会员到底哪个划算。

## 开始前要准备的三样东西

- **一个 API Key**：来自 OpenAI 兼容的厂商或中转平台。
- **完整的 chat completions 地址**：沉浸式翻译的「自定义 API 地址」不是 Base URL，要写完整端点，例如 `https://api.poixe.com/v1/chat/completions`。
- **一个真实存在的模型 ID**：照抄 `GET /v1/models` 里的写法，中转平台的 ID 通常是连字符（`claude-haiku-5-5`），不是点号（`claude-haiku-5.5`）。

## 配置步骤：把插件指到自己的 API

1. 打开设置页 `dash.immersivetranslate.com`（插件里的「更多设置 / Options」）。
2. 翻译服务选 **OpenAI（Azure OpenAI）**。
3. 填入 API Key。官方文档特别说明：多个 Key 可以用英文逗号 `,` 分隔，插件会自己做负载均衡。
4. 展开「更多设置」，填**自定义模型名称**和**自定义 API 地址**（`https://api.poixe.com/v1/chat/completions`）。
5. 保存后随便翻一个页面，悬停悬浮球确认当前服务。某段翻译出现红色感叹号时，把鼠标移上去，提示里就是上游返回的真实报错。

文档里还有另一条更进阶的路：**Custom API（ImmersiveL）**。它不是 OpenAI 代理，而是一个要你自己实现的协议——插件会 POST JSON `{source_lang, target_lang, text_list}`，要求返回 `{translations: [{detected_source_lang, text}], ...}`，还要用占位符把 emoji 和行内标签原样保住。这是给自建翻译后端的人用的；用中转 Key 走上面的 OpenAI 服务就够了。

## 为什么地址总是填错

几乎所有 OpenAI 兼容的 SDK 和网关都把一个地址拆成两半：Base（`https://api.poixe.com/v1`）和客户端自己拼的路径（`/chat/completions`）。沉浸式翻译的 OpenAI 服务不拼路径——「自定义 API 地址」填的就是端点本身。只填 Base URL，插件会往 `/v1` 发 POST，上游回 404 或 405，页面就只剩一个感叹号。把 `/chat/completions` 补上就完了。

![沉浸式翻译价格页](../../../assets/images/blog/immersive-translate-custom-api-zh-2.png)

*沉浸式翻译价格页（2026-12-19 截取，页面默认勾选年付）：Pro ¥49/月、年付 ¥588/年；Max ¥133.25/月、年付 ¥1,599/年；都带 3 天免费试用。*

## 429 报错：默认请求频率太高

官方 FAQ 里最常见的报错就是 **429**：短时间请求太多。网页翻译会把很多段落拆成独立请求发出去，而插件从 0.5.0 版本起默认每秒最多 **10 个请求**。文档给的建议是把每秒最大请求数调低，**5 个/秒** 会稳定不少，翻电子书时尤其明显。这类 429 要是来自谷歌翻译，通常说明出口 IP 被限流，跟你自己的 Key 没关系；在大陆用谷歌翻译失败，FAQ 的解法是把 `translate.googleapis.com` 加进代理规则。

## 买会员还是自备 Key

会员方案按 Token 计费，额度写得挺清楚：

| 方案（2026-12-19） | 价格 | 内容 |
|---|---|---|
| 免费版 | ¥0 | 谷歌翻译、微软翻译、硅基流动翻译、GLM-4 FLASH、混元翻译等普通引擎；网页/PDF 翻译不限次数（受防滥用与公平使用规则约束） |
| Pro | ¥49/月，年付 ¥588/年 | 高级翻译模型 2000 万 Token/月（DeepSeek V4.1 Flash 1214、Qwen3.8-Flash、Gemini 3 Flash、GPT-6 Luna、GLM-4.7、DeepL Pro） |
| Max | ¥133.25/月，年付 ¥1,599/年 | 顶级模型 200 万 Token/月（GPT-6.2 Sol、Gemini 4 Neon、Kimi K2.6、Claude Sonnet 5.5、GLM-5.4、Qwen4-Max）＋高级模型 5000 万 Token/月 |

两个付费档都送 3 天试用。额度是按 Token 走的——翻几本长篇 PDF 或批量电子书，很容易见底，这时候按量计费的中转 Key 才开始划算。

Poixe AI 官方价 8 折，$5 起充。下面是 2026-12-19 当日公开价格接口里的 8 折单价（每百万 Token）：

| 模型 | 输入（8 折） | 输出（8 折） | 适合 |
|---|---|---|---|
| `qwen-turbo` | $0.032 | $0.064 | 日常网页、短段落，量大省钱 |
| `claude-haiku-5-5` | $0.08 | $0.40 | 翻得快、中文自然 |
| `deepseek-flash` | $0.24 | $0.96 | 中英技术文档（高峰价，空闲时段官方价减半） |
| `gemini-3.8-flash` | $0.60 | $3.00 | 图多、格式杂的长 PDF |
| `gemini-4-hydrogen` | $1.20 | $6.00 | 100 万上下文，整本书 |
| `claude-sonnet-5-5` | $1.60 | $8.00 | 文学、法律类需要语感的文本 |

平台上目前 185 个模型、约 106 个免费，都挂在同一个 OpenAI 兼容端点 `https://api.poixe.com/v1` 后面。按官方文档的实测口径（`gpt-3.5-turbo` 约 $1 翻 66 万英文字符，折算约 50 万 Token），同样的量放在 8 折的 `qwen-turbo` 上大约只要几美分（按输入输出各半粗算）。

## 配好之后注意这几点

- **模型 ID 比 Key 更容易写错**。ID 不存在时请求直接 4xx，提示里是上游原文，不会告诉你「模型名错了」。
- **翻译是大量小请求**。偶发 429 先把每秒请求数降到 5，再怀疑 Key。
- **免费模型够用来读网页**。先拿免费模型验证配置通不通，对术语和语气有要求时再换付费模型。
- **3 天试用是现成的对照实验**。同一篇文章先用 Pro 翻一遍，再用自己的 Key + `claude-haiku-5-5` 翻一遍，对比质量和成本。

## 参考来源

- 沉浸式翻译文档，OpenAI（Azure OpenAI）— https://immersivetranslate.com/zh-Hans/docs/services/openai/
- 沉浸式翻译文档，自定义接口翻译（ImmersiveL / Custom API）— https://immersivetranslate.com/zh-Hans/docs/services/custom/
- 沉浸式翻译文档，常见问题（429、谷歌翻译在大陆）— https://immersivetranslate.com/zh-Hans/docs/faq/
- 沉浸式翻译价格页 — https://immersivetranslate.com/zh-Hans/pricing/
- 沉浸式翻译官网 — https://immersivetranslate.com/zh-Hans/
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 文档，接口地址 — https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 定价页 — https://poixe.com/pricing
