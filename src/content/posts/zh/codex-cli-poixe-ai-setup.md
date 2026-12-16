---
title: "Codex CLI 接入 Poixe AI 教程：config.toml 怎么写、选哪个模型、常用命令一览"
pubDatetime: 2026-12-16T16:22:00Z
modDatetime: 2026-12-16T16:22:00Z
description: "用 Poixe AI 跑 OpenAI Codex CLI：安装、config.toml 里的 Base URL 加 /v1 和 wire_api responses、K_CODEX 环境变量、五个 gpt-5.x-codex 模型怎么选，以及省时间的斜杠命令。"
tags: [codex, claude-code, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-poixe-cover.png"
---

![OpenAI Codex CLI 终端会话界面](../../../assets/images/blog/codex-cli-poixe-cover.png)

*Codex CLI 在终端里干活的界面。图片来源：OpenAI Codex CLI / Poixe 文档。*

Codex CLI 是 OpenAI 开源的终端编程 Agent，用 Rust 写的，能在你指定的目录里读代码、改文件、执行命令。默认它想让你登录 OpenAI 账号；换成指向 API 网关，一个密钥就能同时喂 Claude Code、Gemini CLI 和它，不用给几个平台分别充值。

下面是 Poixe 官方文档的配置流程，外加几个第一次跑最容易卡住的点。

![Poixe 文档的 Codex CLI 页面截图](../../../assets/images/blog/codex-cli-poixe-docs.png)

*Poixe 文档的 Codex CLI 页面：安装、config.toml 配置与斜杠命令参考。*

## 先准备

| 项目 | 说明 |
|---|---|
| Node.js + git | `node -v`、`git --version` 都能正常输出 |
| API 令牌 | 在 [Poixe 控制台](https://poixe.com/dashboard) 创建，需支持 OpenAI Responses 协议 |
| Base URL | `https://api.poixe.com/v1`（注意带 `/v1`） |
| 配置文件 | `~/.codex/config.toml` |
| 环境变量 | `K_CODEX` |

安装：

```bash
npm install -g @openai/codex
codex --version
```

## config.toml 这样写

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

再把密钥写进环境变量，别直接写进配置文件：

```bash
echo 'export K_CODEX="你的 Poixe 密钥"' >> ~/.bashrc
source ~/.bashrc
```

这份配置有三个细节，几乎每次第一次连不上都是它们：

- **`base_url` 末尾带 `/v1`。** 和 Claude Code 正好相反（那边用不带 `/v1` 的裸域名），照抄即可。
- **`wire_api = "responses"` 不能少。** Codex 说的是 OpenAI Responses 协议，不是老的 Chat Completions；只支持后者网关它连不上。
- **`env_key` 填的是变量名而非密钥。** Codex 会去 shell 环境里读 `K_CODEX`。

如果还想同时跑 Claude Code，Anthropic 那边的地址用 `https://api.poixe.com`（不带 `/v1`），两个工具各用一个环境变量。

## 五个 Codex 模型怎么选

文档给了五个，分工挺明确：

| 模型 | 适合场景 |
|---|---|
| `gpt-5.2-codex` | 默认主力，综合最强：重构、排错、跨文件改动、多步实现 |
| `gpt-5.1-codex` | 稳定的日常默认，适合当团队统一选项 |
| `gpt-5.1-codex-mini` | 最省钱：小修小补、搭脚手架、简单诊断 |
| `gpt-5.1-codex-max` | 长任务、深任务：大规模重构、迁移、长时间 Agent 循环 |
| `gpt-5-codex` | 保守兼容，需要旧行为或成本更可控时用 |

会话里用 `/model` 随时切换，也可以在启动时 `codex --model gpt-5-codex`。配置里的 `model_reasoning_effort` 管思考深度，往高档调更费 token。

## 第一次跑：先看懂，再动手

进项目目录直接运行 `codex`。首次启动会让你选 ChatGPT 登录或 API Key 模式，走 Key 模式（前提是 `K_CODEX` 已设置）。

文档推荐把复杂需求拆两步。先让它摸清结构：

```bash
codex "先扫描项目结构，找到鉴权和路由入口，给出你打算怎么改的计划，先不要动代码"
```

计划没问题再让它实现：

```bash
codex "按上面的计划实施，改动尽量小，最后跑测试并给我看 /diff"
```

交互模式下 Codex 通常会先讲计划，关键步骤等你批准。

## 值得记的斜杠命令

| 命令 | 作用 |
|---|---|
| `/diff` | 看工作区改动，包括未跟踪的文件 |
| `/review` | 起一个独立审查者读 diff 提建议，**不改你的工作区** |
| `/permissions` | 切换审批模式：Auto、Read-only（只建议）、Full Access |
| `/compact` | 把长对话压成摘要，省上下文 |
| `/init` | 生成 `AGENTS.md`，写清仓库规范、测试命令、禁止改动的目录 |
| `/status` | 当前模型、token 用量、可写目录 |
| `/mention` | 把指定文件或路径塞进上下文 |

脚本和自动化用 `codex exec`：`codex exec --json "run lint and propose fixes"` 输出 JSONL，`-o result.txt` 把最终回复写到文件，`codex exec resume --last` 接着上一轮跑。

## 走网关要多知道的两件事

1. **加密推理内容会被过滤。** Poixe 会去掉 Responses API 里的 `reasoning.encrypted_content` 字段，因为加密的推理片段跨组织、跨 Key 不通用，这是预期行为而不是报错。
2. **长任务和 120 秒限制。** 主接口在 Cloudflare 后面，请求 120 秒会被切。普通 Codex 对话没问题，特别长的流式回合可能中断。文档在 [Base URL 页面](https://docs.poixe.com/en/api-reference/introduction/base-url) 列了不带 CDN 上限的副接口，同一个 Key 换个域名就行。

另外几个小习惯：`/review` 只读不改，建议采纳与否由你决定；联网搜索默认走 OpenAI 维护的缓存索引，要实时结果启动时加 `--search`；Windows 支持还是实验性，建议放在 WSL 里跑。仓库的长期规矩写进 `AGENTS.md`，比每次重复交代省事。

一个密钥、一份余额，Codex 里所有模型都能切着用。这是把 Codex 接到网关最实在的好处：想拿 `gpt-5.2-codex` 和别家模型对比效果，不用再开第二个账单。

## 参考来源

- Poixe 文档 — Codex CLI：https://docs.poixe.com/cn/use-cases/code/codex（2026-12-16 核对）
- Poixe 文档 — Base URL：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 协议兼容说明：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 加密推理内容过滤：https://docs.poixe.com/cn/api-reference/introduction/differences/reasoning-encrypted_content
- OpenAI Codex CLI 参考：https://developers.openai.com/codex/cli/reference
- Poixe AI 价格：https://poixe.com/pricing
