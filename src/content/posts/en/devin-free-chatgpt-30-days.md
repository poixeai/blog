---
title: "Devin is free for 30 days with a ChatGPT plan: what the $200 credit covers, and how to claim it by January 3"
pubDatetime: 2026-12-25T15:10:00Z
modDatetime: 2026-12-25T15:10:00Z
description: "Cognition is giving individual Devin Free accounts 30 days of Devin powered by your own ChatGPT plan plus $200 in Devin Cloud credit. Redeem by January 3, 2027, link a GitHub account, and know the five catches: what the credit does not cover, what happens at your ChatGPT limit, and what stops when day 30 ends."
tags: [devin, chatgpt, cognition, coding-agents, free]
draft: false
ogImage: "../../../assets/images/blog/devin-free-chatgpt-30-days-cover.jpg"
---

![Devin's "Sign in with ChatGPT" artwork: Log in with ChatGPT to Devin](../../../assets/images/blog/devin-free-chatgpt-30-days-cover.jpg)

*Cognition's own artwork for "Sign in with ChatGPT" — the feature the holiday promotion is built on (devin.ai, December 2026).*

On **December 23, 2026**, Cognition posted a holiday offer on X: free Devin for ChatGPT users. Connect your ChatGPT account and you get "up to a Devin Max plan's worth of usage" — **30 days of usage from when you redeem**, redeemable **by January 3, 2027**, claimed at `app.devin.ai/chatgpt`. The details most coverage skipped are in [Devin's billing docs](https://docs.devin.ai/admin/billing/chatgpt), and one of them decides whether you get anything at all.

## What the offer actually is

It is a **one-time promotion on an individual Devin Free account**, not a discount on Pro or Max. From the docs:

| Item | What you get |
|---|---|
| Devin credit | **$200** in Devin Cloud credit, 30 days from redemption or until the $200 is used (whichever comes first) |
| Machines | Standard Linux machines |
| Devin Bots | Included |
| Model usage | Paid by **your own ChatGPT plan**, not by the $200 credit |
| Card required | No |
| Who | New and existing individual **Free** accounts, availability limited |

That is why the announcement says "a Devin Max plan's worth of usage": Max costs **$200/month** on [Devin's pricing page](https://devin.ai/pricing) (Free $0, Pro $20, Teams $80 per seat), so the credit matches one Max month — but it only buys **Devin Cloud machine time**, and the model tokens come out of a separate pocket.

## How to claim it (and the step that fails silently)

1. Go to `app.devin.ai/chatgpt`. New to Devin? Sign in with ChatGPT and claim during setup.
2. Connect a **supported paid ChatGPT plan** — Go, Plus, Pro, or Business — with plan sharing **enabled**.
3. Have a **GitHub account** connected.
4. Check that **Use your ChatGPT plan** is on: Settings > Connections, the Devin Cloud mode picker, the Devin Desktop model picker, or Devin CLI (`/billing on`).

The trap: **linking ChatGPT in Settings > Connections by itself does not grant the credit.** If you only did that, you have token sharing without the promotion. ChatGPT **Free** and **Enterprise** plans are not eligible; Business works only after an organization admin allows it in the ChatGPT Admin Console (Global settings > Tenant settings > External access > Devin > Use your ChatGPT plan: Allowed), and each seat still connects its own account.

![Devin docs: Use Your ChatGPT Plan in Devin](../../../assets/images/blog/devin-free-chatgpt-30-days-2.png)

*Devin's billing docs explain "token sharing": GPT requests draw from your ChatGPT plan, not your Devin quota (docs.devin.ai, captured 2026-12-25).*

## What the $200 does not cover

The split between "ChatGPT plan usage" and "Devin credit" is the part people misread:

- **Covered by your ChatGPT plan:** GPT model requests. In Devin Cloud, Normal, Fast, Lite, Ultra and Fusion sessions switch to GPT models while the switch is on. In Devin Desktop and CLI your model choice stays the same; GPT models bill to the plan and everything else to Devin quota.
- **Covered by the $200 credit:** Devin Cloud usage, primarily machine time.
- **Not covered by the promotion:** non-GPT models (Claude, Gemini, Kimi and so on), Devin Review, and local Devin Desktop / CLI usage.

Two more fine print lines:

- **Hitting your ChatGPT limit pauses the session.** Promo sessions wait until you have more ChatGPT usage; they do **not** fall back to spending the $200 credit.
- **Fast mode is unavailable** while the switch is on, and a ChatGPT plan can't be linked for a whole team — every Devin Teams member connects their own.

## When day 30 ends

Nothing charges you. The credit simply runs out: covered sessions stop, your Bots pause, and the account drops back to the **Free** plan with no card on file. If you redeemed on December 27, that is around January 26, 2027.

## Who this is actually good for

If you already pay for ChatGPT Plus or Pro, 30 days of Devin Cloud with Bots on a $200 credit is a real trial: hand it a GitHub repo and let a cloud session run. Someone without a ChatGPT subscription should price the subscription first — and remember that Devin **does not accept a third-party API key**, so there is no "paste a cheap gateway key into Devin" shortcut. If the point is to cut token cost on coding agents, that lives in the tools you run yourself: Claude Code, Codex CLI and OpenCode all take a base URL, and [Poixe AI](https://poixe.com/pricing) serves 188 model IDs — including `gpt-6-astra`, `gpt-6.3-astra`, `gemini-helium` and `claude-sonnet-5-6` — on one key at 20% off list, from $5, over an OpenAI-compatible endpoint at `https://api.poixe.com/v1`.

The pragmatic play for the holidays: claim the free 30 days while a ChatGPT plan is already on the card, and use the promotion for the Devin Cloud work you'd otherwise pay machine time for.

## Sources

- Cognition on X — "Happy holidays from Devin: free Devin for ChatGPT users, 30 days from when you redeem, redeem by Jan 3" (December 23, 2026): https://x.com/cognition/status/2135827449904861296
- Devin Docs — Use Your ChatGPT Plan in Devin (promotion terms, eligibility, what still uses Devin quota): https://docs.devin.ai/admin/billing/chatgpt — checked 2026-12-25
- Devin pricing — Free $0, Pro $20/month, Max $200/month, Teams $80/month per seat: https://devin.ai/pricing
- Devin blog — Sign in with ChatGPT (the underlying token-sharing feature): https://devin.ai/blog/sign-in-with-chatgpt
- OpenAI Help Center — Using your ChatGPT plan in other apps and sites: https://help.openai.com/en/articles/20001542-using-your-chatgpt-plan-in-other-apps-and-sites
- Poixe AI pricing and live model list: https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` → 188 ids on 2026-12-25
