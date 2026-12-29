---
title: "怎么离开 Claude：导出聊天记录、注销账号、卸载 Claude Desktop 与 Claude Code（2026）"
pubDatetime: 2026-12-29T22:10:00Z
modDatetime: 2026-12-29T22:10:00Z
description: "Anthropic 的 Umber Finch 设备检查测试引发了一波退订。离开 Claude 的顺序很重要：先查设备检查有没有跑过，再在 24 小时有效期内导出数据，然后取消订阅、注销账号、卸载 Claude Desktop 和 Claude Code，以及还能保留什么。"
tags: [anthropic, claude, privacy, claude-code]
draft: false
ogImage: "../../../assets/images/blog/declaude-how-to-leave-claude-cover.png"
---

![DeClaude 社区追踪站首页，Time to DeClaude](../../../assets/images/blog/declaude-how-to-leave-claude-cover.png)

*DeClaude 追踪站 de-claude.net，2026 年 12 月 30 日（CST）截图。它汇总 Claude 的政策变化、退订和替代工具。*

Anthropic 承认一项叫 umber-finch 的「防欺诈测试」在 **12 月 15 日到 27 日**跑了 Claude Desktop，覆盖不到 10% 的 Free、Pro、Max、Ultra 账号，结果变成了一场「离开 Claude」的行动。Hacker News 上「Anthropic engineer confirms putting a trojan in Claude Desktop」拿到 3,062 分、807 条评论；「Time to DeClaude」2,015 分；指控研究账号被封的帖子 2,039 分。社区还上线了退订追踪站和备份清单。

如果你真的要走，**操作顺序很关键**：先删账号，导出就没了；取消付费套餐也不会退掉这个月已付的钱。下面按 Anthropic 自己的帮助页和开源检查脚本，整理成一份清单。

## 0. 先查：设备检查有没有在你电脑上跑过

Anthropic 说这次测试只跑在 Claude Desktop 上——Team、Enterprise、API 账号和终端里的 Claude Code 从未涉及——iOS 和 Android 端也有相关代码但已关闭，等更新移除。公司称正在删除收集到的数据，而且磁盘上有一个 umber-finch 文件并不代表真的收集过：那只是 App 向服务器请求权限时写下的记录。

想看本地到底发生了什么，可以跑只读的 **Umber-Finch-check** 脚本（GitHub：LayoutXML/Umber-Finch-check，12 月 28 日建仓，30 日 418 星；Python 3.9+，不联网）：

```bash
python3 umber_finch_check.py
```

它读取 App 的本地记录和日志，给出四种结果之一：

| 记录 / 日志行 | 含义 |
|---|---|
| 无痕迹 | 当前记录和日志里什么也没找到 |
| `umber-finch.json` | 检查启动：你的账号被服务器开关选中 |
| `[umber-finch] worker forked`、`umber-finch-2.json` | 模块拿到服务器下发的密钥并运行 |
| `umber-finch-3.json` | 服务器接受了一份报告 |

受影响版本集中在 12 月 15 日至 28 日，共四组：19.28495.x、19.39161.0–.7、19.56994.x、20.3155.0–.1，另有人报告 Windows 的 20.5529.0 也含该模块。修复落在 **20.3155.2**（stable 通道；latest 通道 20.9373.0+，staggered 通道 19.39161.8+）。脚本作者提醒「没找到」不等于没跑过——日志会轮转；另外终端里的 Claude Code 不在此列，它的文件在 `~/.claude`。

## 1. 第一件事：导出数据

数据导出只能在 **网页版或 Claude Desktop** 做，iOS 和 Android App 不行：

1. 打开 **Settings > Privacy**（claude.ai/settings/data-privacy-controls）。
2. 点 **Export data**。
3. 等邮件里的下载链接——发到账号邮箱，**24 小时后过期**，而且可能只能用一次。要在仍登录的状态下下载。

导出包含：对话数据、账号数据和你分享给 Anthropic 的语音录音。**不包含**：你上传的原始文件、Personal Finance 仪表盘，以及 Artifacts 的内容——Artifacts 只给链接，而且链接需要登录才能打开。如果只下到一个 `manifest.json`，打开它逐条取文件链接；较新的对话可能在单独的 ZIP 里，每个 ZIP 解压到各自文件夹，避免同名覆盖。

## 2. 先取消付费订阅，等它到期

Pro、Max、Ultra 的流程，Anthropic 删除账号页面写得很明确：先去 **Billing settings** 取消订阅，然后**等当前订阅周期结束**（赠送的套餐等赠送结束日期），再删账号。账号删除后剩余用量积分一并消失，所以先用完才不浪费。

## 3. 查一下哪些应用用 Claude 账号登录

如果你用「Sign in with Claude」登录了别的应用，删账号前先给每个应用加上另一种登录方式，否则会把自己锁在外面。相关帮助页在删除账号文章里有链接。

## 4. 注销账号

- **网页**：左下角点头像，**Settings > Account**，**Delete account**，按提示确认。
- **iOS**：侧边菜单 → 齿轮或头像 → **Profile**（或 Account）→ **Delete account**。
- **Android**：菜单 → 齿轮 → **Profile**（或 Account）→ **Delete account** 确认。

