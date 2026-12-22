---
title: "Pi CLI 配置自定义 API：models.json 写法、API Key 放在哪、188 个模型的 8 折价表（2026 年 12 月）"
pubDatetime: 2026-12-22T14:10:00Z
modDatetime: 2026-12-22T14:10:00Z
description: "Pi CLI 内置几十家 provider，但不含你要用的中转网关——加一个 provider 只用到 ~/.pi/agent/models.json。这篇给出一份能直接用的 OpenAI 兼容配置（baseUrl、api、apiKey 支持 $ENV、模型列表），讲清 Pi 的凭证优先级，列出 9 个主流模型在 Poixe AI 的 8 折价和月账单估算，以及几个坑：模型 ID 不校验、改内置 provider 与新增的区别、compat 开关别乱开、auth.json 别提交。"
tags: [pi, api-gateway, models-json, api-key, 中转]
draft: false
ogImage: "../../../assets/images/blog/pi-cli-poixe-api-cover.png"
---

![earendil-works/pi 的 GitHub 仓库页：12.83 万星、MIT 许可证、v1.11.0 版本](../../../assets/images/blog/pi-cli-poixe-api-cover.png)

*`github.com/earendil-works/pi`，2026 年 12 月 22 日截图：12.83 万星、MIT、最新版本 v1.11.0。*

Pi CLI 是 Earendil 做的终端编码 Agent，特点是小：只有 4 个工具，系统提示词加工具定义不到 1000 token（Earendil 自己写的），在 GitHub 上攒了 12.83 万星，Shopify、Cloudflare、DeepSeek 等公司在用。它不绑模型，但**并不是每家网关都内置**——如果你要它接一个 OpenAI / Anthropic 兼容的中转站，得自己在 `models.json` 里加一个 provider。

下面这份配置是 **Pi CLI 接 Poixe AI**（或者任意 OpenAI 兼容端点）的写法，后面附上算账用的价表。

## 安装，以及配置文件在哪

```bash
curl -fsSL https://pi.dev/install.sh | sh     # macOS / Linux
npm install -g --ignore-scripts @earendil-works/pi-coding-agent   # 需要 Node 22.19+
pi --version
```

配置放在「agent 目录」，默认 `~/.pi/agent`（可用 `PI_CODING_AGENT_DIR` 改位置）：

| 文件 | 放什么 |
|---|---|
| `settings.json` | 偏好、默认值、资源路径 |
| `models.json` | 自定义端点、模型、覆盖项 |
| `auth.json` | 用 `/login` 存下的 Key 和 OAuth 凭据 |

## models.json 怎么写

加一个 provider，`api` 写 `"openai-completions"`，`baseUrl` 填网关的 `/v1` 根地址：

```json
{
  "$schema": "https://pi.dev/schemas/models.schema.json",
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "$POIXE_API_KEY",
      "models": [
        { "id": "claude-sonnet-5-6" },
        { "id": "claude-opus-5-6" },
        { "id": "gpt-6.3-astra" },
        { "id": "deepseek-v4-flash" },
        { "id": "gemini-helium" }
      ]
    }
  }
}
```

![Pi 文档「Configure a compatible endpoint」一节的 models.json 示例](../../../assets/images/blog/pi-cli-poixe-api-2.png)

*Pi 文档「Choose a Model → Configure a compatible endpoint」（docs.pi.dev/latest/models，页面标注最后更新 2026-12-15）。*

然后：

```bash
export POIXE_API_KEY=sk-...        # 别提交进仓库
pi --model poixe/claude-sonnet-5-6
```

进入 Pi 之后，`/model` 可以搜模型，而且**每次打开 `/model` 都会重新读 `models.json`**，不用重启。`pi --provider poixe --model sonnet` 把查找限定在这一个 provider；`--api-key` 是一次性的 Key 覆盖。`apiKey` 和 `headers` 的值支持 `$NAME`、`${NAME}`、字面量，或者以 `!command` 开头取命令输出。

凭证优先级：运行时 `--api-key` → `auth.json`（`/login` 存的）→ `models.json` 里的 `apiKey` → provider 的环境变量。Key 好像没生效时先对一下这条。

## 8 折价表，以及一个月大概多少钱

Poixe 上这些模型是官方价 8 折（`level_config 2000: 0.8`）。单位都是美元 / 百万 token，顺序是输入 / 缓存读取 / 输出，2026 年 **12 月 22 日** 从价格接口抓的数字。当天 `/v1/models` 共 **188 个 ID**，$5 起充。

