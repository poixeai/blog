---
title: "Claude Desktop after Umber Finch: Sift's fingerprint script and Glistening Summit are still in the app (December 2026)"
pubDatetime: 2026-12-30T10:55:00Z
modDatetime: 2026-12-30T10:55:00Z
description: "Anthropic's 20.3155.2 update removed Umber Finch. Files opened on December 30 still carry Sift's script address, s-cdn.anthropic.com, and a second in-house check called Glistening Summit. What each one reads, what Anthropic's own pages disclose, and what a 77-field test found."
tags: [anthropic, claude-desktop, privacy, security]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-sift-glistening-summit-cover.png"
---

![Anthropic Trust Center subprocessor list filtered for Sift: Fraud and abuse detection, all products except Claude for Government, United States](../../../assets/images/blog/claude-desktop-sift-glistening-summit-cover.png)

*Anthropic's public subprocessor list filtered for "Sift", captured 2026-12-30. Source: trust.anthropic.com.*

On December 29 Anthropic published a help-center article about the fraud-prevention test that had been running inside Claude Desktop: it ran from December 15 to 27, reached fewer than 10% of Free, Pro, Max and Ultra accounts, and is removed in version 20.3155.2. [We wrote up that page](https://poixeai.github.io/blog/posts/en/claude-desktop-fraud-test-statement/) the same day.

A day later, two outlets that opened the app's files reported that the fixed version still carries two other device checks: Sift, a third-party fingerprinting script, and Glistening Summit, Anthropic's own code. Neither is new. Neither is mentioned on that help page.

## Three checks, one version

| Check | Written by | In 20.3155.2 | In builds since |
|---|---|---|---|
| Umber Finch | Anthropic | Removed | 15 December (test ended 27 December) |
| Sift | Sift | Script address and key in settings; loaded at most launches in an October audit | 29 October |
| Glistening Summit | Anthropic | Code present; start function returns no | 1 December |

MACCUS opened the Linux and Windows packages of 20.3155.2 and found the line `siftCdnHost:"s-cdn.anthropic.com"` plus a remote switch named `sift_browser_script_kill_switch`. On the Mac side, Patrick Wardle of Objective-See confirmed Umber Finch itself is gone.

Sulat's JP Caparas then downloaded the script from that address and ran it on a blank page, with no Claude account and every outgoing request blocked. It tried to send 77 fields in one request — screen size, time zone, graphics card, memory, and codes derived from drawing a test image and computing a test sound. It also looks for a private-browsing window and an ad blocker. He found nothing in it that reads keystrokes, the mouse, the microphone or the camera.

## What the October audit saw

Kaamel, a compliance firm, tested the Mac app, version 2.31226.1, from October 11 to 20, using a VPN to appear in the United States, Germany and Japan. The script ran in all three. It loaded at most launches, before anyone signed in, and on the firm's Free and Team accounts it sent the account ID — including in the one run where the testers opted out in the app's "Your privacy choices" panel. That matters because Anthropic said the December test never touched Team or Enterprise accounts.

![Sift's Device Fingerprinting API Guide, Overview page](../../../assets/images/blog/claude-desktop-sift-glistening-summit-2.png)

*Sift's own developer guide describes fingerprinting a device and flagging it across a network of customer sites. Source: developers.sift.com.*

The address hides who is behind it: according to MACCUS, `s-cdn.anthropic.com` is an alias for a server at `b-0.hexagon-cdn.com`, so anyone watching the app's traffic sees Anthropic's name, and a blocklist entry for Sift does not stop it.

## What Anthropic's own pages say

Sift is disclosed in one place. Filter Anthropic's public subprocessor list for it (screenshot above, read December 30) and the row reads: **Sift — Fraud and abuse detection — Products: All products except Claude for Government — United States**. Taken literally, that covers Team and Enterprise too.

Two other pages leave the name out. The cookie table lists `__ssid` with the purpose "Security", domain `.anthropic.com, .claude.ai`, a 13-month lifespan, among the necessary cookies that "cannot be refused" — and never says it belongs to Sift. (The same table also lists `anthropic-device-id`, 10 months.) The privacy policy talks about providers that help prevent fraud without naming one. And the December 29 help page contains neither "Sift" nor "Glistening Summit" — checked on the live page.

## Glistening Summit

Glistening Summit is Anthropic's own. It sits in the web pages bundled inside the app, where a note calls it an "Anti-fraud control for claude.ai sign-in" and warns that a write-up of the checks "works as a fraud evasion guide". It is written to read 23 details about the browser and device, including the graphics card, and to report about once a day to the same address Umber Finch used. In the copy that ships with 20.3155.1 and 20.3155.2, the function that decides whether to run always answers no. Whether the copy on the claude.ai website runs has not been publicly checked.

One tester posted a macOS log on X: in Claude Desktop 20.10192.1 he counted 78 parameters sent to `s-cdn.anthropic.com` six seconds before he submitted a prompt, and 11 successful requests between December 18 and 30 in which the audio and GPU fingerprints stayed identical while session IDs changed. His numbers have not been independently reproduced, and he said he could not verify equivalent audio or GPU fingerprinting in OpenAI Codex or Sentinel.

## What to do with this

- **Updating still helps.** 20.3155.2 removes Umber Finch. It does not remove Sift.
- **Cookie settings will not stop Sift.** Anthropic files `__ssid` as necessary, and those "cannot be refused".
- **You can ask for a copy of your data** through Anthropic's privacy policy route.
- **If you manage work machines**, put Sift in your records: the supplier list says it covers every product except Claude for Government.

Fraud checks themselves are ordinary — Stripe's checkout reads device signals too, and the UK regulator uses almost this setup as an example of something that normally needs consent, with fraud prevention as a possible exception. No data-protection authority is known to have ruled on Anthropic's checks, so anyone calling them a proven GDPR breach is ahead of the evidence.

## If you only call the Claude API

Nothing here changes your keys or your requests. Anthropic says the December test never ran on API accounts or on Claude Code in the terminal, and the Sift script lives in the desktop app. If your Claude calls go through a relay such as [Poixe AI](https://poixe.com/pricing) — 188 model IDs on December 30, the Claude family included, at 0.8× list price and a $5 minimum top-up — client-side fingerprinting is a desktop-app question, not an API one.

## Sources

- Anthropic, Removing a fraud prevention test from Claude (29 December 2026): https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- Anthropic Trust Center, Subprocessors (read 30 December 2026, filtered for Sift): https://trust.anthropic.com/subprocessors
- Anthropic, What cookies does Anthropic use? (read 30 December 2026): https://privacy.claude.com/en/articles/10023541-what-cookies-does-anthropic-use
- Anthropic, Privacy Policy (10 December 2026): https://www.anthropic.com/legal/privacy
- MACCUS, Claude Desktop dropped its hidden scanner but kept two device checks (30 December 2026): https://maccus.fr/en/claude-desktop-sift-glistening-summit/
- Sulat AI + Tech News, Claude Desktop's other two device checks: Sift explained (30 December 2026): https://news.sulat.com/2026/12/30/claude-desktop-sift/
- Kaamel, Claude Desktop privacy audit (30 October 2026): https://www.kaamel.com/blog/en-claude-desktop-privacy-audit
- Objective-See, Umber Finch (28 December 2026): https://objective-see.org/blog/blog_0x8B.html
- Sift, Device Fingerprinting API Guide: https://developers.sift.com/tutorials/device-fingerprinting-api
- X post by @kimmonismus (30 December 2026): https://x.com/kimmonismus/status/2138187152961703945
