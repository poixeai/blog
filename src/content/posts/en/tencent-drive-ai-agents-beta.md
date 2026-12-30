---
title: "Tencent Drive opens beta: an agent-first cloud drive with 5GB free, 1TB on Buddy One, and OpenClaw / DeepSeek Harness connectors"
pubDatetime: 2026-12-30T22:25:00Z
modDatetime: 2026-12-30T22:25:00Z
description: "Tencent Drive (腾讯网盘) started handing out beta invites on 27 December 2026. 5GB free, 1TB shared with a Buddy One subscription, official connectors for WorkBuddy and Tencent Docs, plus support for DeepSeek Harness and OpenClaw over MCP. What is confirmed, what is still missing."
tags: [tencent, agent, openclaw, mcp, news]
draft: false
ogImage: "../../../assets/images/blog/tencent-drive-ai-agents-beta-cover.png"
---

![Tencent Drive official site (drive.tencent.com)](../../../assets/images/blog/tencent-drive-ai-agents-beta-cover.png)

*Screenshot: drive.tencent.com, captured 31 December 2026. The site is still a single "申请体验" (apply for access) screen.*

Tencent has begun handing out beta places for **腾讯网盘 (Tencent Drive)**, a cloud drive built for AI agents rather than for people uploading files. IT Home reported the invites on 27 December 2026, citing users; TechNode picked it up in English a day later. The product is not new — applications opened on 29 October — but this is the first time ordinary applicants have been let in.

## What the product is

The official site describes it in one line: "你的AI网盘 不止于存" — your AI drive, not just for storage. The pitch is that agent work leaves context scattered across apps and devices (knowledge bases, meeting notes, chat logs, generated files), and the drive is meant to be where that context pools so any connected agent can read it.

Tencent groups the features into four buckets: storage, connectivity, intelligence, security. The connectivity part is the interesting one. The site says the drive "连接多个 AI 应用 / 共享存储，聚合上下文" — one copy of the material, several agents using it.

## What is confirmed, and by whom

| Item | Detail | Where it comes from |
|---|---|---|
| Beta invites | Started 27 Dec 2026 | IT Home, citing user reports |
| Applications | Opened 29 Oct 2026, still open | IT Home / TechNode |
| Free tier | 5GB | IT Home, citing user reports |
| Buddy One tier | 1,024GB (1TB) | IT Home; confirmed in WorkBuddy's Buddy One benefits doc |
| Official connectors | WorkBuddy 资料库, 腾讯文档 | IT Home / TechNode |
| Agents supported | WorkBuddy desktop, DeepSeek Harness, OpenClaw | IT Home / TechNode |
| Extensibility | MCP protocol, plus custom connectors | IT Home / TechNode |
| Entry point | drive.tencent.com, "申请体验" | Official site, checked 31 Dec 2026 |
| Billing | Included with WorkBuddy membership, not sold separately | Official site |

Worth flagging the provenance: the 5GB free figure comes from user reports relayed by IT Home, not from a Tencent pricing page — the landing page currently shows nothing but the apply button. The 1TB figure is solid, because Tencent's own Buddy One documentation says the drive shares WorkBuddy's 1TB storage allowance.

## Where the 1TB actually comes from

![WorkBuddy pricing page with Buddy One VIP at ¥700/month](../../../assets/images/blog/tencent-drive-ai-agents-beta-2.png)

*Screenshot: workbuddy.cn/pricing, captured 31 December 2026. Buddy One VIP at ¥700/month (crossed out ¥1,399), 50,000 shared credits, 1TB storage.*

Tencent Drive has no separate subscription. It ships inside **Buddy One**, the cross-app membership that bundles WorkBuddy, Tencent Meeting, Tencent Docs, ima and Tencent Drive. On the pricing page (captured 31 December 2026) Buddy One VIP is listed at **¥700/month** against a crossed-out ¥1,399, with 50,000 credits a month (20,000 base plus 30,000 bonus) and **1TB of storage**.

The benefits doc is explicit that the 1TB is one pool, not one per product: WorkBuddy's 1TB is shared by Tencent Docs, ima and Tencent Drive, and linking several accounts does not multiply the allowance. You have to link the Tencent Drive account to receive it, and if the membership lapses the extra 1TB is withdrawn — files already stored stay, and you can still download them.

## What is still missing

- **No general availability date.** Tencent has not published one.
- **No enterprise admin controls described**, even though the site's security section talks about agents reading files "according to configured permissions".
- **No standalone price** — if you only want the drive and not WorkBuddy, there is no SKU for that today.
- **The connector list is short.** Two official connectors plus MCP is a beginning, not an ecosystem. IT Home's report reads like a product page, not a stress test.

## Why this matters if you run agents

Two things are new here. First, a big cloud vendor is shipping **storage as an agent primitive** rather than as a file-sync feature — the selling point is shared context, not gigabytes. Second, Tencent named third-party agents in its own product copy: DeepSeek Harness and OpenClaw sit next to WorkBuddy instead of being treated as competitors. That is unusual for a Chinese platform announcement and says something about where agent users actually are.

For anyone already running OpenClaw or DeepSeek Harness, the practical question is whether "the agent can read the same working folder from another device" replaces whatever ad-hoc directory you are sharing today. The answer for now is: only in beta, and only through the desktop clients whose connectors Tencent has listed.

If you are wiring one of those agents to a model endpoint in the meantime, the provider settings are in [OpenClaw custom provider setup](/blog/posts/en/openclaw-custom-provider-poixe/) and [DeepSeek Harness 0.4.0 notes](/blog/posts/en/deepseek-harness-0-4-0-rc1/).

## Sources

- Tencent Drive official site (captured 2026-12-31): https://drive.tencent.com/
- IT Home, "腾讯网盘内测名额开始发放，免费用户提供 5GB 存储空间" (2026-12-27): https://www.ithome.com/1/048/181.htm
- TechNode, "Tencent begins testing cloud storage built for AI agents, including DeepSeek and OpenClaw" (2026-12-28): https://technode.com/2026/12/28/tencent-begins-testing-cloud-storage-built-for-ai-agents-including-deepseek-and-openclaw
- WorkBuddy, Buddy One VIP 会员权益说明 (captured 2026-12-31): https://www.workbuddy.cn/docs/workbuddy/Buddy-One/Benefits
- WorkBuddy pricing page (captured 2026-12-31): https://workbuddy.cn/pricing/
- AI Weekly summary (published 2026-12-29): https://aiweekly.co/alerts/tencent-beta-tests-ai-agent-cloud-drive-for-deepseek-openclaw
