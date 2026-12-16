---
title: "Cherry Studio 接入 Poixe AI：填一个 API 地址，一个密钥聊遍所有模型"
pubDatetime: 2026-12-16T15:32:00Z
modDatetime: 2026-12-16T15:32:00Z
description: "在 Cherry Studio 里添加自定义提供商用 Poixe AI：提供商类型选 OpenAI、填 API 地址和密钥、手动添加模型名，还有“检测”按钮为什么一直失败、模型名为什么老写错。"
tags: [cherry-studio, api-gateway, chat-clients]
draft: false
ogImage: "../../../assets/images/blog/cherry-studio-poixe-config.png"
---

![Cherry Studio 模型服务设置里配置好的 Poixe AI](../../../assets/images/blog/cherry-studio-poixe-config.png)

*Poixe 文档 Cherry Studio 演示截图：设置 → 模型服务 → Poixe AI → 密钥、API 地址、添加模型。*

Cherry Studio 是个国产桌面 AI 客户端，Windows / macOS / Linux 都有，多模型对话、本地知识库、生图、翻译都在一个窗口里。它唯一不附带的是模型额度。把它指向一个 API 中转站，一个密钥就能同时用 Claude、GPT、Gemini、Grok、DeepSeek，不用装一堆厂商插件，也不用给五个平台分别充值。

Poixe 官方文档里有 Cherry Studio 的专门页面，一共五步。下面按文档复述，顺便把容易卡住的地方标出来。

## 先准备三样东西

| 要什么 | 从哪拿 |
|---|---|
| API 密钥 | 在 [控制台](https://poixe.com/dashboard) 创建一个令牌 |
| API 地址 | `https://api.poixe.com/` |
| 模型名 | 从[模型列表](https://docs.poixe.com/cn/docs/models-pricing/models)复制精确的 ID |
| 客户端 | [cherry-ai.com](https://www.cherry-ai.com/) 下载 |

## 五步配好

1. **设置 → 模型服务**。点左下角的齿轮进设置，打开「模型服务」。
2. **添加自定义提供商**。在提供商列表底部点「+ 添加」，起个一眼能认出的名字，比如 Poixe。**提供商类型选 OpenAI**——文档推荐这么选，兼容大多数聊天场景。
3. **填密钥和地址。**

   | 字段 | 填什么 |
   |---|---|
   | API 密钥 | 你的 Poixe 令牌（`sk-...`） |
   | API 地址 | `https://api.poixe.com/` |

   填完 API 地址，下面会显示实际拼接出来的接口地址，正常情况下是 `https://api.poixe.com/v1/chat/completions`。如果看到的是 `/v1/v1/...`，说明你粘的地址里已经带了版本号，去掉，只留域名。
4. **手动添加模型**。自定义提供商不会自动拉取模型列表，在提供商配置页底部点「+ 添加」，把模型名一个个敲进去（文档举的例子是 `gpt-4o`、`gpt-5.2`、`gemini-2.5-pro`）。
5. **回聊天页，在模型下拉框里选中刚加的模型，开始聊。**

> **最容易踩的坑：** API 密钥右边的「检测」按钮，在还没添加任何模型的时候一定会失败。因为检测本身要发一次真实请求，必须有一个模型可调。文档明确写了这一点——先加模型，再点检测。

## 模型名别凭记忆敲

各家写法不一样，Poixe 用的是连字符，不是厂商的点号：`claude-sonnet-5-5` 而不是 `claude-sonnet-5.5`，`gpt-5.2` 倒是原样。如果某个模型一用就报找不到模型，先怀疑 ID，从模型列表里复制，不要手打。

## 出问题先看这张表

| 现象 | 多半是 | 怎么办 |
|---|---|---|
| 发消息提示连接失败 | 密钥不对，或者 API 地址多带了路径 | 重新粘 `https://api.poixe.com/`，重新复制令牌 |
| 点「检测」立刻失败 | 还没加模型 | 先加一个模型再测 |
| 一个模型能用，另一个报 404 | 手动输入的模型名打错了 | 从模型列表复制完整字符串 |
| 长思考、长回答跑到一半断掉 | 主接口走 Cloudflare CDN，有 **120 秒**强制超时 | 把 API 地址换成下面的副接口 |

[接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)页面列了两个副接口，裸机直连、不经 CDN、没有 120 秒限制（理论上限约 600 秒）：`https://api-eu-central-1-dc8.poixe.com` 和 `https://api-eu-central-1-dc15.poixe.com`。两个都是单点，建议都记下来，哪个卡了换另一个。令牌和协议都不用改，只换域名。

## 为什么要绕一层网关

- **一个密钥覆盖全家族。** ChatGPT、Claude、Gemini、Grok、DeepSeek、豆包、Qwen、Kimi 都在一个令牌下面，支持 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages 和 Gemini 四套协议。
- **各个工具共用额度。** Cherry Studio 里用的这个密钥，同样能喂给 Claude Code、Codex CLI、Gemini CLI 和 OpenCode，不用每换一个客户端就重新申请一遍。
- **有免费模型可以先试。** 模型名带 `:free` 后缀的可以免费调用，先拿它验证 Cherry Studio 配得对不对，再花余额。
- **价格摆在明面上。** 每个模型的单价和倍率都在 [poixe.com/pricing](https://poixe.com/pricing) 上，不是藏在某个客户端专属订阅里。

整套配置说穿了就是：一个自定义提供商、一个密钥、手动敲进去的模型 ID。剩下的提示词、助手、知识库、翻译，和你用别家提供商时完全一样。

## 参考来源

- [Poixe 文档 — Cherry Studio](https://docs.poixe.com/cn/use-cases/chat/cherry-studio)（2026-12-16 核对）
- [Poixe 文档 — 接口地址（主接口、副接口、备用接口与 120 秒超时）](https://docs.poixe.com/cn/api-reference/introduction/base-url)
- [Poixe 文档 — 支持的模型](https://docs.poixe.com/cn/docs/models-pricing/models)
- [Poixe 文档 — 速率限制](https://docs.poixe.com/cn/docs/models-pricing/rate-limits)
- [Cherry Studio 官网](https://www.cherry-ai.com/)
- [Poixe AI 价格](https://poixe.com/pricing)
