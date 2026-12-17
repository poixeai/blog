---
title: "Aider 接入 Poixe AI 教程：OPENAI_API_BASE、openai/ 模型前缀与 unknown model 报错（2026）"
pubDatetime: 2026-12-17T02:05:00Z
modDatetime: 2026-12-17T02:05:00Z
description: "Aider 只要两个环境变量加一个 openai/ 前缀就能接任意 OpenAI 兼容端点。附 Poixe AI 可用配置、.aider.conf.yml、weak-model、提示缓存与 120 秒超时。"
tags: [aider, coding-agents, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/aider-poixe-cover.png"
---

![Aider 官方文档：OpenAI compatible APIs 页](../../../assets/images/blog/aider-poixe-cover.png)

*Aider 的 OpenAI compatible APIs 文档（2026-12-17 实拍）：两个环境变量，然后 `aider --model openai/<model-name>`。*

在各种 agentic IDE 里，Aider 算老派那一个：终端里的结对编程工具，直接改你 git 仓库里的文件并自动提交。它的自带端点接入方式仍然是同类工具里最简单的——没有配置 schema，没有登录流程，两个环境变量——但也正因为简单，配错的人最多。

下面是一份能跑通的 Aider + Poixe AI 配置，Aider 不知道端点上的哪些事，以及端点换成中转时真正要紧的两个参数。

## 两个变量和一个前缀

```bash
python -m pip install aider-install
aider-install

export OPENAI_API_BASE=https://api.poixe.com/v1
export OPENAI_API_KEY=$POIXE_API_KEY

cd /path/to/your/repo
aider --model openai/claude-sonnet-5-5
```

Windows 用 `setx OPENAI_API_BASE ...`、`setx OPENAI_API_KEY ...`，改完重开终端。

这段里有三个最容易错的地方：

- **`/v1` 必须带。** Aider 底层走 LiteLLM，会自己往 base 后面拼 `/chat/completions`。这和 Claude Code 的 Anthropic 路线正好相反，后者填 `https://api.poixe.com`，不带 `/v1`。
- **`openai/` 是路由前缀，不是模型名的一部分。** 它告诉 LiteLLM 走 base URL 上的 `/chat/completions`；去掉它，Aider 会把这串名字当成某家厂商的原生模型去找。
- **模型 ID 要用端点上的原样写法。** Poixe 上 Claude 写作 `claude-sonnet-5-5`，不是 `anthropic/claude-sonnet-5.5`。

## 写进 .aider.conf.yml 或 .env

Aider 会依次读家目录、仓库根目录、当前目录下的 `.aider.conf.yml`（后面的覆盖前面的），`.env` 也是同样三个位置。

```yaml
# .aider.conf.yml
model: openai/claude-sonnet-5-5
openai-api-base: https://api.poixe.com/v1
weak-model: openai/claude-haiku-5-5
cache-prompts: true
timeout: 120
```

| 配置项 | 作用 | 为什么中转要管 |
|---|---|---|
| `weak-model` | 写 commit message、压缩聊天历史用的模型 | 默认跟着主模型走，指到便宜模型上，别拿 Sonnet 的钱干杂活 |
| `cache-prompts` | 给可缓存前缀打标记 | Poixe 有 Claude Code 同款缓存亲和，长会话命中缓存后输入按折扣价计费 |
| `timeout` | API 超时秒数 | Poixe 主域名过 Cloudflare 在 120 秒断流，设短一点能把「卡死」变成明确的报错 |
| `model-metadata-file` | 指定模型的上下文窗口和单价 | 不配的话，Aider 对未知模型的 token/费用数字全靠猜 |
| `check-model-accepts-settings` | 模型不支持的参数就不发 | 省掉一堆 400 |

Aider 示例配置文件里提到一句：YAML 里只能放 OpenAI 和 Anthropic 的 Key，其它 Key 走 `.env`。

## 端点上有 186 个模型，Aider 并不知道

Aider 不会去读 `/v1/models`。`aider --list-models claude` 列的是 LiteLLM 自带的模型表，不是你的端点实际有的东西——所以列表里查不到不代表不能用。自己拉一遍：

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"' | grep -i claude
```

2026-12-17 实测这个端点返回 186 个模型。Aider 上比较实用的几个：主力 `claude-sonnet-5-5`、`claude-opus-5-5`，写 commit 用 `claude-haiku-5-5`，省钱一点用 `gpt-6.3-astra` 或 `deepseek-flash`，改代码多的场景试 `kimi-k2.7-code`。其中 106 个是免费模型，模型名带 `:free` 后缀。

## unknown model 警告其实是费用警告

![Aider-AI/aider GitHub 仓库页：50.5k star、v0.86.0](../../../assets/images/blog/aider-poixe-github.png)

*Aider 仓库页（2026-12-17 实拍）：50.5k star、13,138 次提交、最新版本 v0.86.0——最后一次提交大约在七个月前，要有项目已趋安静的预期。*

因为这些模型 ID Aider 都不认识，它会提示该模型未被识别并退回默认设置。这不致命，但两个数字会错：它以为的上下文窗口、以及它显示的单价。用长上下文模型、或者想在会话结束后看到可信的 `$` 数字，就自己声明：

```json
// .aider.model.metadata.json
{
  "openai/claude-sonnet-5-5": {
    "max_input_tokens": 1000000,
    "max_output_tokens": 64000,
    "input_cost_per_token": 0.0000016,
    "output_cost_per_token": 0.000008
  }
}
```

窗口和输出上限按厂商当前模型页填，这是 Aider 猜不到的部分；上面的单价是 Poixe 上 Sonnet 5.5 的 8.0 折价（每百万 $1.60 输入 / $8.00 输出，官方价 $2 / $10）。至于编辑格式之类的能力设置，用 `.aider.model.settings.yml`，配合 `--check-model-accepts-settings` 可以看出端点拒了哪个参数。

## 费用

| 模型 | 官方原价（每百万 in / out） | Poixe 8.0 折 |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-haiku-5-5（提示 ≤100K） | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |

Haiku 5.5 是阶梯价：提示超过 100K token 后官方价 $0.50 输入 / $2.50 输出，Poixe 上 $0.40 / $2.00。

$5 起充，同一个 Key 覆盖全部 186 个模型。Aider 的提示缓存这里是真的生效：改 8 个文件的会话里，输入大部分是重复前缀，命中缓存的部分按折扣计费。

## 常见报错速查

| 现象 | 多半是 |
|---|---|
| `AuthenticationError` / 401 | 跑 Aider 的那个 shell 里没 export `OPENAI_API_KEY`，或者导出顺序在加载配置之后 |
| 每个请求都 404 | base URL 漏了 `/v1`，或者模型名没加 `openai/` 前缀 |
| `model not found` | 模型 ID 带了厂商命名空间；用 `claude-sonnet-5-5` 这种写法 |
| 用一分钟就断 | 撞上 Poixe 主域名 120 秒 Cloudflare 上限；换文档里的直连或备用域名 |
| 没报错但没有 repo map | 上下文超出模型真实窗口；配 `model-metadata-file` 或调小 `map-tokens` |

## 一句话总结

| 问题 | 答案 |
|---|---|
| Base URL | `https://api.poixe.com/v1`（带 `/v1`） |
| 模型写法 | `openai/claude-sonnet-5-5` |
| 配置 | `.aider.conf.yml` 或 `.env`；模型清单用 `curl .../v1/models` |
| unknown model 警告 | 不影响跑，但影响上下文和费用显示；用 `.aider.model.metadata.json` 补 |
| 花费 | 官方价 8.0 折，$5 起充，106 个免费模型 |

## 参考来源

- Aider — OpenAI compatible APIs（安装、`OPENAI_API_BASE`、`openai/` 前缀）：https://aider.chat/docs/llms/openai-compat.html
- Aider — YAML 配置文件：https://aider.chat/docs/config/aider_conf.html
- Aider — 参数参考（`--weak-model`、`--timeout`、`--cache-prompts`、`--model-metadata-file`、`--check-model-accepts-settings`）：https://aider.chat/docs/config/options
- Aider — Model warnings：https://aider.chat/docs/llms/warnings.html
- Aider GitHub（50.5k star、v0.86.0，2026-12-17 核对）：https://github.com/Aider-AI/aider
- Poixe AI — Base URL 与 120 秒超时：https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI 价格（8.0 折、$5 起充）与免费模型：https://poixe.com/pricing · https://poixe.com/products/free
- 模型列表（186 个，2026-12-17 实测）：https://api.poixe.com/v1/models