| 模型 | 模型 ID | 官方价（入/缓存/出） | Poixe 8 折 | 月账单* |
|---|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | 4.00 / 0.20 / 20.00 | 3.20 / 0.16 / 16.00 | $61.92 |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | 2.00 / 0.10 / 10.00 | 1.60 / 0.08 / 8.00 | $30.96 |
| Claude Fable 5.2 | `claude-fable-5-2` | 8.00 / 0.20 / 40.00 | 6.40 / 0.16 / 32.00 | $119.52 |
| GPT-6.3 Astra | `gpt-6.3-astra` | 8.00 / 0.40 / 40.00 | 6.40 / 0.32 / 32.00 | $123.84 |
| Kimi K3 | `kimi-k3` | 2.94 / 0.29 / 14.71 | 2.35 / 0.23 / 11.77 | $48.62 |
| Gemini Helium | `gemini-helium` | 1.50 / 0.075 / 7.50 | 1.20 / 0.06 / 6.00 | $23.22 |
| DeepSeek V4 Pro | `deepseek-v4-pro` | 1.34 / 0.045 / 4.03 | 1.07 / 0.04 / 3.22 | $13.86 |
| DeepSeek V4.1 Flash | `deepseek-v4-flash` | 0.30 / 0.006 / 1.19 | 0.24 / 0.005 / 0.96 | $3.71 |
| Qwen3-Coder 480B | `qwen3-coder-480b-a35b-instruct` | 0.82 / 0 / 3.28 | 0.66 / 0 / 2.62 | $9.84 |

\*这是一个假设，不是报价：每月 3000 万输入 token、其中 90% 命中缓存，外加 300 万输出 token。用量结构一变排名就变——上面几个旗舰模型输出 token 的单价是输入的 8–20 倍。

## 想走 Anthropic 协议的话

Poixe 同时提供 Anthropic Messages 入口 `https://api.poixe.com`（**不带 `/v1`**），Pi 的 `api` 字段也支持 `"anthropic-messages"`。两条协议的模型 ID 完全一样；至于 Anthropic 原生这条是不是比 `openai-completions` 更划算，我们没有逐条实测，建议你把上面那份 OpenAI 兼容配置当已知可用路径。

## 几个坑

1. **Pi 不校验模型 ID。**`id` 写错不会报配置错误，只会在请求时收到网关的 404/400。ID 从 `curl https://api.poixe.com/v1/models` 里抄。
2. **改内置 provider 不等于新增一个。**`{"anthropic": {"baseUrl": "..."}}` 只是把 Anthropic 的地址改指向，模型列表和鉴权还是 Anthropic 那套；另起一个 key（像上面的 `poixe`）更清楚。
3. **`compat` 开关别乱开。**文档原话：「Compatibility settings should describe verified differences in the endpoint's request or response behavior. Do not enable them based only on an endpoint advertising OpenAI or Anthropic compatibility.」
4. **`cost` 只是显示用，可以不写。**要写的话四个字段（`input`、`output`、`cacheRead`、`cacheWrite`）都必填——别瞎猜，上表给的是前三个。
5. **推理模型可能要配 `thinkingFormat`。**DeepSeek 的 `thinking.type` 和 OpenRouter 的 `reasoning.effort` 写法不同，用 `thinkingFormat`（或 `thinkingLevelMap`）告诉 Pi 该发什么。
6. **Pi 不是 Claude Code。**它默认没有 sub-agent 和 plan mode，要靠扩展自己加；这种极简也正是 TechCrunch 引用的研究里，同一个模型在 Pi 上成本大约只有 Claude Code 一半的原因。

## 参考来源

- Pi 文档「Choose a Model」「Configuration」「Models Configuration」「Command Line」：https://docs.pi.dev/latest/models · https://docs.pi.dev/latest/configuration · https://docs.pi.dev/latest/models-configuration · https://docs.pi.dev/latest/cli
- Pi 仓库与 README（MIT、12.83 万星，GitHub API 2026-12-22）：https://github.com/earendil-works/pi · https://api.github.com/repos/earendil-works/pi
- Earendil《Pi, Minimal and Performant》（2026-08-04）：https://earendil.com/posts/pi-autoresearch-and-databricks/
- TechCrunch《Earendil releases Pi Roam》（2026-12-21）：https://techcrunch.com/2026/12/21/earendil-releases-pi-roam-an-open-source-agentic-operating-system/
- Poixe AI 价格与模型：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing · https://docs.poixe.com
