---
title: "Claude Desktop's umber-finch check ran 153 local queries and built a 136-field report — Anthropic says it was an account-farm test (December 2026)"
pubDatetime: 2026-12-28T04:35:00Z
modDatetime: 2026-12-28T04:35:00Z
description: "A LiteLoaderCC analysis documents umber-finch, a device check in Claude Desktop that runs only in 1p sign-in mode, makes 153 local system queries and produces a 136-field report. Anthropic's Addy Osmani says it was a test to catch account farms and access resellers, did not read chats, and has been turned off."
tags: [anthropic, claude, privacy, security]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-umber-finch-device-check-cover.png"
---

![One captured response asked for 26 checks; a separate offline run made 153 local queries and produced 136 report fields](../../../assets/images/blog/claude-desktop-umber-finch-device-check-cover.png)

*LiteLoaderCC's summary card for the Windows 20.3155.1 analysis: a captured server response named 26 checks, and an offline run of the decrypted component made 153 local system queries and produced 136 report fields. Source: LiteLoaderCC, MIT-licensed repository.*

On 27 December, an X account posting as @WildVariable01 published a list of 128 items it said Claude Desktop collects from a Windows machine. The post had 7,627 likes, 1,124 reposts, 1.2 million views and 4,636 bookmarks when we checked on 28 December. The list matches a public report by **LiteLoaderCC**, an open-source plugin loader for Claude Desktop (1,243 stars and 165 forks on GitHub, repo created 23 December 2026). The report, dated 25 December, documents a component codenamed **umber-finch** in Claude Desktop for Windows.

Sixteen hours later — 19:55 UTC on 27 December, 03:55 Beijing time on 28 December — Addy Osmani, whose X bio lists Claude Code at Anthropic, replied in the same thread: "This was a test on some Claude Desktop accounts to help us catch account farms and people who resell access to Claude, which is against our policy. It didn't read your chats and we've turned off the test." That reply had 1,075 likes and 1.02 million views at the same check, and the Hacker News submission of it — titled "Anthropic engineer confirms putting a trojan in Claude Desktop" — sat at 379 points and 108 comments. Anthropic has not published a separate statement.

## What umber-finch is

Per the report, umber-finch is a device check built into Claude Desktop: it posts to `/api/organizations/{org}/device_check_token` and is triggered around sign-in. Four details make it more than a routine crash report:

- **Sign-in mode.** It runs only when the app is in `1p` (first-party account) mode; `3p` mode does not trigger it. The authors found no personal on/off switch.
- **Remote gate.** A server-side gate (`4002574122`) must be on, and the account and organization have to pass compliance conditions (no compliance flags, default data retention, no customer key).
- **Timing and throttle.** It fires about 30 seconds after sign-in (about 45 seconds after OAuth), and on the ordinary launch path at most about once per account per 24 hours. The sign-in/grant path is not throttled.
- **Encrypted payload.** `resources/umber-finch.bin` holds mutually exclusive AES-256-GCM blocks: 255,597 bytes in four blocks for version 20.3155.1, 191,337 bytes in three blocks for 19.39161.4. The key is the first 32 bytes of a `grant` the server returns in its first response. The same grant opened block 1 in both versions, so the key is not per-version.

The client's final submission carries an 8,291-byte blob: a P-256 ECDH public key, a random IV, a 16-byte value whose algorithm is unknown, and an 8,192-byte AES-256-CTR ciphertext. Only Anthropic can decrypt it.

## The numbers from one capture and one offline run

| Item | Figure |
|---|---:|
| Checks the server requested in one captured response | 26 |
| Fields the outer Windows component implements | about 38 |
| Local system queries in an offline run of the decrypted component | 153 |
| Fields in the report JSON from that run (32 bool, 30 int, 47 string, 27 list) | 136 |
| Fixed size of the encrypted output | 8,291 bytes |
| Windows versions analysed | 19.39161.4, 20.3155.1 |

The 153 queries ran inside a decrypted wasm module loaded through the app's native addon, in an offline harness. The report is careful about what that proves: the harness ran as `node.exe` with placeholder inputs, and because the output length is fixed, two runs with different answers both produced 8,291 bytes.

