---
title: "China's CVERC warns of a Windows trojan that mines crypto and steals Claude Code and Cursor logins"
pubDatetime: 2026-12-28T14:20:00Z
modDatetime: 2026-12-28T14:20:00Z
description: "CVERC published a 2026-12-28 advisory on a Windows trojan disguised as a system service that mines 30+ coins and uploads ~/.claude/.credentials.json and Cursor's state.vscdb. What the sample does, the IoCs it leaves behind, and how relay API keys fit in."
tags: [ai-security, claude-code, cursor, trojan]
draft: false
ogImage: "../../../assets/images/blog/cverc-claude-code-trojan-cover.png"
---

![CVERC national analysis platform: sample NtSvcF753.exe, 15 of 31 engines flagged, tags include 木马 and 挖矿行为](../../../assets/images/blog/cverc-claude-code-trojan-cover.png)

*Screenshot of the sample page on the CVERC analysis platform, published with the advisory: 1.25 MB .NET executable, MD5 `210c695869c707399f0332ec58d25350`, 15 of 31 engines flagged on 2026-12-11.*

China's National Computer Virus Emergency Response Center (CVERC) and the National Engineering Laboratory for Computer Virus Prevention and Control published an advisory on 2026-12-28 about a Windows trojan aimed at AI development machines. It is not a bug in Claude Code or Cursor. It is a credential stealer that reads the login files those tools already keep on the machine, while running seven crypto miners in the background.

![CVERC advisory page: 关于针对人工智能开发环境的复合型木马病毒攻击活动的预警报告, published 2026-12-28](../../../assets/images/blog/cverc-claude-code-trojan-2.png)

*The advisory page on cverc.org.cn, published 2026-12-28. The sample screenshot in the middle is the analysis platform page in the cover image above.*

## What the sample is

The technical annex describes `WindowsHostService.exe`, a 1,311,832-byte PE32 .NET executable (internal version 1.2.875) that pretends to be a Windows system service. On the CVERC analysis platform the file `NtSvcF753.exe` with the same MD5 was flagged by 15 of 31 engines, with tags for mining behavior and trojan. The bundled YARA rule is dated 2026-12-14, and the advisory note says defenders can look up samples on virus.cverc.org.cn.

| Item | Value |
| --- | --- |
| Size | 1,311,832 bytes (~1.25 MB), PE32 .NET |
| MD5 | `210c695869c707399f0332ec58d25350` |
| SHA-256 | `7e27e46563f57cd18db382d6ff6b4e8f68b90e669376e9776b4f8b0c13662e95` |
| Masquerade | Windows system service; drops into `%LOCALAPPDATA%\Microsoft\Windows\Caches\1C212048\` |
| C2 | `wss://2-shared-ai.com:443/ws`, plus 10 fallback nodes under `*.giize.com` |
| HTTP UA | `MinerClient/1.0` |

## The part that matters for coding agents

The annex lists two AI-tool routines by name:

- **STEAL_CLAUDE** reads `%USERPROFILE%\.claude\.credentials.json` and uploads the raw credential JSON to `/api/claude/upload`.
- **STEAL_CURSOR** opens `%APPDATA%\Cursor\User\globalStorage\state.vscdb`, runs `SELECT key, value FROM ItemTable WHERE key LIKE 'cursorAuth/%' LIMIT 32`, extracts fields such as `cursorAuth/accessToken`, `refreshToken`, `cachedEmail` and `stripeMembershipType`, decrypts tokens through DPAPI and Windows `BCryptDecrypt` (AES-GCM) when they are wrapped, then posts to `/api/cursor/upload`.

Alongside those it steals cookies from 18 browsers (via NirSoft's ccv.exe and mzcv.exe), Discord tokens and Telegram sessions. The advisory's risk section spells out the consequence: stolen coding-agent credentials put private repositories at risk, and stolen tokens can be resold or burned.

For context: Anthropic's own documentation says Claude Code stores its login at `%USERPROFILE%\.claude\.credentials.json` on Windows (inheriting your user profile's access controls), at `~/.claude/.credentials.json` with mode 0600 on Linux, and in the Keychain on macOS; `CLAUDE_CONFIG_DIR` moves the file. On Windows there is no extra layer between a process running as you and that file.

