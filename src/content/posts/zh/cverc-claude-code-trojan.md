---
title: "国家计算机病毒应急处理中心预警：Windows 木马专偷 Claude Code 和 Cursor 登录凭据"
pubDatetime: 2026-12-28T14:21:00Z
modDatetime: 2026-12-28T14:21:00Z
description: "CVERC 与计算机病毒防治技术国家工程实验室 12-28 发布预警：一款伪装成 Windows 系统服务的复合型木马一边挖矿，一边上传 %USERPROFILE%\\.claude\\.credentials.json 与 Cursor 的 state.vscdb。样本特征、IoC、清理步骤，以及走中转时 API key 该放哪。"
tags: [ai-security, claude-code, cursor, trojan]
draft: false
ogImage: "../../../assets/images/blog/cverc-claude-code-trojan-cover.png"
---

![CVERC 国家计算机病毒协同分析平台样本页：NtSvcF753.exe，31 个引擎中 15 个报毒，标签含木马与挖矿行为](../../../assets/images/blog/cverc-claude-code-trojan-cover.png)

*预警随附的样本页截图：1.25 MB 的 .NET 可执行文件，MD5 `210c695869c707399f0332ec58d25350`，2026-12-11 检测，31 个引擎 15 个报毒。*

12 月 28 日，国家计算机病毒应急处理中心（CVERC）和计算机病毒防治技术国家工程实验室通过国家计算机病毒协同分析平台发布预警，讲的是针对 Windows 平台 AI 开发环境的复合型木马。它利用的不是 Claude Code 或 Cursor 的漏洞，而是直接去读这两个工具本来就放在本机的登录文件，顺便在后台跑 7 款挖矿程序。

![CVERC 预警页面：《关于针对人工智能开发环境的复合型木马病毒攻击活动的预警报告》，发布时间 2026-12-28](../../../assets/images/blog/cverc-claude-code-trojan-2.png)

*预警原文页面，cverc.org.cn，2026-12-28。正文中嵌的图1就是封面那张样本页截图。*

## 样本是什么

技术附件里的样本叫 `WindowsHostService.exe`，1,311,832 字节的 PE32 .NET 程序，内部版本号 1.2.875，伪装成 Windows 系统服务。协同分析平台上同 MD5 的落地文件名为 `NtSvcF753.exe`，31 个引擎中 15 个报了毒，标签带「挖矿行为」「木马」。附件里的 YARA 规则日期是 2026-12-14。

| 项目 | 值 |
| --- | --- |
| 大小 | 1,311,832 字节（约 1.25 MB），PE32 .NET |
| MD5 | `210c695869c707399f0332ec58d25350` |
| SHA-256 | `7e27e46563f57cd18db382d6ff6b4e8f68b90e669376e9776b4f8b0c13662e95` |
| 伪装 | Windows 系统服务；落地到 `%LOCALAPPDATA%\Microsoft\Windows\Caches\1C212048\` |
| C2 | `wss://2-shared-ai.com:443/ws`，另有 10 个 `*.giize.com` 备用节点 |
| HTTP UA | `MinerClient/1.0` |

## 和写代码的人最相关的部分

附件点名了两个模块：

- **STEAL_CLAUDE**：定位并读取 `%USERPROFILE%\.claude\.credentials.json`，把原始凭证 JSON 直接传到 `/api/claude/upload`。
- **STEAL_CURSOR**：打开 `%APPDATA%\Cursor\User\globalStorage\state.vscdb`，执行 `SELECT key, value FROM ItemTable WHERE key LIKE 'cursorAuth/%' LIMIT 32`，取出 `cursorAuth/accessToken`、`refreshToken`、`cachedEmail`、`stripeMembershipType` 等字段；令牌若经 Electron 加密，就用 DPAPI 解主密钥再调 `BCryptDecrypt`（AES-GCM）解密，最后传 `/api/cursor/upload`。

除此之外还偷 18 款浏览器的 Cookie（下载 NirSoft 的 ccv.exe、mzcv.exe 来导出）、Discord Token 和 Telegram 会话。预警的风险提示写得很直接：编程助手的登录凭据泄露，会让私有代码库面临风险；Token 被盗也会被恶意盗用。

对照 Anthropic 文档：Windows 上 Claude Code 的登录保存在 `%USERPROFILE%\.claude\.credentials.json`，权限继承用户目录的访问控制；Linux 在 `~/.claude/.credentials.json`，权限 0600；macOS 在系统钥匙串；设置 `CLAUDE_CONFIG_DIR` 会改存储位置。Windows 上，一个以你身份运行的进程读这个文件，中间没有额外一层。

