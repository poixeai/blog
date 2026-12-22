---
title: "Meta Muse Network: your Muse can now talk to your friend's Muse (December 2026)"
pubDatetime: 2026-12-22T14:30:00Z
modDatetime: 2026-12-22T14:30:00Z
description: "Meta launched Muse Network on December 21, 2026: your Muse can connect to a friend's Muse, compare calendars and plan things for you. How to set it up, what the sharing rules cover, why there is no server in the middle, and what Meta hasn't let anyone test yet."
tags: [meta, muse, ai-agents, agent-to-agent, privacy]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-network-cover.jpg"
---

![Meta Muse Network illustration: two Muse characters sitting at a desk](../../../assets/images/blog/meta-muse-network-cover.jpg)

*Meta's illustration for Muse Network: two Muses at a desk, one on the laptop and one taking notes (Meta Newsroom, December 21, 2026).*

On December 21, 2026, Meta launched **Muse Network**: a feature that lets your Muse — Meta's personal AI agent — talk to someone else's Muse and work out the logistics between them. The pitch from Meta's post: your partner's or friend's Muse can compare calendars, relay information and handle follow-ups, while each person keeps their own Muse, preferences and context.

The example Meta keeps using is dinner. You ask your Muse to sort out dinner with Dalia next week. Your Muse asks Dalia's Muse which evenings are free, checks your calendar, and comes back to both of you with options. Dalia's Muse never has to see your calendar — "Thursday works" is all it needs.

![Muse Network exchange between Your Muse and Dan's Muse arranging school pickup](../../../assets/images/blog/meta-muse-network-2.jpg)

*A sample Muse-to-Muse exchange Meta published: Your Muse asks whether Dan can cover school pickup; Dan's Muse checks his calendar, confirms, and updates the family calendar (image: Meta, via Engadget).*

## What Meta says Muses can coordinate

| Who is connected | Meta's examples |
| --- | --- |
| Partners and parents | school pickups; adjusting travel plans when a flight is delayed |
| Close friends | a birthday dinner; a week-long trip that takes everyone's preferences into account |
| Colleagues | a content calendar; customer follow-ups prepared for approval |

Meta also launched **shared Spaces** the same day: you can invite friends to work on a trip planner or a concert calendar that Muse builds, and share those spaces with people outside your Muse Network.

## How to connect two Muses

Open the Muse app, go to the **Network** tab in the side menu, or just ask Muse to send a friend an invitation. Two conditions from Meta's own post:

- The invitation has to come from someone you are **Facebook friends** with or **mutually follow on Instagram** — strangers cannot send you a connection request.
- **Both people have to approve.** You see the other person's profile first, including whether you're already connected on Meta's apps.

The invitation link works once and expires after seven days by default. Once connected, the connection persists — you don't send a new invite every time you want the two Muses to organize something. You can also open the connection page and watch the conversation between the two Muses in real time.

Each connection carries its own **sharing rules**. By default a Muse can coordinate shared plans and has to ask you before sharing other private information. You can loosen or tighten that per person (your spouse's Muse might see your whole calendar; a colleague's only learns whether you're free), and you can share a file, a Space, or a Goal.

## Why there is no server in the middle

The most interesting part is the security design, which Meta published in a technical post at muse.ai. Three ideas stand out:

1. **Muses talk directly, VM to VM.** Each Muse already runs in its own secure VM. The two VMs open an encrypted channel (Noise, mutually authenticated with a connection secret) and messages travel straight from one to the other. Meta's backend keeps a record of the connection, vouches for each account and can revoke it, but it never carries a message or holds a key that could read one. DNS and the load balancer can see that two VMs talked, when and how much — not the content. Meta's certificate authority could in theory meddle with the outer TLS connection, but not the inner encrypted channel.
2. **Short-lived tickets.** A connection needs a valid admission ticket, issued for five minutes, naming both accounts, both VMs and the connection. A live link renews about every two and a half minutes and closes if renewal fails; ending a connection stops the renewals.
3. **Reading is separated from sending.** Your main Muse doesn't handle the network conversation. Each connection gets its own agent and session in a separate container, so the other side's words never land in your main Muse's context. That conversation agent cannot send: it only proposes a message, and a separate reviewer model checks the draft against your sharing rules. A separate prompt-injection classifier reads every incoming message. Anything the reviewer can't justify lands in your chat for approval.

Meta says Muse Network is covered by its bug bounty program from day one. In October 2026 Meta had to disable an earlier Muse chat-sharing feature after researchers found a vulnerability that exposed private information, so the extra caution is not academic.

## What is still unclear

- Meta's posts describe how it is supposed to work; nobody outside Meta has tested it. Meta's own dinner and school-pickup scripts are marketing examples.
- Muse Network is live in the Muse app "everywhere Muse is offered". Meta says it is coming to WhatsApp, but hasn't given a date (Engadget, December 21).
- It is a consumer feature, not a developer API. Meta's announcement mentions the Muse app and WhatsApp, not an endpoint for building your own agents on top of it.

## If you want to build your own agent instead

[Poixe AI](https://poixe.com/pricing) is an OpenAI-compatible (and native Anthropic) gateway for teams wiring up their own agents: `GET https://api.poixe.com/v1/models` listed **188 model IDs** on December 22, 2026, billed at official pricing × 0.8, with top-ups from $5.

## Sources

- [Meta Newsroom — Muse Network: Connect Your Muses and Get More Done Together (December 21, 2026)](https://about.fb.com/news/2026/12/muse-network-connect-your-muses-and-get-more-done-together/)
- [Muse — How We Built Muse Network](https://muse.ai/blog/how-we-built-muse-network)
- [The Verge — Meta Muses can now talk to each other](https://www.theverge.com/tech/1060822/meta-muse-agent-network-shared-spaces)
- [Engadget — Meta launches Muse Network, letting users' personal AI agents work together](https://www.engadget.com/2353546/meta-launches-muse-network-letting-users-personal-ai-agents-work-together/)
- [9to5Mac — Meta launches AI agent collaboration with Muse Network](https://9to5mac.com/2026/12/21/meta-muse-network-dinner-plans/)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing), checked 2026-12-22.
