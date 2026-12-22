---
title: "How to import your ChatGPT and Claude chat history into Gemini: 5 GB ZIP, 5 uploads a day, and what never comes over (December 2026)"
pubDatetime: 2026-12-22T01:10:00Z
modDatetime: 2026-12-22T01:10:00Z
description: "Gemini now imports memories and full chat history from ChatGPT and Claude: export a ZIP (up to 5 GB, 5 files a day), upload it in Settings > Import memory to Gemini, and wait up to a day. Here is the exact click path for both providers, who cannot use it (EEA, UK, Switzerland, work accounts, under 18), and what does not transfer: images, generated files and project files."
tags: [gemini, chatgpt, claude, import, how-to]
draft: false
ogImage: "../../../assets/images/blog/gemini-import-chatgpt-history-cover.png"
---

![Google's official Gemini graphic for the Import memory to Gemini feature](../../../assets/images/blog/gemini-import-chatgpt-history-cover.png)

*Google's official graphic for the "Import memory to Gemini" feature.*

Google's Gemini account re-promoted its **import from other AI apps** tool on **21 December 2026**, and the "moving to Gemini?" post did numbers because it answers a real question: can I bring my ChatGPT or Claude history over? Yes — memory comes over as a pasted summary, chat history comes over as a **`.zip` export, up to 5 GB per file and up to 5 files per day**. The original blog post is dated 19 November 2026; the support page is the source of truth for the current limits.

## What actually transfers

| Data | How it moves | Limit |
|---|---|---|
| Memory / preferences | Gemini gives you a prompt → paste into ChatGPT or Claude → paste the reply back → **Add memory** | One text block, saved as a new chat thread |
| Full chat history | Export `.zip` from the other app → upload under Import chats | 5 GB per `.zip`, 5 uploads per day |
| Images, generated files | Not imported | Text of the chats only |
| Projects and attachments | Not imported | You can upload files into Gemini separately |

Processing can take **up to a day**, depending on the platform you export from. If an import is interrupted, Google notifies you and some chats may arrive partially — delete that import entry and run it again. Re-uploading a `.zip` adds new conversations and overwrites previously imported ones with the same content.

## Step 1: import memory (takes two minutes)

1. Open [gemini.google.com](https://gemini.google.com/) → **Settings** (bottom) → **Import memory to Gemini**.
2. Copy the prompt Gemini gives you.
3. Paste it into your other AI app and send it.
4. Copy the summary it returns, paste it into Gemini's text box, click **Add memory**.

Memory is the cheap part and usually the one that changes answers most, because it carries your tone preferences and standing instructions rather than old threads.

## Step 2: export and upload chat history

**From ChatGPT:** bottom-left username → **Settings** → **Data controls** → next to "Export data" click **Export** → **Confirm Export**. ChatGPT emails or texts you when the file is ready; the link expires after **24 hours**.

**From Claude:** bottom-left username → **Settings** → **Privacy** → **Export data** → pick a date range → **Export**. You get a link to a JSON file; open it, find the `export_url` under "conversations", and download the zip. Claude exports are **not available in the mobile app** — use the web or Claude Desktop.

![The Gemini "Transfer your history to Gemini" page at gemini.google/import-memory](../../../assets/images/blog/gemini-import-chatgpt-history-2.png)

*The Gemini "Transfer your history to Gemini" landing page (gemini.google/import-memory), captured 22 December 2026.*

Then, back in Gemini: **Settings** → **Import memory to Gemini** → under **Import chats** click **Add** → choose the `.zip`. Imported chats show up under Chats with a small imported icon, can be searched like any other chat, and can be deleted one by one.

## Who cannot use it

- Personal Google Account only — work, school and supervised accounts are blocked, and if your ChatGPT or Claude access is through an organization you may not be allowed to export from it either.
- 18 or older, and you need a personal plan on the platform you are leaving.
- **Not available in the EEA, Switzerland, or the United Kingdom**, and not in Gemini in Google Messages, Gemini in Chrome, or Gemini on Android XR. Use gemini.google.com or the Gemini app.
- Claude exports in the mobile app aren't offered; use web/Desktop.

## The part people skip: where the imported data goes

Google's support page is explicit: imported and continued chats are **saved in your Activity**, and that data "is used to improve our services (including training generative AI models)". If you are importing years of chats from another provider, check your Gemini Apps Activity settings first, or delete the import after you have pulled out what you need. Deleting an import entry removes every chat that came from that `.zip`.

## A quick note if you actually need the API

None of this moves API access or billing: chat history import is a consumer-app feature inside gemini.google.com, and it has nothing to do with Gemini API keys. If what you want is the Gemini models via an API, Gemini is available on Poixe AI (`https://api.poixe.com/v1beta/models/<id>:generateContent` with `x-goog-api-key`, or the OpenAI-compatible `https://api.poixe.com/v1/chat/completions`), billed at official price ×0.8 — the same gateway also fronts Claude and GPT models with one key. See [Poixe's model list](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing).

One more caveat that catches people mid-migration: the tool imports *text* of chats, so if your old conversations leaned on images you uploaded or files the model generated, those references will be empty in Gemini. Export anything you actually need to keep before you delete the old account.

## Sources

- [Google Support: Import from other AI platforms to Gemini Apps](https://support.google.com/gemini/answer/16868299?hl=en)
- [Gemini: Import your AI chat history & memories](https://gemini.google/import-memory/) (FAQ: 5 GB `.zip`, project files and generated images not included)
- [blog.google: Transfer your history from other AI apps into Gemini (19 Nov 2026)](https://blog.google/innovation-and-ai/products/gemini-app/switch-ai-assistants-transfer-history)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) (queried 22 December 2026) and [Poixe pricing](https://poixe.com/pricing)