## 它怎么留在机器上

附件列的驻留和规避手段很长，做应急排查时值得逐条对：ConfuserEx 混淆加控制流平坦化；向 InstallUtil.exe、RegAsm.exe、RegSvcs.exe、MSBuild.exe 这类带签名的 .NET 宿主做进程镂空注入；建 4 个计划任务（Windows Update Monitor、Windows Update Background Worker、Windows Update Health Handler、System Security Initialization）；写 `HKCU\...\Run` 和启动目录的 `.lnk`；把 `C:\` 和缓存目录加进 Defender 排除项、隐藏通知；把 UAC 改成从不通知；加名为 RuntimeCache、SecurityHealthHost* 的防火墙规则；往系统根证书库塞伪造的 NVIDIA Corporation 根证书（OU=WUBE40）。挖矿部分支持 lolMiner、SRBMiner-MULTI 等 7 款矿工和 30 多种 GPU/CPU 币，用本地 StratumProxy 隐藏钱包地址，按 GPU 温度调节负载，还会避让任务管理器、ProcessHacker 和一批游戏、直播软件。

## 官方建议怎么清理

预警的处置建议很具体：封禁 `2-shared-ai.com` 和 `*.giize.com`，审计内网主机对 `/api/boot/event`、`/api/claude/upload`、`/api/cursor/upload` 以及 `MinerClient/1.0` 的访问记录，终止可疑的 `InstallUtil.exe`、`MSBuild.exe`、`NtSvcF753.exe` 进程，删掉 4 个假冒 Windows Update 的任务和缓存目录，恢复 Defender 排除项、UAC 注册表值（ConsentPromptBehaviorAdmin=5、PromptOnSecureDesktop=1）、防火墙规则和根证书。如果主机跑过样本，必须更换浏览器会话、Discord Token、Telegram 会话、Claude Code/Anthropic API/OAuth 凭证和 Cursor 账号令牌。另外还建议别在浏览器里保存重要登录凭据，并规范管理 AI Agent 工具的凭证与权限。

## 走中转的 API key 算不算受影响

用 API 网关跑 Claude Code 的话，认证靠的是环境变量里的 `ANTHROPIC_API_KEY` 或 `apiKeyHelper` 脚本返回的 key，不是 `.credentials.json` 那个 OAuth 文件。但这只改变贼要找哪个文件，不改变「值得偷」这个事实：key 往往就写在 `settings.json`、shell 配置或者 helper 脚本里，偷到一样能刷你的余额。Poixe 的 key 在控制台里几秒钟就能轮换，用量突然异常值得查一查。

还有一件事值得记住：`~/.claude` 下面不止凭据，`~/.claude/projects/<project>/<session-id>.jsonl` 里的会话记录是明文保存的。预警没有说这个样本会读它们，但换个木马就会。

Poixe 的 Anthropic 入口是不带 `/v1` 的裸域名，充值按官方价 8 折、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。

## 参考来源

- 国家计算机病毒应急处理中心《关于针对人工智能开发环境的复合型木马病毒攻击活动的预警报告》（2026-12-28） — https://www.cverc.org.cn/head/zhaiyao/news20261228-fhxmmbd.htm
- 预警附件：木马病毒样本分析报告（PDF，15 页，含哈希、IoC、清理步骤、YARA 规则与 MITRE 映射） — https://www.cverc.org.cn/head/zhaiyao/fhxmmbd/CVERC-VAR-20261228.pdf
- 国家计算机病毒协同分析平台 — https://virus.cverc.org.cn
- Claude Code 文档《Authentication》（各系统凭据存储位置） — https://code.claude.com/docs/en/authentication
- Claude Code 文档《Manage sessions》（transcript 存储） — https://code.claude.com/docs/en/sessions
- MACCUS, "Trojan steals Claude Code and Cursor logins and hides when Task Manager opens"（2026-12-28） — https://maccus.fr/en/windows-trojan-claude-code-cursor-logins
- Crowdfund Insider, Chinese authorities alert AI devs to new crypto mining malware（2026-12-28） — https://crowdfundinsider.com/2026/12/332759-chinese-authorities-alert-ai-devs-to-new-crypto-mining-malware-targeting-claude-code-and-cursor/
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com
