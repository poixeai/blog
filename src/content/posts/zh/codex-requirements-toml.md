---
title: "Codex CLI requirements.toml 怎么配：放哪、优先级、能强制哪些设置，以及中转网关为什么管不住"
pubDatetime: 2026-12-28T13:13:00Z
modDatetime: 2026-12-28T13:13:00Z
description: "Codex 的 requirements.toml 在 Linux/macOS/Windows 的路径、四层优先级、allowed_approval_policies 与 allowed_sandbox_modes 白名单、deny_read 与命令规则、MDM 下发，以及 model_provider 为什么不在托管要求里。"
tags: [codex-cli, requirements-toml, enterprise, config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-requirements-toml-cover.png"
---

![Codex 文档《Locations and precedence》：四层要求与各自路径](../../../assets/images/blog/codex-requirements-toml-cover.png)

*四层要求，从低优先级到高优先级。截图：learn.chatgpt.com/docs/enterprise/managed-configuration，2026-12-28。*

Codex 把管理员的控制拆成两类：**requirements** 约束用户和任务能做什么，**defaults** 只提供一个起始值。`requirements.toml` 是管 requirements 的那一半，和 `config.toml` 不同——开发者改不动它。管理员真正会问的两个问题，一是文件该写到哪，二是到底哪些键有效；答案分别散在一份管理配置指南和一份配置参考里。

## 文件放哪

| 层级（从低到高） | 路径或通道 |
| --- | --- |
| 1. 系统 requirements | Unix（Linux 和 macOS）`/etc/codex/requirements.toml`；Windows `%ProgramData%\OpenAI\Codex\requirements.toml` |
| 2. Agent Security 配置包 | 随云端配置包下发 |
| 3. 旧版 `managed_config.toml` 字段 | 由本地客户端重新解释为 requirements |
| 4. macOS MDM | `com.openai.codex:requirements_toml_base64` |

高优先级层会覆盖普通标量值和列表值，但表按 key 合并，而 rules、hooks、文件系统限制各自有组合规则——文档提醒要按字段去查参考，别想当然。为了向后兼容，本地客户端还会把托管配置里旧版的 `approval_policy`、`approvals_reviewer`、`sandbox_mode` 重新解释成 requirements；想要显式白名单，就该写在 `requirements.toml` 里。

老机制还在：Unix 是 `/etc/codex/managed_config.toml`，Windows 是 `~/.codex/managed_config.toml`。它提供的是托管**默认值**，启动优先级不一样（托管层连命令行 `--config key=value` 都盖得住），所以只迁了一半设置团队，很容易出现默认值和 requirements 打架。

## `requirements.toml` 能强制什么

可约束的安全敏感设置包括：审批策略、审批审查者、Auto-review 策略、沙箱模式、权限配置文件、网页搜索模式、托管 hooks、用户可启用哪些 MCP 服务器、允许哪些插件市场来源。还可以用 `[features]` 表锁定 feature flag，省略的键就不受限制。

解析时的态度是「降级」而不是「报错」：`config.toml`、profile 文件或命令行覆盖的值和强制规则冲突时，本地客户端回退到兼容值并通知用户。`mcp_servers` 白名单更严：服务器必须名称和身份同时匹配已批准条目才会启用，否则直接禁用；`mcp_servers` 表存在但为空，等于禁用全部 MCP 服务器。

```toml
# 禁掉 --ask-for-approval never 和 --sandbox danger-full-access（含 --yolo）
allowed_approval_policies = ["untrusted", "on-request"]
allowed_sandbox_modes = ["read-only", "workspace-write"]
```

这段示例里有两个坑。这里的 `untrusted` 保留的是从 `trust_level = "untrusted"` 推导出的更严格行为——显式的 `approval_policy = "untrusted"` 已经退役，得从用户、项目、profile 和托管配置里删掉。另外新部署文档建议改用 `allowed_permission_profiles` 加托管 `default_permissions`，`allowed_sandbox_modes` 只留给旧配置。

网页搜索有自己的白名单：`allowed_web_search_modes = ["cached"]` 允许缓存搜索、禁掉实时搜索，即使在 `danger-full-access` 会话里也拦得住；写成 `[]` 则只允许 `"disabled"`。

![Codex 文档《Enforce deny-read requirements》：deny_read 文件系统配置块](../../../assets/images/blog/codex-requirements-toml-2.png)

*deny_read 只接受绝对路径、glob 或 `~` 开头的路径，不接受 `./`。截图：learn.chatgpt.com/docs/enterprise/managed-configuration，2026-12-28。*

## 文件系统、命令与按主机覆盖

`[permissions.filesystem] deny_read` 可以按精确路径或 glob 禁读：绝对路径，或用 `~` 表示 `$HOME`，以 `./` 开头的相对路径不被接受。它的副作用比看上去大：一旦存在 deny-read 要求，本地运行时就会拒绝 full-access 权限，把执行保持在只读或工作区沙箱里才能强制生效。在原生 Windows 上，这条规则只管直接文件工具，不管 shell 子进程的读取。

`[rules] prefix_rules` 在同一个文件里加命令规则。和 `.rules` 不同，requirements 里的规则必须写 `decision`，而且只能是 `"prompt"` 或 `"forbidden"`，不能是 `"allow"`。它会和普通 `.rules` 文件合并，取最严格的那个决定。

按主机区分用 `[[remote_sandbox_config]]` 配 `hostname_patterns`：同一个来源里第一个匹配的条目生效，匹配不区分大小写、支持 `*` 和 `?`。文档特别说明，主机名只用于选策略，不能当成已认证的设备凭证。

顶层还有几个开关值得记：`allow_local = false` 直接禁用本地 Codex 会话，`allow_remote_control` 和 `allow_appshots` 分别关掉设备远程控制和 Appshots。

## 下发方式：MDM 与云端配置包

macOS 上用 `com.openai.codex` 域的 MDM 描述文件，带两个 base64 编码的 TOML 键：`config_toml_base64` 是托管默认值，`requirements_toml_base64` 是 requirements。base64 不能带换行，而且新值要到客户端下次启动才生效。

云端托管的 requirements 在用户用受支持套餐登录 ChatGPT 时下发。客户端先找身份匹配的有效缓存；没有命中就带重试去拉配置包，成功后写一份带签名的缓存。如果拉取失败又没有可用缓存，加载会直接报错，而不是悄悄在没有托管层的情况下启动——这是有意的设计，副作用是网络抖动看起来像客户端坏了。之后的策略变更靠后台刷新进入缓存，所以正在运行的任务可能还用着旧策略，部分桌面设置需要重启应用。

## 中转网关的坑

如果团队把 Codex CLI 接到 Poixe 这类中转，规划 `requirements.toml` 之前先看兼容性表。表里把 `model_provider` 和 `model_providers` 标为在「Local computer access with Work Cloud」的托管 requirements 或配置里**不支持**，备注是自定义推理网关和 provider 连接不会通过这些字段带过去。所以 provider 配置只能留在开发者能改的 `config.toml` 或 profile 里，而你能强制的是审批、沙箱、网络和 MCP。同一页还提醒「支持某个 `requirements.toml` 字段本身并不等于 API 兼容」，以及 Work cloud 容器的要求是另一套策略。

托管文件在共享机器上仍然值钱：禁掉 `--yolo`、禁掉 full-access 沙箱、shell 入口必须先问、不许读 `.env`。Codex 接 Poixe 用 base URL `https://api.poixe.com/v1`，注意 CLI 走的是 Responses 接口，选模型 ID 前先确认它支持 Responses。Poixe 按官方价 8 折计费、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。

## 参考来源

- OpenAI 文档《Managed configuration》 — https://learn.chatgpt.com/docs/enterprise/managed-configuration
- OpenAI 文档《Configuration reference》(`requirements.toml`) — https://learn.chatgpt.com/docs/config-file/config-reference#requirementstoml
- OpenAI 文档《Config basics》 — https://learn.chatgpt.com/docs/config-file/config-basic
- OpenAI 文档《Agent approvals and security》 — https://learn.chatgpt.com/docs/agent-approvals-security
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个 ID）