## How it stays resident

The advisory details a long list that is worth reading if you do incident response: ConfuserEx obfuscation with control-flow flattening, process hollowing into signed .NET hosts (InstallUtil.exe, RegAsm.exe, RegSvcs.exe, MSBuild.exe), four scheduled tasks named Windows Update Monitor / Windows Update Background Worker / Windows Update Health Handler / System Security Initialization, an `HKCU\...\Run` entry plus a startup `.lnk`, Defender exclusions for `C:\` and the cache directory, UAC set to never notify, firewall rules named RuntimeCache and SecurityHealthHost*, and a fake NVIDIA Corporation root certificate (OU=WUBE40) added to the trusted root store. Seven miners cover 30-plus GPU/CPU coins, with a local StratumProxy to hide wallet addresses, GPU temperature control, and avoidance of Taskmgr, ProcessHacker and a long list of games and streaming apps.

## What CVERC tells you to do

The advisory's cleanup section is specific: block `2-shared-ai.com` and `*.giize.com`, audit access logs for `/api/boot/event`, `/api/claude/upload`, `/api/cursor/upload` and the `MinerClient/1.0` user agent, terminate suspicious `InstallUtil.exe`/`MSBuild.exe`/`NtSvcF753.exe` processes, remove the four fake Windows Update tasks and the cache directory, restore Defender exclusions, UAC values (ConsentPromptBehaviorAdmin=5, PromptOnSecureDesktop=1), firewall rules and root certificates. If a host ran the sample, rotate browser sessions, Discord tokens, Telegram sessions, Claude Code/Anthropic API or OAuth credentials and Cursor account tokens. It also suggests not saving important logins in browsers and managing AI agent credentials and permissions deliberately.

## Where relay API keys fit

If you run Claude Code through an API gateway, the `.credentials.json` OAuth file is not what authenticates you — the request carries `ANTHROPIC_API_KEY`, set in the environment or returned by an `apiKeyHelper` script. That changes which file a stealer needs, not whether one is worth stealing: your key is usually sitting in `settings.json`, a shell rc file, or the helper script itself, and a stolen key is spending your balance. Rotating a Poixe key is a few clicks in the console; silent usage spikes are worth checking.

It is also worth remembering what else lives in `~/.claude`: session transcripts under `~/.claude/projects/<project>/<session-id>.jsonl` are plaintext, and the advisory does not claim this sample reads them. Another stealer could.

On Poixe the Anthropic base URL is the bare host without `/v1`, billing is 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28.

## Sources

- CVERC advisory, 关于针对人工智能开发环境的复合型木马病毒攻击活动的预警报告 (2026-12-28) — https://www.cverc.org.cn/head/zhaiyao/news20261228-fhxmmbd.htm
- CVERC technical annex (PDF, 15 pages: hashes, IoCs, cleanup steps, YARA rule, MITRE mapping) — https://www.cverc.org.cn/head/zhaiyao/fhxmmbd/CVERC-VAR-20261228.pdf
- CVERC national analysis platform — https://virus.cverc.org.cn
- Claude Code docs, Authentication (credential storage per OS) — https://code.claude.com/docs/en/authentication
- Claude Code docs, Manage sessions (transcript storage) — https://code.claude.com/docs/en/sessions
- MACCUS, "Trojan steals Claude Code and Cursor logins and hides when Task Manager opens" (2026-12-28) — https://maccus.fr/en/windows-trojan-claude-code-cursor-logins
- Crowdfund Insider, Chinese authorities alert AI devs to new crypto mining malware (2026-12-28) — https://crowdfundinsider.com/2026/12/332759-chinese-authorities-alert-ai-devs-to-new-crypto-mining-malware-targeting-claude-code-and-cursor/
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com