## What it looks at

The report groups the queries into identifiers (MachineGuid, SQM MachineId, Windows product ID, install date, TPM endorsement and storage-root public keys, hardware keys), hardware and firmware (CPU topology, GPU driver, disk models, motherboard, BIOS, ACPI/SMBIOS tables, displays), system security (Secure Boot, TPM, BitLocker, Defender status, code-integrity policy, licensing, developer mode, third-party security software), virtualization and cloud signatures (VMware, VirtualBox, QEMU, Parallels, Xen, AWS, GCE, Azure), and process state (startup arguments, loaded DLLs, debugging state, and a signature table for injection and hook tools such as frida, MinHook, EasyHook, Detours, Sandboxie, proxychains, Proxifier and faketime).

Two network details are worth reading twice. The `clash` tag comes from a listening port, not a process name: the code reads the TCP table and matches port 7890, and in the authors' test another proxy listening on 7890 was labelled `clash`. Where the `sing_box` tag comes from is unknown. The hosts-file check looks for rewrites of Anthropic, Claude, Cloudflare, Sentry, Datadog, Statsig and Stripe domains.

## What the report did not find

None of the 153 queries in that run read chat contents, files or typed text; keyboard and mouse input appears only as five-second event counts from the outer component. The authors also list what they could not resolve: the full mapping from 153 queries to 136 report fields, the meaning of some single-letter native commands, how long the server keeps reports, and whether macOS runs the same path — only the Windows branch was executed.

A separate section of the same repository covers Claude Code CLI (static analysis of version 2.1.308). It found no reference to umber-finch there; it describes separate usage events that can include device, account and session IDs, the working directory, shell, Git branch, username, changed files, recent commits, a hash of the remote URL, subscription type, terminal, package managers and a custom endpoint's domain and gateway software type.

![The umber-finch report on GitHub: a Chinese-language document titled "Claude 桌面端设备检查 umber-finch 全流程分析报告", dated 2026-12-25](../../../assets/images/blog/claude-desktop-umber-finch-device-check-2.png)

*The 25 December report on GitHub (written in Chinese), showing its one-page summary. Source: LiteLoaderCC repository.*

## What Anthropic said

Anthropic's public position in that reply is narrow: the check was a test on some accounts to detect account farms and resale of access, it did not read chats, the test is off, and the company will explain how it works if it makes it part of abuse prevention. The report's own framing is risk control: the proxy, virtual-machine and hook-tool tags line up with detecting shared access, resellers and automated clients. Whether 136 fields are proportionate to that goal is a policy question the document does not settle — and the document itself notes that the offline run is not a record of what a real signed-in Claude Desktop sends.

If you would rather not run a desktop client that does this, an API endpoint skips the client entirely: Poixe AI lists 188 model IDs as of 28 December 2026, charges 8.0 折 (20% off official list prices) and starts at a $5 top-up. The OpenAI-compatible endpoint is `https://api.poixe.com/v1`; Claude models are served on the Anthropic Messages endpoint `https://api.poixe.com` (without `/v1`).

## Sources

- LiteLoaderCC, device-check umber-finch conclusions (dated 2026-12-25; Windows 19.39161.4 static analysis, 20.3155.1 capture and offline run): https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/device-check-umber-finch-conclusions.md
- LiteLoaderCC, field reference — 26 checks, 153 queries, 136 fields, CLI section: https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/field-reference.md
- Original X post by @WildVariable01, 2026-12-27 03:32 UTC: https://x.com/WildVariable01/status/2137028909870858703
- Addy Osmani reply, 2026-12-27 19:55 UTC: https://x.com/addyosmani/status/2137276318526148657
- Hacker News thread (379 points, 108 comments, checked 2026-12-28): https://news.ycombinator.com/item?id=51080837
- GitHub repository metadata (1,243 stars, 165 forks, created 2026-12-23; queried 2026-12-28): https://api.github.com/repos/LiteLoaderCC/LiteloaderCC
- Poixe AI `/v1/models` (188 IDs, checked 2026-12-28) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
