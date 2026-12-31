---
title: "CodeBuddy 自定义模型怎么配：models.json 接 Poixe AI 实测（CLI 2.192.0，2026 年 12 月）"
pubDatetime: 2026-12-31T00:15:00Z
modDatetime: 2026-12-31T00:15:00Z
description: "CodeBuddy Code 从 ~/.codebuddy/models.json 读自定义模型，url 必须写完整的 /v1/chat/completions。给一份 2.192.0 实测过、直接指向 Poixe AI 的配置文件，以及官方文档不让用、但实测能通的 CODEBUDDY_BASE_URL 三个环境变量。"
tags: [codebuddy, api-gateway, coding-agents, poixe]
draft: false
ogImage: "../../../assets/images/blog/codebuddy-custom-model-cover.png"
---

![CodeBuddy 官方文档 models.json 页面，2026-12-31 截图](../../../assets/images/blog/codebuddy-custom-model-cover.png)

*腾讯云 CodeBuddy CLI 文档里的 `models.json` 页面（2026 年 12 月 31 日截图）。这个文件同时给 CodeBuddy Code 命令行和 IDE 插件里的自定义模型使用。*

CodeBuddy 是腾讯的编程 Agent，有 IDE 插件和 `codebuddy` 命令行。想让它走中转 API，翻遍 Poixe 的文档会发现只有 Claude Code、Codex CLI、Gemini CLI、OpenCode，没有 CodeBuddy——只能自己啃腾讯那份 models.json 文档。

下面这套配置 **2026 年 12 月 31 日**在 CodeBuddy Code **2.192.0**（`codebuddy --version`）上跑过，也把每一处故意配错后会发生什么记了下来。

## CodeBuddy 从哪读自定义模型

两个文件，格式一样：

| 级别 | 路径 | 说明 |
|---|---|---|
| 用户级 | `~/.codebuddy/models.json` | 对所有项目生效 |
| 项目级 | `<项目>/.codebuddy/models.json` | 同一个 `id` 优先项目级 |

`availableModels` 是例外：项目级会整份覆盖用户级，不合并。两个文件都支持热重载（约 1 秒防抖），改完不用重启。用这种方式加的模型，在模型选择器里带 `custom` 标签。

## 指向 Poixe 的 models.json

```json
{
  "models": [
    {
      "id": "deepseek-v4-flash",
      "name": "Poixe DeepSeek V4 Flash",
      "vendor": "Poixe AI",
      "apiKey": "${POIXE_API_KEY}",
      "maxInputTokens": 128000,
      "maxOutputTokens": 8192,
      "url": "https://api.poixe.com/v1/chat/completions",
      "supportsToolCall": true,
      "supportsImages": false
    }
  ],
  "availableModels": ["deepseek-v4-flash"]
}
```

```bash
export POIXE_API_KEY=sk-...   # 或写进 ~/.bashrc / ~/.zshrc
codebuddy --model deepseek-v4-flash
```

两个细节值得单独说。第一，官方文档（12 月 31 日版）里顶层的 `models` 是**数组**，但不少第三方教程还写成「以模型 ID 为 key 的对象」；我们实测用的是数组，CLI 认。第二，`apiKey` 和 `url` 都支持 `${变量名}` 引用，key 可以不用明文写进文件。

![CodeBuddy 文档 Configuration Structure 小节：models 数组和 availableModels 白名单](../../../assets/images/blog/codebuddy-custom-model-2.png)

*CodeBuddy 文档里的配置结构表（2026 年 12 月 31 日）：`models` 是数组，`url` 要写完整路径，`url` 和 `apiKey` 支持 `${VAR}`。*

## url 写错就是 404

CodeBuddy 要的是**完整请求路径**，不是 base URL：

- 正确：`https://api.poixe.com/v1/chat/completions`
- 错误：`https://api.poixe.com/v1`（其它工具抄过来的通常就是这个）

唯一的例外是写了 `"api": "openai-responses"` 的条目，那时 `url` 填 base（`https://api.poixe.com/v1`），由 CLI 自己拼 `/responses`。不写这个字段的话，官方说明是只支持 OpenAI chat completions 格式。

## 几个关键字段

