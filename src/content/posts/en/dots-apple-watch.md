---
title: "ChatGPT Apple Watch app: your dot on your wrist, watchOS 26 and what it can't do (December 2026)"
pubDatetime: 2026-12-18T14:05:00Z
modDatetime: 2026-12-18T14:05:00Z
description: "OpenAI rolled out its first Apple Watch app on December 18, but it only talks to dots. What the app does, who can sign in, the watchOS 26 requirement and the features it lacks."
tags: [openai, dots, apple-watch, chatgpt]
draft: false
ogImage: "../../../assets/images/blog/dots-apple-watch-cover.jpg"
---

![OpenAI's dots illustration from the December 2 announcement](../../../assets/images/blog/dots-apple-watch-cover.jpg)

*OpenAI's official artwork for dots, the proactive assistant that now has its own Apple Watch app. Source: openai.com/index/bringing-dots-to-more-people-in-chatgpt/ (December 2, 2026).*

OpenAI started rolling out a **ChatGPT app for Apple Watch** on December 18, 2026 — but it is not a tiny ChatGPT on your wrist. Regular ChatGPT conversations aren't available there at all. The watch app exists for one thing: your **dot**, the always-on ChatGPT agent that OpenAI brought to Plus worldwide on December 2. Here's what it does, who can sign in, and where you'll hit a wall.

## What the watch app actually does

According to [OpenAI's support page](https://help.openai.com/en/articles/20001746-using-your-dot-on-apple-watch) for the app, there are three actions:

- **Read messages** your dot has sent.
- **Reply** by typing or dictating a message.
- **Start an in-app voice call** with your dot.

On supported watch faces you can add *complications* (the small shortcuts around the clock) that open a chat with your dot, start dictation, or launch a voice call directly. Adding one is the standard watchOS dance: touch and hold the watch face, tap **Edit**, swipe to the complications screen, pick a slot and choose a ChatGPT shortcut. If your watch face has no complications screen, pick a different face.

Two details from the FAQ worth knowing before you try:

- Your dot's **phone number is for text messages only** — voice calls happen inside the app and use your internet connection.
- You **don't need a cellular plan**. Once you've signed in, the watch works over Wi-Fi (or cellular) without your iPhone nearby. Notifications still mirror your iPhone though, so the paired phone has to be online — if the iPhone is locked or asleep and the watch is unlocked, notifications land on the watch.

## Who can use it (and who can't)

The eligibility list is short and strict:

| Requirement | Detail |
|---|---|
| Age | 18 or older |
| Plan | ChatGPT Plus, Pro, or Business with dots access, in a supported region |
| Hardware | Apple Watch with **watchOS 26 or later**, paired iPhone with the latest ChatGPT app |
| Account | An active dot already set up |

The watch app comes with ChatGPT for iPhone, so it can appear on your watch even if your account isn't eligible. At launch it does **not** support ChatGPT Enterprise, Edu, or Healthcare workspaces — or any workspace that requires single sign-on. It also can't sign in if **Advanced Account Security** is switched on; standard multi-factor authentication is fine.

That Enterprise gap is a change from the dot's own rollout: OpenAI's [dot getting-started guide](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot) now says dots are generally available to eligible Enterprise, Edu and Healthcare workspaces, but the watch app leaves them out for now.

## Setting it up

1. In the **Watch** app on your iPhone, go to **My Watch → Apps**, find ChatGPT under Available Apps and tap **Install**.
2. Open ChatGPT on the iPhone and approve the sign-in request.
3. If prompted on the watch, pick the workspace where your dot lives.
4. If the watch asks you to set up a dot, finish it on the iPhone first (the **Dot** tab, or **Dots** in the sidebar), then tap **Retry** on the watch.

To switch workspaces later, touch and hold the app's home screen on the watch, sign out, then sign in and pick another workspace. You stay signed in on the iPhone.

![Apple Watch Ultra on a display stand showing a weather dashboard](../../../assets/images/blog/dots-apple-watch-2.jpg)

*An Apple Watch Ultra (Wikimedia Commons, CC BY-SA 4.0, photo by Pangalau). This is a hardware photo, not the ChatGPT watch app — OpenAI hasn't published app screenshots outside its help pages.*

## What a dot is, for anyone who missed December 2

A [dot](https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/) is a proactive assistant inside ChatGPT that keeps working between conversations: give it a goal, and it can research, create and follow through using its own computer and the apps you connect. It starts with ChatGPT memory, has its own saved memories you can delete, and can be paused at any time.

OpenAI's December 2 announcement brought dots to Plus worldwide (plus the EEA, UK and Switzerland), Pro, Business Standard and Business Premium, and turned them on by default on Enterprise. You can reach a dot in ChatGPT or Slack, call it from ChatGPT or through Apple CarPlay, and — for eligible Pro users — text it over iMessage or RCS. An email address for your dot is "coming soon."

Pricing-wise, dots are included with Plus. OpenAI says it has *temporarily* raised the daily limit on how much work a dot can do and that the limit may go down later; once you hit it, you can still chat with the dot but it can't start new tasks. Work the dot itself does doesn't draw down your shared ChatGPT/Codex allowance, but anything it hands off to ChatGPT Work or Codex does. On Enterprise, dots are free through January 13, 2027, and billing starts January 14, 2027.

## The takeaway

The Apple Watch app is best read as a sign of where OpenAI is pushing dots: a persistent agent you reach from wherever you are — chat, Slack, CarPlay, iMessage, and now your wrist. It is not a way to use ChatGPT on the watch. If you're on a free plan, or on an Enterprise workspace with SSO, you're out of luck for now.

## Sources

- OpenAI Help Center, [Using your dot on Apple Watch](https://help.openai.com/en/articles/20001746-using-your-dot-on-apple-watch) (updated 2026-12-18)
- OpenAI Help Center, [Getting started with your dot](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot) (updated 2026-12-18)
- OpenAI Help Center, [Understanding ChatGPT and Codex shared usage limits](https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-shared-usage-limits) (updated 2026-12-18)
- OpenAI, [Bringing dots to more people in ChatGPT](https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/) (December 2, 2026)
- ChatGPT release notes, [help.openai.com](https://help.openai.com/en/articles/6825453-chatgpt-release-notes) (watch app entry dated December 17, 2026)
- Apple Watch Ultra photo: Wikimedia Commons, "Apple Watch Ultra 2.jpg", CC BY-SA 4.0, Pangalau
