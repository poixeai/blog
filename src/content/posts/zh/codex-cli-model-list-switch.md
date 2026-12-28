---
title: "Codex CLI 模型列表怎么查、怎么换：/model、-m、config.toml 默认模型与自定义中转（2026 年 12 月）"
pubDatetime: 2026-12-28T08:15:00Z
modDatetime: 2026-12-28T08:15:00Z
description: "Codex CLI 到底能看到哪些模型（codex debug models）、会话里用 /model 换、命令行用 -m 指定、config.toml 里写默认，以及中转返回「not allowed for provider default under relay format openai_responses」时该怎么办。0.180.0 实测。"
tags: [codex-cli, coding-agents, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-model-list-switch-cover.png"
---

![Codex CLI 文档：用 /model 设置当前模型](../../../assets/images/blog/codex-cli-model-list-switch-cover.png)

*OpenAI Codex 开发者命令文档里「Set the active model with /model」一节。截图：learn.chatgpt.com，2026-12-28。*

Codex CLI 有四个地方能指定模型：命令行参数、会话里的斜杠命令、`config.toml`、还有二进制自带的模型目录，优先级容易搞混。下面以 **0.180.0** 为准，讲清楚每一层怎么写、选择器里到底能看到什么，以及后端换成中转时为什么老是报「model not allowed」。

## 先看 Codex CLI 真正认识的模型列表

终端里的选择器不是全部。要打印 CLI 实际使用的模型目录：

```bash
codex debug models --bundled
```

输出是 JSON。`--bundled` 只看当前二进制内置的目录，不向 OpenAI 的远程端点刷新；去掉这个参数能看到远程刷新给你账号补进来的模型。0.180.0 内置 **15 条，12 条在选择器里可见**：

| 模型 ID | 上下文 | 默认思考档位 | 可选档位 |
|---|---|---|---|
| `gpt-6.3-astra` | 272k | low | low 到 ultra，外加 `persistent` |
| `gpt-6.2-sol` | 500k | low | low / medium / high / xhigh / max / ultra |
| `gpt-6.2-astra` | 272k | low | low 到 ultra |
| `gpt-6-astra` | 272k | low | low 到 ultra |
| `gpt-6.1-sol` | 500k | low | low 到 ultra |
| `gpt-6.1-terra` | 500k | low | low 到 ultra |
| `gpt-6-sol` | 272k | medium | low 到 ultra |
| `gpt-6-luna` | 272k | medium | low 到 max |
| `gpt-5.6-sol` | 272k | low | low 到 ultra |
| `gpt-5.6-terra` | 272k | medium | low 到 ultra |
| `gpt-5.6-luna` | 272k | medium | low 到 max |
| `gpt-5.5` | 272k | medium | low 到 xhigh |

另外三条藏在文件里但选择器不显示：`gpt-daybreak-blue-latest`、`gpt-daybreak-red-latest`（网络安全 Daybreak 权限）和 `codex-auto-review`（`/review` 自动审批用的评审模型）。账号和工作区会再增减，官方文档因此把模型可用性指到[按套餐查](https://learn.chatgpt.com/docs/pricing#feature-availability)。

## 会话里换模型：/model

在输入框敲 `/model` 选，也可以直接带参数：

```text
/model gpt-6.3-astra --reasoning=high
/model --reasoning=xhigh
```

第二种写法只改思考档位、不动模型。换完用 `/status` 确认当前模型和档位。`/fast` 开关 Fast 服务档（目录里没这个档的模型不会显示 `/fast`），`/presets` 能把「模型 + 权限」保存成一个编号，下次按数字调用。

## 只对这一次运行生效：-m

非交互场景用参数：

```bash
codex -m gpt-6.2-sol "总结这次 diff"
codex exec -m gpt-6.2-sol --effort high --json "跑 lint 并给出修复"
```

`-m` / `--model` 在 TUI 和 `codex exec` 都可用，`--effort` 是另一个参数。`codex resume` 同样接受模型覆盖，可以拿新模型接着跑旧线程。`-p/--profile <名字>` 会把 `$CODEX_HOME/<名字>.config.toml` 叠在基础配置上，适合做「便宜模型重构、旗舰模型调 bug」两套配置。0.180.0 有个小变化：`codex --help` 里 `-c/--config` 已经被标成 deprecated，官方建议改用专门参数或直接写 `config.toml`。

## 默认模型写进 config.toml

![Codex 配置文档 Default model 一节：model = "gpt-6.1-sol"](../../../assets/images/blog/codex-cli-model-list-switch-2.png)

*配置基础页：默认模型就是一个 `model` 键。截图：learn.chatgpt.com/docs/config-file/config-basic，2026-12-28。*

```toml
model = "gpt-6.1-sol"
model_provider = "openai"
model_reasoning_effort = "medium"
```

配置参考里还有几个和模型有关的键：`review_model`（`/review` 单独指定模型）、`model_context_window`（改上下文窗口）、`model_verbosity`（GPT-5 系 Responses 的详略，low/medium/high）、`openai_base_url`（把内置 openai 供应商指向别处）、`model_catalog_json`（加载自定义目录文件）。`models.new_thread.model_reasoning_effort` 只管新建线程的默认档位。

## 自定义模型与中转

要跑 OpenAI 目录之外的模型，得自己声明 provider：

```toml
model_provider = "poixe"
model = "gpt-6.2-sol"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "POIXE_API_KEY"
```

Codex 说的是 **Responses** 协议，不是 Chat Completions，「模型不允许」的报错基本都出在这里。**2026 年 12 月 28 日**我们对 `api.poixe.com` 每个模型发了一条很短的 `POST /v1/responses`（当天 Poixe 列了 188 个模型 ID）：

| 发送的模型 | 结果 |
|---|---|
| `gpt-6.2-sol` | **200**（1.8 秒） |
| `gpt-6.1-sol` | **200**（4.0 秒） |
| `deepseek/deepseek-v4-flash` | **200**（1.2 秒） |
| `claude-sonnet-5-6` | 400：「not allowed for provider default under relay format openai_responses」 |
| `gemini-3.8-flash` | 400：同一条错 |
| `kimi-k3` | 400：同一条错 |
| `grok-4.7` | 503：模型过载 |
| `anthropic/claude-sonnet-5-6` | 400：「not allowed for provider anthropic」 |

所以中转的 `/v1/models` 清单不等于 Codex 能用的清单。裸模型名只放行 OpenAI 系；写 `deepseek/deepseek-v4-flash` 能把 DeepSeek 放进 Responses（响应里的 `model` 字段返回 `deepseek-flash`），但同样加 `provider/` 前缀，Claude 和 Gemini 依旧被拒。这几个模型在 Chat Completions 上是正常的，只是 Codex 这种纯 Responses 客户端用不了。

本地模型走另一条路：`codex --oss` 配合 `config.toml` 里的 `oss_provider = "lmstudio"` 或 `"ollama"`。最后别忘了档位：`gpt-6.2-sol` 默认是 `low`，难题上加 `--effort high` 或 `/model --reasoning=xhigh`，差别很明显。

## 参考来源

- [Codex CLI — Developer commands](https://learn.chatgpt.com/docs/developer-commands?surface=cli)（`/model`、`codex debug models`，2026-12-28 查阅）
- [Codex CLI — Config basics](https://learn.chatgpt.com/docs/config-file/config-basic) 与 [Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference)（2026-12-28 查阅）
- codex-cli 0.180.0 实测：`codex --version`、`codex --help`、`codex exec --help`、`codex debug models --bundled`（2026-12-28）
- `https://api.poixe.com/v1/models`（188 个 ID）与逐模型 `/v1/responses` 请求（2026-12-28）
- [Poixe AI 价格页](https://poixe.com/pricing)
