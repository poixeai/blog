---
title: "OpenAI dots can now sit in your meetings: notes, action items, and who gets the feature (December 2026)"
pubDatetime: 2026-12-24T11:15:00Z
modDatetime: 2026-12-24T11:15:00Z
description: "OpenAI's December 22 release notes turn your dot into a meeting note-taker: it listens to your computer's audio, answers private questions mid-call, and drops notes plus action items into ChatGPT Space. Business and Enterprise only, macOS desktop app only, and an admin switch on Enterprise."
tags: [openai-dots, chatgpt, meeting-notes, ai-assistants, openai]
draft: false
ogImage: "../../../assets/images/blog/openai-dots-meeting-notes-cover.png"
---

![OpenAI dots artwork: the glowing "dots" wordmark above four fuzzy mascot characters](../../../assets/images/blog/openai-dots-meeting-notes-cover.png)

OpenAI's December 22 ChatGPT release notes add the feature dots have been missing: a dot can now follow along in your meetings, transcribe them, and hand you notes plus action items when the call ends.

The rollout is narrower than the announcement reads. Here is what shipped, which plans get it, what it costs, and where it stops working.

## What changed on December 22, 2026

The release note is short and specific:

> "With everyone's permission, your dot can now follow along and transcribe meetings, so it can help with action items. Your dot uses your computer's audio, so it doesn't join the meeting as a participant."

Three details matter more than the headline:

- **It listens to your computer's audio.** No meeting bot joins the call, so remote attendees won't see a participant called "dot". It also means the meeting has to be playing on the Mac you're sitting at.
- **You can message it privately mid-call.** OpenAI's example: "Did we agree to send the whole deck to the client or just the pricing slide?" The dot answers in ChatGPT, not in the meeting chat.
- **It watches for promises.** If you say you'll send an updated pricing audit by Friday, the dot can follow up on its own with a draft for your review.

When you stop recording, you get meeting notes and a list of action items, and both are stored in **ChatGPT Space** — not emailed, and not pushed into Notion or Docs. Recording only starts after everyone in the meeting has agreed, per OpenAI's wording.

## Who actually gets it

| Plan | Dots | Meeting notes (Dec 22 rollout) |
|---|---|---|
| Free / Go | No | No |
| Plus ($20/mo) | Yes | Not named in the rollout |
| Pro | Yes | Not named in the rollout |
| Business Standard / Premium | Yes | Yes, eligible workspaces, macOS desktop app |
| Enterprise | Yes | Yes, macOS desktop app, **admin must enable first** |

OpenAI's note names "eligible ChatGPT Business, and Enterprise users globally" on the desktop app for macOS. Plus and Pro dots exist — dots went global on those plans on December 14 — but they are not part of this meeting rollout.

On Enterprise, dots became available by default on November 18 unless an admin opted out. To turn meeting follow-along on, an admin goes to **Workspace settings → Permissions & roles → Permissions → Use dots**.

## What a dot costs

Dots are not a separate subscription line on Plus. OpenAI's help center says your dot is included with Plus, that it temporarily raised the daily limit on how much work a dot can do, and that the limit may go down later. When a dot hits that daily cap you can still chat with it, but it can't start new tasks in other threads until the limit resets.

Two billing rules catch people out:

1. On Plus, tasks your dot starts in **ChatGPT Work or Codex** count toward your usage limits for those tools — the dot's own work doesn't, but delegated threads do.
2. On Enterprise, the dot itself is free through **January 13, 2027**. Billing for enabled dots starts **January 14, 2027**, and any separate ChatGPT Work or Codex thread the dot opens is billed at your normal rates even during the free window.

## The practical catches

- **macOS only, app only.** No Windows desktop app, no web, no mobile. If your meetings run on Windows or a conference room phone, the dot can't hear them.
- **No API.** Dots are a ChatGPT product; there is no "dots API" in the OpenAI API surface. Meeting notes live in ChatGPT Space and stay there.
- **Consent and retention are yours to manage.** OpenAI says everyone in the meeting has to give permission; what that means for recording laws and company policy is on you. On Business and Enterprise workspaces, content isn't used to train models by default.

![OpenAI's dots product image: a dot named Jojo revising a caption and show notes inside a ChatGPT chat](../../../assets/images/blog/openai-dots-meeting-notes-2.png)

*OpenAI's product art for dots (from the September launch page): a dot preparing captions, show notes and clip ideas, then revising them on request.*

## If you want meeting notes in your own pipeline

Since there is no API for dots, teams that need transcripts to land in a database, CRM or Slack still build it themselves: transcribe with whatever speech model your stack has, then send the transcript to a chat model and ask for structured notes.

That second step runs on any OpenAI-compatible endpoint, including Poixe AI's, where the whole model catalog is billed at 8.0 折 (20% off Anthropic's list prices). For a one-hour meeting — roughly 10k tokens in, 800 out — `claude-sonnet-5-6` costs about two cents at Poixe AI ($1.60/M in, $8.00/M out):

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-5-6","messages":[{"role":"user","content":"From this transcript, return JSON with {summary, decisions[], action_items[{owner, task, due}]}: <transcript>"}]}'
```

Poixe AI tops up from $5 and has no monthly plan, so the per-meeting cost stays visible instead of hiding inside a seat price.

## Sources

- OpenAI, ChatGPT release notes, December 22, 2026 ("Your dot can follow along in meetings"): https://help.openai.com/en/articles/6825453-chatgpt-release-notes
- OpenAI, Introducing dots (September 29, 2026; updated December 14, 2026): https://openai.com/index/introducing-dots/
- OpenAI, Bringing dots to more people in ChatGPT (December 2, 2026): https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/
- OpenAI Help Center, Getting started with your dot: https://help.openai.com/en/articles/20001530-getting-started-with-your-dot
- OpenAI Help Center, Pricing and billing for dots in ChatGPT Enterprise: https://help.openai.com/en/articles/20001641-pricing-and-billing-for-dots-in-chatgpt-enterprise
- Poixe AI, Claude Code setup: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
