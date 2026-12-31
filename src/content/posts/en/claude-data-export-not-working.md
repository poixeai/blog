---
title: "Claude data export not working? The 24-hour link, the manifest.json trap and the settings path that does work (December 2026)"
pubDatetime: 2026-12-31T11:20:00Z
modDatetime: 2026-12-31T11:20:00Z
description: "Claude's Export data button lives under Settings > Privacy and only exists on the web app and Claude Desktop, not on iOS or Android. The emailed link expires in 24 hours and can work once, a large export can land as a tiny manifest.json plus several ZIPs, and closing an account before exporting can leave newer chats out."
tags: [claude, data-export, privacy, how-to]
draft: false
ogImage: "../../../assets/images/blog/claude-data-export-cover.png"
---

![Declaude, a browser tool that drafts a data-preservation email to Anthropic's privacy team, asking whether an account was included in the December 15-27 Umber Finch test](../../../assets/images/blog/claude-data-export-cover.png)

*Declaude (`declauding.org`) drafts a preservation request for `privacy@anthropic.com`; only the visitor sends it. Screenshot taken 2026-12-31.*

Anthropic says it is deleting the data it collected during the **Umber Finch** device test that ran in Claude Desktop from December 15 to 27, 2026, and a proposed class action over the test was filed in California on December 30. That combination has sent a lot of people to the same button: **Export data**. And a lot of them have come back complaining that the export "doesn't work" — no email, a link that already expired, or a download that turns out to be one 2 KB `manifest.json`.

Here is what Anthropic's own export article says, what it does not cover, and where the common failures actually come from.

## Where the button is (and where it isn't)

Individual Claude users on **Free, Pro, Max and Ultra** can export from **[Settings > Privacy](https://claude.ai/settings/data-privacy-controls)**, on the web app or in **Claude Desktop**, then click "Export data". Anthropic is explicit that exports cannot be run from **Claude for iOS or Android** — if the button is missing on your phone, that is not a bug.

On **Team and Enterprise**, the button only appears after an organization Owner turns on "Allow members to export their own data". Primary Owners do not see the button in their personal settings at all; they export the whole organization from **Organization settings > Data and privacy** instead.

## What is in the ZIP — and what is not

| In the export | Not in the export |
|---|---|
| Conversation history and account user data | Original files you uploaded |
| Voice recordings you shared | Artifacts' text, files, saved data, comments, older versions |
| Claude Duet chats, working notes, scheduled tasks (Pro/Max/Ultra) | Your Personal Finance dashboard (not yet included) |
| Monthly recaps (with some exceptions) | Deleted artifacts, and legacy artifacts made before September 16, 2026 |

Artifacts show up as **links**, not copies. Anthropic is also in the process of removing artifacts' saved data from exports, so what you get depends on when the change reaches your account. If you want a copy of an artifact, open it and export or download it yourself before it disappears or your account closes — after closure the links will not open.

## Why exports "fail", and what to do about each case

**1. The link expires in 24 hours and may work only once.** The email goes to the address on your account, and you must be signed in to use the link. Download immediately. If it expired, repeat the export; if the link was sent because your personal account was already closing, you cannot repeat it, and Anthropic says to contact Support quickly — once the data is deleted, the export cannot be re-sent.

**2. You only got `manifest.json`.** This is not a failure. Open it: it contains links to your data. Stay signed in to the same account, open **one link at a time**, and let each file finish downloading before starting the next.

**3. Two ZIPs and files overwrite each other.** Larger accounts can receive several ZIPs, and newer chats may be in a separate one. Unzip each into its **own folder**; Anthropic warns that same-named files from different ZIPs can overwrite one another. In those newer chats, long tool results may also be shortened.

**4. Export before you cancel, not after.** The export emailed when a personal account closes may be missing newer chats or messages. Do the export first, save the files, then cancel or close. Anthropic also warns that this closing export never includes copies of your artifacts.

**5. You want it on another account.** You cannot import an export into another personal Claude account, and Anthropic does not support migrating data between personal accounts. Team/Enterprise members can move work into the organization workspace without an export, but only if both accounts use the same email address.

## Export is not the same as a privacy request

An export is a copy for you. A privacy request asks Anthropic to answer questions in writing. `declauding.org`, a small browser-only generator, addresses the second one: pick your country and, in the US, your state; pick "Preserve my records" or "Export & cancel"; it produces an email to **privacy@anthropic.com** asking whether your account or devices were part of the December 15-27 test, which records were preserved and for how long, and whether anything was already deleted. The site says drafts are built in the browser and only you send them, and that a preservation request alone does not impose a litigation hold — you need the written reply.

Worth knowing before you write that email: Anthropic said the test ran on **fewer than 10% of Free, Pro, Max and Ultra accounts** using Claude Desktop, and never on **Team, Enterprise, API accounts, or Claude Code in the terminal**. If you only call Claude models through an API gateway such as Poixe AI (`claude-opus-5-6`, `claude-sonnet-5-6` and the rest of the `claude-*` IDs), the device test is not about your account.

The class action filed for the two plaintiffs in the Northern District of California on December 30, 2026 — *Boswell et al. v. Anthropic, PBC*, No. 3:26-cv-17205 — asks for the same paper trail to be preserved. It is a complaint, not a ruling: no class has been certified and no findings have been made.

## Sources

- Anthropic, [Export your Claude data](https://support.claude.com/en/articles/9450526-export-your-claude-data) (Claude Help Center, page updated 2026-12-23)
- Anthropic, [Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude) (Claude Help Center, updated 2026-12-29)
- Declaude, [Request your Claude data](https://declauding.org/) (accessed 2026-12-31)
- Hall Attorneys, [Boswell et al. v. Anthropic, PBC, No. 3:26-cv-17205](https://www.hallattorneys.com/dockets/anthropic) (complaint filed 2026-12-30, ECF No. 1)
- Anthropic, [Privacy Policy](https://www.anthropic.com/legal/privacy) (§ 4, privacy rights request process)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) (model IDs checked 2026-12-31; Claude models on Poixe use the Anthropic Messages endpoint at `https://api.poixe.com`, no `/v1`)
