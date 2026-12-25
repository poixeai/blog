---
title: "蚂蚁开源 Ling-Harness（lingcode）：基于 pi 的长时终端编程 Agent，安装与自定义 API 配置（2026）"
pubDatetime: 2026-12-25T06:07:00Z
modDatetime: 2026-12-25T06:07:00Z
description: "蚂蚁集团 inclusionAI 于 2026-12-24 发布 Ling-Harness v1.0.0：MIT 协议的终端编程 Agent，基于 Mario Zechner 的 pi，单文件二进制名叫 lingcode，主打数小时长任务的输出保护、压缩保真和验证回路。怎么安装、怎么在 models.json 里接自己的 API 中转、以及一个刚满一天的项目该注意什么。"
tags: [ling-harness, lingcode, coding-agent, open-source, api-key]
draft: false
ogImage: "../../../assets/images/blog/ling-harness-lingcode-cover.png"
---

![inclusionAI/Ling-Harness 的 GitHub 仓库页，2026-12-25 截图](../../../assets/images/blog/ling-harness-lingcode-cover.png)

*`github.com/inclusionAI/Ling-Harness`，2026-12-25 截图：11 star、3 fork、MIT 协议，v1.0.0 在前一天发布。*

蚂蚁集团的 **inclusionAI** 在 2026 年 12 月 24 日发布了 **Ling-Harness v1.0.0**，仓库是前一天刚建的。这是一个 MIT 协议的终端编程 Agent，基于 Mario Zechner 的 [pi](https://github.com/earendil-works/pi)，以单文件二进制 **`lingcode`** 分发（macOS / Linux / Windows，x64 与 arm64）。截至 12 月 25 日 GitHub 上 11 star、3 fork、17 次提交——刚满一天的数据，请把它当新项目看，而不是成熟工具。

它的定位比"又一个 Claude Code"窄：Ling-Harness 面向跑几个小时、跨很多文件、要经历好几次上下文压缩的任务，官方那句原则是——这种长活需要的纪律应该写进 harness 的确定性逻辑里，而不是写进提示词指望模型自觉。

## 它给了什么

- 交互式终端 UI，外加 headless（`lingcode -p "..."`）、JSON 事件模式和 RPC server，还能当 SDK 嵌进自己的程序。
- 用惯 Claude Code / Codex CLI 的人会眼熟的一整套：会话自动存到 `~/.lingcode/agent/sessions/`，加载 `AGENTS.md` / `CLAUDE.md`，`@file` 引用、`!command` 跑 shell、`/model` 切模型、`/resume`、`/tree`、`/fork`。
- 五个默认开启的 harness 插件（见下表），`--disable-extensions <names>` 可以单独关掉。

| 机制 | 干什么 |
|---|---|
| 退化输出恢复 | 清洗重复或坏掉的模型输出，重试前重建工具调用帧；某条命令输出一直重复就熔断结束运行 |
| 引导式流程 + 验证 | 把"探索 → 复现 → 修复 → 验证"变成上下文事实和契约，而不是靠提示词；验证回路是可选开启的，在独立的只读上下文里跑 |
| 保真压缩 | 任务原文锚定不动、摘要保留逐字段落、工具输出保留头尾，压缩阈值和输出预算绑定 |
| 确定性的工具语义 | 固定命令超时、工作目录持久化、退出码语义，还加编辑容错和落空诊断 |
| 子 Agent | 主 Agent 可以并行派活，结果通过会话回报 |

![仓库里的 Custom Models 文档，2026-12-25 截图](../../../assets/images/blog/ling-harness-lingcode-2.png)

*`packages/coding-agent/docs/models.md`，2026-12-25 截图：自定义服务商放在 `~/.lingcode/agent/models.json`。*

## 安装

没有 npm 包、没有安装脚本、也没有自更新。去 [Latest release](https://github.com/inclusionAI/Ling-Harness/releases/latest) 下对应平台的压缩包，解压，把二进制放进 `PATH`：

```bash
mkdir -p ~/apps
tar -xzf lingcode-linux-x64.tar.gz -C ~/apps      # 也有 linux-arm64 / darwin-arm64 / darwin-x64
export PATH="$HOME/apps/lingcode:$PATH"           # 写进 shell profile
cd /path/to/project
lingcode
```

每个包自带运行时，不需要装 Node.js。Windows 是同样 x64/arm64 矩阵的 zip。每个 release 附 `SHA256SUMS` 供校验；macOS 二进制是 ad-hoc 签名，第一次被 Gatekeeper 拦的话需要 `xattr -d com.apple.quarantine ~/apps/lingcode/lingcode`。升级方式就是下新版压缩包。用过 Claude Code 的话上手很快：会话模型、`AGENTS.md` / `CLAUDE.md` 加载、`read` / `write` / `edit` / `bash` 四个工具基本一致。

## 登录，以及接自己的 API Key

内置的订阅登录包括 ChatGPT Plus/Pro（Codex）、GitHub Copilot 和 xAI；API Key 类服务商把 key 存在 `~/.lingcode/agent/auth.json`。会话里跑 `/login` 即可，或者直接 export 标准环境变量（比如 `ANTHROPIC_API_KEY`），一行配置都不用写。

要接不在内置列表里的网关，就在 `~/.lingcode/agent/models.json` 里加一个 provider。下面是接 Poixe AI 的 OpenAI 兼容地址的写法：

```json
{
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "$POIXE_API_KEY",
      "models": [
        { "id": "claude-sonnet-5-6" },
        { "id": "gpt-6.3-astra" },
        { "id": "deepseek-v4-flash" }
      ]
    }
  }
}
```

```bash
export POIXE_API_KEY=sk-...
lingcode --model poixe/claude-sonnet-5-6 "find out why the login test is flaky and fix it"
```

`apiKey` 支持 `$ENV`、`${ENV}` 和 `!command` 三种取值方式，每次请求时解析；`/model` 每次打开都会重新读 `models.json`。两个新手坑：`--model` 的写法是 `provider/id`（后面还能跟 `:thinking` 指定思考档位）；`settings.json` 里的 `defaultProvider` / `defaultModel` 必须和 `models.json` 对得上，对不上时它会退到"第一个有 key 的 provider"，官方文档原话是"可能是一个不相干的服务"。Anthropic 原生协议也可以接：`"api": "anthropic-messages"`，base 用 `https://api.poixe.com`（不带 `/v1`）；`developer` 角色、`reasoning_effort` 这些兼容开关的细节，可以看本站之前写 pi 的那篇。

## 上手前该知道的坑

- **没有内置权限系统。** README 明说：它用启动它的那个用户的权限跑。需要边界就放进容器或沙箱。
- **项目很新。** 2026-12-25 只有一个 release、11 star、2 个 open issue。它是 fork，`docs/lingcode-divergence.md` 写了哪些包和上游有差异，踩坑时先看这份。
- **无遥测、无自更新。** 联网只发生在你配置的模型服务商和辅助工具下载（`PI_OFFLINE=1` 可禁掉后者）；项目里的设置和扩展要你先信任该目录才会加载。
- **协议：** MIT，贡献需签蚂蚁集团 CLA；它是 pi 的衍生作品，和 pi 项目没有隶属关系。

## 参考来源

- [github.com/inclusionAI/Ling-Harness](https://github.com/inclusionAI/Ling-Harness)：README、quickstart、CLI 参考（2026-12-25 读取）
- [models.md：自定义服务商](https://github.com/inclusionAI/Ling-Harness/blob/main/packages/coding-agent/docs/models.md)：`~/.lingcode/agent/models.json`、取值解析、兼容开关
- [v1.0.0 release](https://github.com/inclusionAI/Ling-Harness/releases/tag/v1.0.0)：2026-12-24，各平台压缩包
- [inclusionAI 组织页](https://github.com/inclusionAI)：简介为蚂蚁集团的开源项目组织
- Poixe AI：[模型列表](https://api.poixe.com/v1/models) · [价格](https://poixe.com/pricing) · [文档](https://docs.poixe.com)
- 本站相关：[Pi CLI 自定义端点配置](/blog/posts/zh/pi-cli-poixe-api/)
