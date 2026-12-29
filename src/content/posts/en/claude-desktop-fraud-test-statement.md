---
title: "Anthropic's first written statement on Umber Finch: under 10% of personal accounts, 15–27 December, and mobile had similar code"
pubDatetime: 2026-12-29T12:55:00Z
modDatetime: 2026-12-29T12:55:00Z
description: "A Claude Help Center article published on 29 December 2026 says the Claude Desktop fraud-prevention test ran from 15 to 27 December on fewer than 10% of Free, Pro, Max and Ultra accounts, never on Team, Enterprise, API accounts or terminal Claude Code, and that the iOS and Android apps carried code from a similar test."
tags: [anthropic, claude, claude-desktop, privacy]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-fraud-test-statement-cover.png"
---

![Claude Help Center article "Removing a fraud prevention test from Claude", updated 29 December 2026: the test ran on fewer than 10% of Free, Pro, Max and Ultra accounts and the code was broader than the test required](../../../assets/images/blog/claude-desktop-fraud-test-statement-cover.png)

*Anthropic's own account, published 29 December 2026: fewer than 10% of personal accounts, 15–27 December, chats not read, code "broader than the test required". Source: Claude Help Center (support.claude.com), captured 2026-12-29.*

Two days after the umber-finch check inside Claude Desktop became public, Anthropic has put its side on the record. A Claude Help Center article titled [Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude), published on **29 December 2026**, says the test ran from **15 to 27 December** on **fewer than 10% of Free, Pro, Max and Ultra accounts**, never on Team or Enterprise plans, API accounts, or Claude Code in the terminal, did not read chats or documents, and is now off, with the collected data being deleted.

Until now the record came from outside: an X post by @WildVariable01 on 27 December listing 128 items, a LiteLoaderCC analysis (153 local system queries, a 136-field report), and a reply from Addy Osmani, whose bio lists Claude Code at Anthropic, saying it was an account-farm test that had been turned off. Anthropic had not published a separate statement. This article is that statement — and it adds what outside analysis could not prove: how many accounts, which plans, which data categories, and which versions remove the code. The Hacker News submission of the article sat at **785 points and 573 comments** on 29 December, in the same 48-hour top list where the original umber-finch thread was at 3,021 points.

## What Anthropic now says

| Item | Anthropic's statement (29 December 2026) |
|---|---|
| Test window | 15–27 December 2026 |
| Who it reached | "fewer than 10%" of Free, Pro, Max and Ultra accounts using Claude Desktop — no absolute number |
| Who it never touched | Team and Enterprise plans, API accounts, Claude Code in the terminal, third-party installs, Claude for Government; a personal plan on a work device could still have been included |
| Status | switched off for all users; collected data being deleted; code removed by updating the app |
| Fixed versions | stable **20.3155.2**; latest channel **20.9373.0** or higher; staggered **19.39161.8** or higher |
| Mobile | the iOS and Android apps "also included code related to a similar test"; off, data being deleted, app updates to remove it still pending |
| Stated purpose | a spike in account abuse, including bulk fake accounts resold to banned users or people in unsupported regions |

## The sentence that concedes the criticism

The technical objection to umber-finch was never only that a check existed; it was that the code's capability was wider than the payload it actually sent. Anthropic now says so itself:

> "While our intention was only to gather limited data that would help us prevent abuse, this code was broader than the test required, and could have allowed for access to data that we did not collect. We will find ways to be more transparent with users when conducting similar tests in the future."

That is an admission of over-broad code, paired with a promise about future tests. It does not itemise which capability exceeded the test, and it does not say whether any account was banned or suspended because of the check — a question the article does not address.

## What it collected, and what it says it did not

![Claude Help Center list of the data categories collected in the fraud-prevention test, the "What we did not collect" line, and FAQ entries with the 15–27 December window and version numbers](../../../assets/images/blog/claude-desktop-fraud-test-statement-2.png)

*The data categories Anthropic lists, the "we did not read your chats" line, and the FAQ with the test window and the versions that remove the code. Source: Claude Help Center, captured 2026-12-29.*

The article lists seven categories, varying by device:

- **Device identifiers** — machine IDs, hardware serial numbers, public keys from the TPM security chip; hashed on the computer before the report was sent, except one public key the app created, which it says it hashed before storing.
- **Hardware** — processor, memory, graphics card, disk model.
- **System and security settings** — OS version, disk-encryption status, antivirus status.
- **Network settings** — connection type, including whether a VPN or proxy was in use.
- **Region settings** — time zone, language, country.
- **Device setup** — whether the computer was accessed remotely or managed by an employer or school.
- **Specific tools** — whether certain tools were present, such as ones used to disguise a device.

What it says it did not collect: "your chats, your documents, or anything you typed." The FAQ adds that the check could not control the device.

## What to do, and what is still open

- **Update Claude Desktop.** It updates itself unless you are on Linux or your organisation manages updates. Linux apt installs: `sudo apt update && sudo apt upgrade`; managed devices: ask IT; otherwise claude.ai/download. The versions that carry the removal: stable 20.3155.2, latest 20.9373.0+, staggered 19.39161.8+.
- **No deletion request is needed.** Anthropic says the data is being deleted, except where it is legally required to keep it.
- **A file named Umber Finch on disk is not evidence.** Anthropic says the file was created when the app asked its servers for permission to run the check, before anything was collected.
- **Mobile updates are still coming.** The iOS and Android apps carried "code related to a similar test"; Anthropic gives no dates and no data list for the mobile side.
- **Unanswered:** the absolute number of accounts, whether the check ever led to a ban, and the exact capability that made the code "broader than the test required".

## If you only use Claude through an API

The exclusion list matters for developers: API accounts, terminal Claude Code, Team and Enterprise plans and third-party deployments were never in the test. A per-token API key does not run the Claude Desktop check — the code lived in the desktop app, not in the model endpoint.

For that API-only path on Poixe AI, the Anthropic-compatible endpoint is `https://api.poixe.com` (header `X-Api-Key`); the model list showed **188 model IDs** on 29 December 2026, at **0.8× list price** with a **$5 minimum top-up**. That snapshot is a different product surface from the desktop app this article is about, and none of that code shipped in it.

## Sources

- Anthropic, Claude Help Center, "Removing a fraud prevention test from Claude", published 29 December 2026: https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- LiteLoaderCC, umber-finch device-check conclusions and field reference (25 December 2026): https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/device-check-umber-finch-conclusions.md · https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/field-reference.md
- Original X post by @WildVariable01, 27 December 2026: https://x.com/WildVariable01/status/2137028909870858703
- Addy Osmani reply, 27 December 2026: https://x.com/addyosmani/status/2137276318526148657
- Hacker News best list (785 points / 573 comments for this article; 3,021 points / 792 comments for the earlier thread), checked 2026-12-29: https://news.ycombinator.com/best
- Poixe AI model list and pricing, checked 2026-12-29: https://api.poixe.com/v1/models · https://poixe.com/pricing
