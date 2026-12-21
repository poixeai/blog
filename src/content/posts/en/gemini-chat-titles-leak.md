---
title: "Gemini chat titles leak: anyone signed out could watch them live (2026)"
pubDatetime: 2026-12-21T09:22:00Z
modDatetime: 2026-12-21T09:22:00Z
description: "A security researcher got a live feed of other people's Gemini chat titles with no Google account, cookies or chat link. Google marked it fixed in November and paid $31,337. What leaked, what did not, and why the access check never ran."
tags: [gemini, security, privacy, bug-bounty, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-chat-titles-leak-cover.png"
---

![Gemini chat titles leak writeup cover card](../../../assets/images/blog/gemini-chat-titles-leak-cover.png)

*Cover card from Paul Koeck's writeup, published December 19, 2026. Source: paul.koeck.dev.*

On December 19, 2026, Vienna-based security researcher Paul Koeck published a writeup titled "How I Got a Live Feed of Everyone's Gemini Chat Titles." The title is literal: a browser with no Google account, no cookies and no OAuth token could subscribe to a stream that carried other people's Gemini chat titles — including titles for tasks that were still running.

Google marked the issue fixed on November 19, 2026, and its Vulnerability Reward Program confirmed a $31,337 reward on December 3. Here is what leaked, what didn't, and the one detail about the fix that most coverage skipped.

## How the feed worked

Gemini writes a short title for each conversation from your prompt, so you can tell what a chat is about without opening it. Some Gemini tasks take a while, and the web app gets a push when a task changes status through an internal change-streaming service called Punctual.

The browser subscribes with a "watch" that matches the beginning of each change's object path — a list of typed values. In Koeck's own traffic, the first part of that path was his own user ID. He was running routine IDOR checks on gemini.google.com at the time, so the question was: is that ID an access check, or just a filter?

He removed the filter. The watch still opened:

> The watch opened just fine. Then updates started coming in for chats that weren't mine.

The same subscription worked signed out. Four HTTP requests made up the proof of concept: open a Punctual session, open a WebChannel, register the watch, read the stream.

![Schematic of the Gemini web app to Punctual watch flow](../../../assets/images/blog/gemini-chat-titles-leak-2.png)

*The four-step watch flow and the decoded watch body: owner set to public, user scope unspecified. Screenshot from Koeck's writeup; the titles and IDs in his demo are synthetic. Source: paul.koeck.dev.*

## A filter, not a lock

Punctual does have an access check. When Koeck asked for objects marked private while signed out, he got the expected error: `[16] UNAUTHENTICATED`.

The problem sat upstream of that check. Gemini's per-user task notifications had their owner set to `is_public`. The user ID in the path narrowed which events matched — it did not make them private.

| What he asked for, signed out | Watch | What came back |
| --- | --- | --- |
| Private objects | Rejected | No stream |
| A topic with a typo in it | Accepted | Nothing |
| A made-up user ID | Accepted | Nothing |
| The affected Gemini feed | Accepted | Chat titles and IDs across accounts |

## What each event carried

| Field | What it is |
| --- | --- |
| Chat title | The title Gemini generated from the prompt, present even while the task was `in_progress` |
| Conversation ID, turn ID | Identifiers for the chat and the turn |
| Task status | Such as `in_progress` or `completed` |
| Timestamps | Including `changeTimeMicros`, plus Spanner commit and tailer timestamps |
| Version, direct/replay flags | Event metadata |
| First path value | A stable pseudonymous identifier that linked successive titles to the same account |

What it did **not** include: full prompts, Gemini's replies, or chat history. The feed could not open someone's conversation, and Koeck says he counted incoming events with a script rather than reading other people's titles.

Titles are still generated summaries of what a person asked. His illustration uses three invented titles tied to one pseudonymous ID — "Vienna to Zurich by Train," "Zurich Salary After Tax," "Notice Period in Austria" — a sequence that reads like a job change with no name attached.

## Timeline

| Date (2026) | What happened |
| --- | --- |
| Sep 7 | Koeck reports the leak to Google |
| Sep 10 | Google accepts the report and files a bug with the product team |
| Nov 19 | Google marks the issue fixed — 70 days after acceptance |
| Nov 28 | Signed-out retest: the watch is still accepted, but no conversation events arrive |
| Dec 3 | Google's Vulnerability Reward Program confirms $31,337 |
| Dec 12 | Koeck tells Google he plans to publish |
| Dec 19 | Writeup published |

The Hacker News thread (761 points and 188 comments as of December 21) spent most of its energy on the reward: several commenters called $31,337 low for a bug the writeup labels critical, while others pointed out that only titles leaked, with no name attached. The amount itself is leetspeak for "elite."

## The test that is easy to get wrong

Koeck does not know what Google changed internally. His most useful point for anyone running a notification service is about verifying the fix.

After November 19, the signed-out retest still opened the watch — it just delivered nothing. From a signed-out browser, "the update is not delivered to anyone" and "the update is only delivered to the owner" look exactly the same. To tell them apart you need a second browser signed in as the chat owner, watching the event arrive.

He put it plainly: "I went into this wondering who could open a Gemini chat. Next time, I'm checking who gets told it changed."

## What to take from it

- Generated metadata is prompt data. A chat title summarizes what the user typed and deserves the same protection as the prompt.
- A user ID in a subscription path is not an access control. The check belongs on the object's owner, and the default for per-user notifications should never be "public."
- If you call Gemini through an API, this bug lived in the Gemini web app's notification stream, not in the model endpoint. Calling Gemini models through a gateway such as [Poixe](https://poixe.com) (`https://api.poixe.com/v1`, OpenAI- and Anthropic-compatible) takes the API path — no browser subscription involved.

## Sources

- Paul Koeck, "How I Got a Live Feed of Everyone's Gemini Chat Titles," Dec 19, 2026 — https://paul.koeck.dev/writeups/gemini-chat-titles (primary source: quotes, schematic, control table, timeline, reward)
- Hacker News discussion, item 50980867, Dec 20, 2026 — https://news.ycombinator.com/item?id=50980867 (761 points / 188 comments, checked Dec 21, 2026)
- Cyber Security News, "Google Gemini Flaw Let Anyone See Other Users' Private Chat Titles Without Login" — https://cybersecuritynews.com/google-gemini-chat-titles-vulnerability (secondary coverage)
