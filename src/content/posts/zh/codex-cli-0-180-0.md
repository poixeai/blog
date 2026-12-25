---
title: "Codex CLI 0.180.0 更新：codex exec 终于能加 --effort，还有 --verbosity 和长任务 MCP 实时进度（2026 年 12 月）"
pubDatetime: 2026-12-25T10:20:00Z
modDatetime: 2026-12-25T10:20:00Z
description: "openai/codex 在 2026-12-23 发布 0.180.0（tag rust-v0.180.0）。非交互的 codex exec / codex review 新增 --effort、--verbosity、--reasoning-summary；workspace-write 会话默认走自动审批审查；长跑 MCP 任务在 TUI 和 exec 里显示实时进度。附云端档位限制与接中转的 config.toml。"
tags: [codex-cli, news, release, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-0-180-0-cover.png"
---

![Codex CLI 0.180.0 GitHub release 页面](../../../assets/images/blog/codex-cli-0-180-0-cover.png)

*0.180.0 的 release 页面，发布于 2026-12-23T01:47:07Z。来源：github.com/openai/codex/releases/tag/rust-v0.180.0，2026-12-25 截图。*

Codex CLI 0.180.0 在 2026 年 12 月 23 日 01:47 UTC 发布，tag 是 `rust-v0.180.0`，commit `cc8ab2e`，距 0.179.0 中间有 260 个提交。上一个版本主要是 TUI 打磨，这一版动的是「脚本里怎么跑 codex exec」——如果你用 cron、CI 或者 shell 脚本调 Codex，前两条更新才是重点。

## `codex exec` 和 `codex review` 上的新 flag

| Flag | 适用范围 | 作用 |
|---|---|---|
| `--effort <level>` | `codex exec`、`codex review` | 设置这一轮的推理强度 |
| `--verbosity <level>` | 本地 `codex exec`、`codex review` | 输出详细程度 |
| `--reasoning-summary` | 本地 `codex exec`、`codex review` | 是否输出可读的推理摘要 |

以前非交互模式只能靠配置覆盖 `-c model_reasoning_effort=...` 来调档。PR #68370 说得很直白：**云端 exec 会拒绝 `-c model_reasoning_effort`**，导致调用方根本没法设推理强度。现在 `--effort` 在开轮时直接传进去，并保存到 thread 上；同时 `--effort` 的优先级高于 `-c model_reasoning_effort`，哪怕被覆盖的那个值本身不合法也一样。

坑在档位上：那个 PR 里的报错文案是「Try low, medium, or high.」——云端只接受 `low` / `medium` / `high`，而且不支持的档位在发请求前就被拒了。本地运行则沿用模型自己支持的档位，跟 API 的 `reasoning.effort` 一样是**按模型而异**，`gpt-5.3-codex` 和 `gpt-6.3-astra` 能吃到的档位并不相同。

```bash
# 非交互跑一次，显式指定档位（走第三方 provider）
codex exec --model gpt-6.3-astra --effort high "总结 ./ci.log 里失败的测试"

# 代码审查用低档位
codex review --effort low
```

## 0.180.0 的其他变化

- **本地 `codex exec` 能控制的更多了。** service tier、审批审查器（approval reviewer）、web search、memory reads 现在都能直接从本地 `codex exec` 命令里指定（#68914、#68935、#68944、#68947），以前只在 `config.toml` 或 TUI 里有。
- **符合条件的 `workspace-write` 会话默认启用自动审批审查**（#68884）。这是最容易让人「咦」的一条：它仍然尊重你显式指定的审查器和托管策略，所以如果你固定过 reviewer 或在受管配置下跑，行为不变。
- **长跑的 MCP 任务有进度了。** 返回 task 的 MCP 工具调用会被 Codex 跟到完成，并在 TUI 和 `codex exec` 里显示实时进度（#68372、#68972）。
- **回合运行期间**可以开新会话、按名称或 ID 恢复 thread、打开设置（#68939）。
- **分屏视图里的文件链接**可以从任一侧聊天打开，本地文档和媒体用桌面应用打开，源位置留在侧边栏（#68566、#68986、#68987）。

## 值得为它升级的修复

- 自动上下文压缩现在会在开轮前把新进来的 prompt 文本算进去，长会话更不容易爆上下文（#68618）——这条对日常体感影响最大。
- `/export` 在对话历史只加载了一部分时不再静默丢消息（#68976）。
- 重连断掉的 Cloud thread 时不再重发已确认的消息，并保留被打断的输入（#68767）。
- Windows：外部编辑器里 Enter 和 Backspace 正常了（#68642）。
- Linux 沙箱：权限检查现在会沿着符号链接和 bind mount 生效，并发沙箱不再删掉还在用的挂载点（#68890、#68907）。
- Markdown 表格和带行内十六进制颜色的 RTL 渲染修好了（#68760、#68908）；配置发现更快（#68969、#68970）；TUI 诊断日志默认轮转（#68619、#68620）。

## 接中转时怎么配

0.180.0 没改 provider 配置，所以 Poixe AI 那套 `config.toml` 照旧能用——`base_url` 带 `/v1`，`wire_api = "responses"`，key 放环境变量：

```toml
model_provider = "codex"
model = "gpt-6.3-astra"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

`/v1/models` 在 2026-12-25 实测有 188 个模型，上面用到的 `gpt-5.3-codex`、`gpt-5.1-codex-max`、`gpt-6.3-astra` 都在；价格是官方价 8 折，$5 起充。两个实操提醒：`--effort` 只写在 `exec` 和 `review` 的更新说明里，交互式会话还是读 `config.toml` 的 `model_reasoning_effort` 或 `/model`；另外因为「自动审批审查」只针对「eligible」的 `workspace-write` 会话，升级后如果某个任务突然不再问你确认，先看一眼 `approval_policy`。

## 参考来源

- OpenAI Codex CLI 0.180.0 发布页：https://github.com/openai/codex/releases/tag/rust-v0.180.0（2026-12-23T01:47:07Z 发布）
- PR #68370「Add `--effort` to `codex exec` and `codex review`」：https://github.com/openai/codex/pull/68370
- Codex 官方文档（配置、非交互模式）：https://developers.openai.com/codex/config-basic · https://developers.openai.com/codex/noninteractive
- Poixe AI 模型列表 `https://api.poixe.com/v1/models` 与价格表 `https://backend.poixe.com/api/tool/price_v2`（2026-12-25 查询）；https://poixe.com/pricing
