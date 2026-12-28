---
title: "Claude Code managed-settings.json 怎么部署：路径、优先级与策略不生效的排查"
pubDatetime: 2026-12-28T12:15:00Z
modDatetime: 2026-12-28T12:15:00Z
description: "managed-settings.json 在 macOS / Linux / Windows 放哪、四种下发方式怎么合并、/status 哪一行证明策略生效、JSON 写错为什么 Claude Code 直接起不来，以及用 managed env 固定中转 base URL 的 allowedProviders 用法与坑。"
tags: [claude-code, managed-settings, enterprise, setup, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-managed-settings-cover.png"
---

![Claude Code 文档《Deploy managed settings》：四种下发方式对比表](../../../assets/images/blog/claude-code-managed-settings-cover.png)

*把策略送到机器上的四种方式，以及各自什么时候被读取。截图：code.claude.com/docs/en/managed-settings，2026-12-28。*

给团队管 Claude Code 时，`managed-settings.json` 是开发者唯一改不动的设置文件：JSON 结构和 `settings.json` 一样，压在设置层级的最上面，而且有几个键只有托管来源能设。真正让人头疼的是部署之后——开发者说策略没生效，原因通常是路径不对、多来源排名靠后，或者条目校验没过被静默丢弃了。

## 托管设置能覆盖什么

设置优先级从高到低：托管设置（`managed-settings.json`、MDM 策略、服务端托管设置）→ 命令行参数 → 项目本地 `.claude/settings.local.json` → 共享项目 `.claude/settings.json` → 用户 `~/.claude/settings.json`。

开发者自己的文件和 `--settings` 都盖不过托管键。例外是反过来的：少数安全相关的键，下层给的值更严格时，Claude Code 采纳那个更严格的值。

## 各系统路径

| 系统 | 位置 |
| --- | --- |
| macOS | `/Library/Application Support/ClaudeCode/managed-settings.json` |
| Linux 和 WSL | `/etc/claude-code/managed-settings.json` |
| Windows | `C:\Program Files\ClaudeCode\managed-settings.json` |

Windows 的旧路径 `C:\ProgramData\ClaudeCode\managed-settings.json` 不会被读取。同一系统目录里还能放 `managed-settings.d/*.json` 和 `managed-mcp.json`，也允许软链接：目标跑出系统目录时照样生效，只是 `/status` 和 `claude doctor` 会警告。

![Claude Code 文档《Deploy a managed settings file》：managed-settings.json 示例与三系统路径](../../../assets/images/blog/claude-code-managed-settings-2.png)

*官方示例文件，以及要复制到的三个系统目录。截图：code.claude.com/docs/en/managed-settings，2026-12-28。*

一个最小示例：禁止读取密钥文件，并关掉绕过权限的模式。

```json
{
  "permissions": {
    "deny": ["Read(./.env)", "Read(./secrets/**)"],
    "disableBypassPermissionsMode": "disable"
  },
  "allowManagedPermissionRulesOnly": true
}
```

注意光有 `Read` 规则拦不住脚本和 MCP 服务器去打开这些文件，所以文档建议同时配托管 MCP 白名单。

## 四种下发方式

| 方式 | 读取时机 | 适用 |
| --- | --- | --- |
| 服务端托管设置 | 启动时拉取，之后每小时轮询 | 想在一个地方改整个 claude.ai 组织的策略 |
| MDM / 系统策略（Jamf、Intune、组策略） | 启动时读，每 30 分钟检查变更 | 设备已经在 MDM 管理下 |
| 文件 `managed-settings.json` | 启动时读，文件变更即重载 | Linux 主机、没有 MDM、自己构建镜像 |
| Windows `HKCU` 注册表 | 启动时读，每 30 分钟检查 | 写不了 `HKLM` 时 |

存放形态各不相同：macOS 用 `com.anthropic.claudecode` 托管偏好域；Windows 用 `HKLM\SOFTWARE\Policies\ClaudeCode` 下一个名为 `Settings` 的 `REG_SZ` 或 `REG_EXPAND_SZ` 值（回退用 `HKCU`）。Jamf、Iru、Intune、组策略的模板在官方 `examples/mdm` 仓库。

几个团队各管一段策略时，拆到 `managed-settings.d/`：先合 `managed-settings.json`，再按文件名排序合目录里每个 `*.json`，所以用数字前缀控制顺序。合并规则：单值后文件覆盖前文件；列表（如 `permissions.deny`）取并集去重；嵌套块（`env`、`sandbox`）按 key 合并；`extraKnownMarketplaces`、`managedMcpServers`、`modelPicker` 同名后项整体替换前项。

## 多个托管来源冲突时

来源排名：远程设置（服务端托管）→ MDM/系统策略 → 托管设置文件 → 用户可写的 `HKCU` 注册表。默认 `managedSourcesBehavior` 是 `"first-wins"`：只采用排名最高、且至少设了一个策略键的来源，其余忽略且不报警告。改成 `"merge"`（需 Claude Code v2.1.242+）才会合并所有管理来源：高优先级的单值胜出、列表取并集、锁取最严格值。

## 确认策略真的生效

在 CLI 里跑 `/status`，看 `Setting sources` 那一行。生效时会列出 `Enterprise managed settings`，括号里是来源：

- `(remote)`：claude.ai 或网关下发的服务端托管设置
- `(plist)` 或 `(HKLM)`：MDM / 系统策略
- `(file)`、`(drop-ins)`、`(file + drop-ins)`：主文件、drop-in 目录或两者
- `(HKCU)`：Windows 回退注册表
- `(helper)`：`policyHelper` 脚本算出来的结果

另外两行用来解释问题：`Skipped sources` 列出到了机器但被更高优先级来源压掉的来源；`Partly applied sources` 出现在开发者登录了企业 Admin Console 组织的情况下。`claude doctor` 会逐条列出失效条目及其来源和字段。

## 策略为什么没生效

校验不过的条目会被逐条丢弃并给出警告（交互式会话开局弹窗、`-p` 输出到 stderr、或 `claude doctor` 查看）。更严重的是 JSON 本身解析不了、或顶层不是对象：Claude Code 会**直接拒绝启动**并打印报错指明来源。

有些键不是丢弃而是「失败即收紧」。单值锁类键（`allowManagedPermissionRulesOnly`、`disableAutoMode`、`skipDangerousModePermissionPrompt`）值读不出来时，会按最严格值生效，直到修好（需 v2.1.282+）。白名单同理：`allowedMcpServers` 无效时按空白名单执行、`availableModels` 无效时只剩 Default 模型、`allowedProviders` 无效时**拒绝所有 provider**，Claude Code 根本起不来。还有一种：文件存在但被操作系统拒绝读取（比如 root-only），会话会不带这些策略启动并记录失败；其他读错误（I/O 之类）则启动即退出。

## 托管管不到的地方，以及中转场景

托管设置只约束 Claude Code，开发者用别的工具调 API 就不在范围内。本机管理员可以改文件或注册表本身——这也是 MDM 会定期重推的原因。另外即使开了 `allowManagedPermissionRulesOnly`，开发者仍能加 `WebFetch(domain:...)` 允许规则，除非同时设 `sandbox.network.allowManagedDomainsOnly`。

对走网关而不是直连 Anthropic 的团队，有两个键决定一切。`allowedProviders`（需 v2.1.285+）列出机器可用的 provider，其中 `"customEndpoint"` **只在** `ANTHROPIC_BASE_URL` 的值与托管 `env` 里钉住的值完全一致时才被放行。所以要统一到一个中转，就得写成钉住的形式：

```json
{
  "env": { "ANTHROPIC_BASE_URL": "https://api.poixe.com" },
  "allowedProviders": ["customEndpoint"]
}
```

反过来就是那个坑：一旦下发这份列表，开发者把 Claude Code 指向任何别的 base URL，都会在启动、登录和下一次 API 请求时被拒绝——包括他自己搭的中转。另外在托管 `env` 里直接写 key 等于把凭据放进全局可读的文件，官方为这个场景准备了 `apiKeyHelper`：执行一条命令，把输出同时作为 `X-Api-Key` 和 `Authorization: Bearer` 发出去。用 Poixe 时 `ANTHROPIC_BASE_URL` 是裸域名、不带 `/v1`，计费按官方价 8 折、$5 起充，2026-12-28 查 `/v1/models` 是 188 个模型。同一页还有个容易忽略的点：即使走了自定义 `ANTHROPIC_BASE_URL`，遥测默认仍是开的，只有通过托管 `env` 下发 `DISABLE_TELEMETRY` 才能不给用户弹确认地关掉。

## 参考来源

- Claude Code 文档《Deploy managed settings》— https://code.claude.com/docs/en/managed-settings
- Claude Code 文档《Settings and precedence》— https://code.claude.com/docs/en/settings
- Claude Code 文档《Settings reference》（`allowedProviders`、`env`、`apiKeyHelper`）— https://code.claude.com/docs/en/settings-reference
- Claude Code 文档《Server-managed settings》— https://code.claude.com/docs/en/server-managed-settings
- MDM 模板 — https://github.com/anthropics/claude-code/tree/main/examples/mdm
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个）