| 字段 | 作用 | 坑 |
|---|---|---|
| `id` | 请求里带的模型 ID | 必须和网关列表里的 ID 完全一致 |
| `url` | 完整端点 | 少了 `/chat/completions` 直接 404 |
| `apiKey` | key 或 `${VAR}` | 变量没定义时 `${...}` 会原样保留，每次调用都失败 |
| `maxInputTokens` / `maxOutputTokens` | 上下文压缩和输出上限 | 设小了长文件会被悄悄截断 |
| `supportsToolCall` | 开关 Agent 的改文件/跑命令能力 | 忘了开就只是个聊天框 |
| `supportsImages` | 图片输入 | 模型支持再开 |
| `supportsReasoning` | 推理模式 | 可选 |
| `availableModels` | 模型选择器白名单 | 一旦设置，内置模型也会一起消失 |

## 命令行验证

```bash
codebuddy -p "reply with the single word: pong" --model deepseek-v4-flash
```

`-p` 是非交互模式。环境变量文档里写了：非交互模式（`-p`）永远用 `CODEBUDDY_API_KEY` 这把 key。

## 实测过程和报错长什么样

1. 装：`npm install -g @tencent-ai/codebuddy-code`（本机 Node 26，文档还给了 pnpm、yarn、bun 和 Homebrew 的 `Tencent-CodeBuddy/tap`），`codebuddy --version` 输出 `2.192.0`。
2. 用上面那份 `models.json`，`apiKey` 故意填一个**无效 key**，全程不登录腾讯账号，直接 `-p`。
3. CodeBuddy 把请求打到了配置的地址，回的是 Poixe 自己的报错：`400 Incorrect API key provided.`。如果路径写错，网关会返回 404，所以这说明请求确实落在了 chat completions 路由上，只是 key 是假的。

第 3 条挺实用：想验证自定义模型配好没，拿个无效 key 跑一次就行，一分钱不花。

## 官方不让用、但实测能通的环境变量

环境变量那一页对 `CODEBUDDY_BASE_URL` 说得很直白：不要用它接第三方模型，第三方模型要在 `models.json` 里配。

我们还是试了，先把 `models.json` 挪走：

```bash
export CODEBUDDY_BASE_URL=https://api.poixe.com/v1
export CODEBUDDY_API_KEY=sk-invalid
export CODEBUDDY_MODEL=deepseek-v4-flash
codebuddy -p "reply pong"
```

2.192.0 上同样返回 `400 Incorrect API key provided.`，说明这三个变量实际是会打到第三方端点的。但注意和 `models.json` 的差别：这里的 `CODEBUDDY_BASE_URL` 填的是 **base**（`/v1`），CLI 自己拼 `/chat/completions`。如果你要配多个模型、各自的上下文和输出上限，还是回到 `models.json`；环境变量只适合临时跑一个模型。

## 四个容易翻车的地方

1. **给 Claude 或 Gemini 配 Responses。** 别在这些条目上加 `"api": "openai-responses"`。Poixe 的 `/v1/responses` 白名单只放 OpenAI 系的裸模型名，Claude、Gemini、Qwen、Kimi 在这个格式下都会 400，反而是 6 个 Codex 的 ID 只能走那里。这些模型老老实实走 chat completions。
2. **抄了别家中转的模型 ID。** Poixe 是扁平连字符（`claude-sonnet-5-6`、`kimi-k3`、`deepseek-v4-pro`），不是 `anthropic/claude-sonnet-5.6` 那种写法。粘之前先 `GET https://api.poixe.com/v1/models` 查一遍——12 月 31 日是 188 个 ID。
3. **项目级文件覆盖了用户级。** 项目里 `.codebuddy/models.json` 的同名 `id` 会顶掉用户级配置，按仓库切换很方便，但被提交进仓库后很容易查半天。
4. **`availableModels` 随手加。** 它是整份白名单，内置模型也一起被挡掉。

Poixe 这边：价格按官方价 0.8 折结算，$5 起充，约 106 个免费模型（2026 年 12 月页面口径）。把整个 Agent 挂上去之前，先在定价页看一眼各模型的折后单价。

## 参考来源

- CodeBuddy CLI 文档 models.json 配置指南：https://www.codebuddy.ai/docs/cli/models
- CodeBuddy CLI 文档 环境变量：https://www.codebuddy.ai/docs/cli/env-vars
- CodeBuddy CLI 文档 安装：https://www.codebuddy.ai/docs/cli/installation
- Poixe AI 模型列表（188 个 ID，2026-12-31 查询）：https://api.poixe.com/v1/models
- Poixe AI 定价：https://poixe.com/pricing
- Poixe AI 文档：https://docs.poixe.com
