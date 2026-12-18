---
title: "Codex CLI 0.179.0 更新：WSL 贴图、Windows 代理与沙盒修复（2026 年 12 月）"
pubDatetime: 2026-12-18T12:05:00Z
modDatetime: 2026-12-18T12:05:00Z
description: "openai/codex 于 2026-12-17 发布 0.179.0。大头是 TUI 改动，但真正值得更新的是 WSL 剪贴板贴图、Windows 代理 DNS、共享 HTTP 代理下的 MCP、连接复用和沙盒审批这几处修复。"
tags: [codex-cli, news, release]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-0-179-0-cover.png"
---

![Codex CLI 0.179.0 GitHub Release 页面](../../../assets/images/blog/codex-cli-0-179-0-cover.png)

*0.179.0 发布页，发布时间 2026-12-17T22:51:58Z。来源：github.com/openai/codex/releases/tag/rust-v0.179.0，2026-12-18 截图。*

Codex CLI 0.179.0（tag `rust-v0.179.0`）于 2026 年 12 月 17 日 22:51 UTC 发布。表面看是个偏 TUI 的版本——只显示对话的快捷键、Vim 操作、Cloud 任务固定——但底下有几处修复，对在 Windows / WSL 上跑、或者把 Codex 接到第三方中转的人有实际意义。第二天仓库里已经出现 0.180.0 的 alpha 构建，0.179.0 仍是当前最新稳定版。

## WSL、Windows 和 Linux 用户的实际修复

- **WSL 剪贴板贴图。**在 WSL 里粘贴只以 PNG 形式存在于 Windows 剪贴板的截图，现在能用了（#67665）；之前这种粘贴没有任何反应。
- **Windows 代理 DNS。**网络代理建立的 TCP 连接改用 Windows DNS 解析器（#67976）——专治 Windows 上「解析成功但连不上」的代理。
- **滚轮滚动。**关闭 TUI 鼠标捕获时，鼠标滚轮依然能滚动（#67596）。
- **Linux ARM64。**内置静态链接的 ripgrep 二进制，Alpine 这类 musl 系统上的文件搜索能用了（#68001）。
- **启动速度。**Linux 启动不再等 reduced-motion 查询，去掉了几处冗余 Git 操作，线程的 Git 快照也复用起来（#67550、#67583、#67700）。

## 对中转和代理用户有影响的改动

- **连接复用。**一轮对话内复用同一个 Responses HTTP 连接池（#68026）；chunked SSE 响应结束后会把身体读完，让连接能复用（#68027）；macOS 上信任设置一致时复用直连 HTTP 连接（#68028）。每个代理回合少几次 TLS 握手，对任何网关都是实打实的延迟下降。
- **共享代理下的 MCP。**同在一个 HTTP 代理后面的多个 MCP 服务，现在按上游 URL 区分而不是按代理地址（#67991），不会再被当成同一个目标。
- **MCP OAuth 回调。**回调地址里写 `127.0.0.1` 这类回环 IP 和显式端口现在会被尊重（#68346）——本地回调服务不监听 `localhost` 默认解析时就靠这个。
- **自定义模型 slug。**配置好的 Vertex AI 模型目录会保留自定义 slug，不再被改写（#68303）。
- **弃用提醒。**TUI 每次启动会提示一次 `-c` 覆盖参数已弃用（#68347）。如果你习惯在命令行上用一串 `-c` 传配置，该把这些键挪进 `config.toml` 了。

## 一眼能看到的 TUI 与 Cloud 改动

- 按 `Ctrl+X` 再按 `o` 进入**只看对话**模式：两边侧栏收起，草稿不丢（#68006）。
- 对话记录选择模式下支持 Vim 风格的复制动作，按 `Enter` 打开链接（#67780、#67667）。
- 分组显示的命令记录里，可以把单条命令逐条展开（#68270）。
- `/mcp login` 支持自动补全 MCP 服务名（#67641）。
- agents 总览里可以固定 Cloud 任务；共享区块不可用时用设备本地固定（#68016、#68029）。
- 重新连接 Cloud 线程后，不再出现重复或不完整的回复（#67796、#68277）。

## 沙盒与审批收紧

- 在沙盒外**重试**一条之前被沙盒拦截的命令，现在需要重新审批，不能沿用上一次的同意（#67933）。
- 通过符号链接别名访问目录时，只读沙盒限制依然生效（#68036）。
- 临时 HTTP 启动失败后，MCP 工具会在后续回合恢复（#67948）。
- 模型目录查询未命中时工具搜索仍可用（#68087）；`$openai-docs` skill 更新了 GPT-6.3 Astra 的迁移指引，包括推理强度和 Fast mode（#67984）。

## 升级与接中转

按平时的方式升级（npm 或 Homebrew），或者从 Release 页下载 0.179.0 二进制。把 Codex CLI 接到中转时，OpenAI 兼容的 Base URL 要带 `/v1`（`https://api.poixe.com/v1`）；Poixe 的 Codex CLI 免费桶在 2026-12-18 列的是 `gpt-5.4` 和 `gpt-5.4-mini`，额度 20 次/分钟、1,000 次/天、20 万 token/分钟、1,000 万 token/天，免费档和充值档相同。同一个 Key 上的付费模型按官方价 8.0 折计费，$5 起充。

## TL;DR

- Codex CLI 0.179.0 发布于 2026-12-17T22:51:58Z；0.180 的 alpha 次日已出现。
- Windows / WSL 用户必更：PNG 剪贴板贴图、代理 TCP 用 Windows DNS、滚轮修复。
- 中转相关：回合内 HTTP 连接复用、SSE 读完身体、MCP 代理按 URL 区分、MCP OAuth 回调支持回环 IP 和端口。
- 安全：沙盒外重试要重新审批；符号链接不再绕过只读沙盒。
- `-c` 覆盖参数开始提示弃用。

## 参考来源

- GitHub Release 0.179.0（发布时间 2026-12-17T22:51:58Z）：https://github.com/openai/codex/releases/tag/rust-v0.179.0
- 完整 Changelog（0.178.0 → 0.179.0）：https://github.com/openai/codex/compare/rust-v0.178.0...rust-v0.179.0
- GitHub Releases 列表（2026-12-18 出现 0.180.0 alpha 构建）：https://api.github.com/repos/openai/codex/releases
- Poixe AI CLI2API Codex 桶免费额度（2026-12-18 核对）：https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI 文档，Codex CLI 配置：https://docs.poixe.com/cn/use-cases/code/codex
- Poixe AI 价格页（8.0 折、$5 起充）：https://poixe.com/pricing