删除是永久的：对话、项目、个人资料和剩余积分都不再有。如果你在 Team 或 Enterprise 组织里、只想关闭个人账号，有单独的「Close your personal account」选项，不影响组织内的内容。

## 5. 卸载 Claude Desktop，清掉本地记录

想只去掉代码，更新即可：stable 通道 **20.3155.2**、latest 通道 **20.9373.0+**、staggered 通道 **19.39161.8+**。Linux 用 apt 安装的跑 `sudo apt update && sudo apt upgrade`。

如果决定彻底不用，按系统正常卸载，再删掉它的数据文件夹（本地记录和日志都在里面）：

- macOS：`~/Library/Application Support/Claude`
- Windows：`%LOCALAPPDATA%\Claude-Data` 或 `%APPDATA%\Claude`（旧版本）
- Linux：`~/.config/Claude`

![GitHub 上的 Umber-Finch-check 仓库，418 星](../../../assets/images/blog/declaude-how-to-leave-claude-2.png)

*Umber-Finch-check 仓库页，2026 年 12 月 30 日截图。脚本只读本地文件，README 列了受影响版本。*

## 6. 按安装方式卸载 Claude Code

官方 setup 文档给了每种安装方式对应的卸载命令，对号入座：

| 安装方式 | 命令 |
|---|---|
| 原生安装（macOS/Linux） | `rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude` |
| 原生安装（Windows） | 删除 `%USERPROFILE%\.local\bin\claude.exe` 和 `%USERPROFILE%\.local\share\claude` |
| Homebrew | `brew uninstall --cask claude-code`（或 `claude-code@latest`） |
| WinGet | `winget uninstall Anthropic.ClaudeCode` |
| npm（已弃用的安装方式） | `npm uninstall -g @anthropic-ai/claude-code` |
| apt / dnf / apk | `sudo apt remove claude-code`，再删对应的源列表和 keyring 文件 |

配置和会话历史在 `~/.claude`、`~/.claude.json`，以及各项目里的 `.claude/` 和 `.mcp.json`。删掉它们会丢失设置、允许的工具、MCP 服务器配置和会话历史——而且只要 VS Code 插件、JetBrains 插件或桌面 App 还在，下次启动又会把目录建回来，所以先把这些也卸干净。

## 还能保留的使用方式

离开 Claude 账号不等于离开模型。两条温和的退路：

- **留 Claude Code，换计费方式。** Claude Code 支持用 `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` 指向 Anthropic 兼容网关，客户端照用，按 Token 付费而不是买席位，见[不订阅也能用 Claude Code](https://poixeai.github.io/blog/posts/zh/claude-code-without-subscription/)。
- **换 Agent。** Codex CLI、[Antigravity CLI](https://poixeai.github.io/blog/posts/zh/antigravity-cli-api-key/) 和 [OpenCode](https://poixeai.github.io/blog/posts/zh/opencode-vs-claude-code/) 读的是同一批仓库，[Claude Code 替代品盘点](https://poixeai.github.io/blog/posts/zh/claude-code-alternatives-2026/)有横向对比。在 Poixe AI 上，一个 Key 覆盖 188 个模型 ID（Claude、GPT、Gemini 都在），官方价 8 折、$5 起充，想拿导出的对话去别的模型上对比也方便。

## 四个容易后悔的地方

1. **先删后导。** 邮件链接 24 小时有效，账号没了链接也可能失效。
2. **以为导出就是全部。** 上传的文件、Artifacts 内容和 Personal Finance 都不在导出里，要另外下载。
3. **忘了账号还是登录凭证。** 用 Claude 登录的第三方应用，先加别的登录方式。
4. **把「没痕迹」当成「没跑过」。** 日志会轮转；Anthropic 也说残留的 umber-finch 文件不等于检查跑过；反过来，脚本也查不出报告里到底写了什么。

## 参考来源

- Anthropic 帮助中心，Removing a fraud prevention test from Claude：https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- Anthropic 帮助中心，Export your Claude data：https://support.claude.com/en/articles/9450526-export-your-claude-data
- Anthropic 帮助中心，Delete your Claude account：https://support.claude.com/en/articles/9028421-delete-your-claude-account
- LayoutXML/Umber-Finch-check（说明、受影响版本、本地记录路径）：https://github.com/LayoutXML/Umber-Finch-check
- The Verge，Anthropic removes Claude feature that silently scanned your devices（2026 年 12 月 29 日）：https://www.theverge.com/ai-artificial-intelligence/1063167/anthropic-claude-umber-finch-module-device-scanner
- Claude Code 文档，Advanced setup（卸载与配置路径）：https://code.claude.com/docs/en/setup
- Hacker News 讨论，2026 年 12 月 28–29 日：https://news.ycombinator.com/item?id=51080837 · https://news.ycombinator.com/item?id=51086611 · https://news.ycombinator.com/item?id=51093837
- DeClaude 社区追踪站：https://de-claude.net/
- Poixe AI 模型与价格（188 个 ID，2026-12-30 核对）：https://api.poixe.com/v1/models · https://poixe.com/pricing
