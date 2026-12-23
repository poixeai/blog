---
title: "Claude Can Now Sign In to Websites for You: How Saved Logins Work"
pubDatetime: 2026-12-23T04:25:00Z
modDatetime: 2026-12-23T04:25:00Z
description: "Claude saved logins are in beta for Pro, Max, and Ultra in the US: passkey approval, Always allow, 90-day expiry, and 7-day sessions explained."
tags: [claude, anthropic, browser-automation, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/claude-saved-logins-cover.jpg"
---

![Claude asks to sign in with your saved login](../../../assets/images/blog/claude-saved-logins-cover.jpg)

Browser tasks used to stall at the password box. If a site needed a sign-in, Claude stopped and waited for you. This week Anthropic began rolling out **saved logins**: you save a site's username and password once, and Claude's browser can sign in on later visits.

The feature landed in Claude's changelog on Dec 18, and Claude's official X account announced the rollout on Dec 22 — 11,000+ likes and roughly 800,000 views at the time of writing. It's still tied to specific plans, platforms and one country, so here is what actually ships.

## Who gets it

Saved logins are in **beta** and rolling out gradually to **Pro, Max, and Ultra** subscribers **in the US**. It works in Claude on the web, the Mac app (macOS 15 or later), the iOS app, and Claude Duet — everywhere except Duet's Android app.

It runs in the cloud browser and in the built-in browser in Claude for Mac. It does **not** work in Claude for Android, Claude for Windows, or Claude in Chrome yet.

## What you can save

A username and password, one login per site. The password goes straight to the site's sign-in page, and password fields are hidden from Claude — though if a site displays the password on screen, Claude may see it. You can't view or export a saved password, and Anthropic is explicit that saved logins don't replace your password manager. Some sites can't be saved at all, including many banks and single sign-on providers; if a site isn't supported, the save option simply doesn't appear.

## Saving one, step by step

1. Ask Claude to do something that needs a sign-in.
2. When the sign-in card appears, open the form and type your details.
3. Tick "Save for next time" and select Continue.
4. Choose "Ask every time" or "Always allow".
5. Select "Save and sign in" or "Always allow and sign in".

If the site rejects the password, Claude may remove the login it just saved.

## Two modes, very different risk

| | Ask every time (default) | Always allow |
| --- | --- | --- |
| Signing in | You approve each sign-in with your passkey | Claude can sign in without asking |
| How it's stored | Encrypted and locked with your passkey | Encrypted with a key Anthropic holds |
| If you lose your passkey | You must enter the password again | Claude can keep using the stored login |
| Scheduled tasks | Requires your approval to sign in each time | You approve each task the first time |

![The two saved-login permission modes in Claude Help Center](../../../assets/images/blog/claude-saved-logins-2.png)

In both modes Anthropic can see the site and your username, and usernames are encrypted with a key Anthropic holds. All saved passwords are encrypted at rest and in transit with AES-256-GCM. "Ask every time" adds a second lock on the password that only your passkey unlocks — Anthropic doesn't hold that key. That's the mode to keep for anything you care about.

## The numbers worth remembering

- **90 days** — a saved password expires 90 days after it was last saved, regardless of mode. The site and username stay in your list until you remove them, and you'll need to re-enter the password after expiry.
- **7 days** — the cloud browser can stay signed in to a site for up to seven days after it was last used in Claude chats and Cowork. Claude Duet can stay signed in longer, and the built-in Mac browser can stay signed in for future sessions on that computer.
- **~45 days** — an "Always allow" login on a scheduled task asks again if you edit the task or the login, log out of all devices, or haven't used Claude for about 45 days.
- **~3 weeks** — removed, replaced or expired passwords can linger in encrypted backups for about three weeks.

Two habits follow from this. First, deleting a chat only clears that chat's cloud browser; it doesn't sign Claude out elsewhere and it doesn't remove the saved login. Sign out explicitly or remove the login from **Settings > Capabilities > Saved logins**. Second, while traveling outside the US you can't see or manage saved logins — but scheduled tasks you already approved keep signing in.

## Should you turn on "Always allow"?

With "Always allow", Claude can sign in and act on your behalf on that site without confirming first, and on a scheduled task it can do so while you're away. That's the whole point for recurring jobs, and also the reason to keep it off bank, email and health accounts. Anthropic asks you to confirm by signing in to Claude again before enabling it, emails you when a login is set to Always allow or removed, and recommends 1Password or Apple Passwords for passkeys (a Google passkey only works in Chrome).

If you get an email about activity you don't recognize: Settings > Account > "Log out of all devices", remove the login, then change the password on that site.

## If you build on the API instead

Saved logins belong to Claude's consumer apps, not the API. If you're wiring Claude into your own browser or paperwork workflow, the model side is the easy half: at [Poixe](https://poixe.com) one OpenAI-compatible key at `https://api.poixe.com/v1` reaches Claude plus the rest of the catalog — 188 models on Dec 23, most priced at 80% of list (some at 60%), top-ups from $5. Endpoints are in the [docs](https://docs.poixe.com), prices on the [pricing page](https://poixe.com/pricing).

## Sources

- Official: [Save logins so Claude can sign in for you — Claude Help Center](https://support.claude.com/en/articles/19073289-save-logins-so-claude-can-sign-in-for-you) (updated Dec 22, 2026)
- Official: [Saved logins for Claude's browser tasks — Claude changelog](https://claude.com/changelog/saved-logins-for-browser-tasks) (Dec 18, 2026)
- Official: [Claude on X, Dec 22, 2026](https://x.com/claudeai/status/2135407515081064800)
- Official: [Poixe API model list](https://api.poixe.com/v1/models) and `backend.poixe.com/api/tool/price_v2` snapshot, queried Dec 23, 2026
