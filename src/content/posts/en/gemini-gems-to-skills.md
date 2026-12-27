---
title: "Gemini Gems are now Skills: migration timeline, how to recreate a Gem, and the SKILL.md format (December 2026)"
pubDatetime: 2026-12-27T12:15:00Z
modDatetime: 2026-12-27T12:15:00Z
description: "Google retired Gemini Gems on 17 December 2026 and replaced them with Skills. The full timeline, whether your Gems survived, how to rebuild one by hand, and the folder-plus-SKILL.md format that is now shared with Claude Code and Codex CLI."
tags: [gemini, google, skills, product-update]
draft: false
ogImage: "../../../assets/images/blog/gemini-gems-to-skills-cover.png"
---

![Google Gemini Apps Help: About the transition from Gems to skills](../../../assets/images/blog/gemini-gems-to-skills-cover.png)

*Google's Gemini Apps Help page on the Gems-to-skills transition, captured 2026-12-27.*

Gems are gone. For personal Google accounts aged 18 and over, Gems went read-only on **17 November 2026** and were **removed from Gemini Apps on 17 December 2026** — ten days ago. If you had a Gem saved, Google says it was converted to a **Skill** automatically. But the more interesting part isn't the rename: a Skill is a folder with a `SKILL.md` inside, which is the same layout used by Claude Code, Codex CLI and a growing list of agent tools. Google's help centre now answers "Can I bring skills I made in other platforms to use in chat?" with a flat yes.

## The timeline, from Google's own page

| Date | What happens |
|---|---|
| November 2026 | Personal Google accounts (18+) start transitioning from Gems to skills |
| 17 November 2026 | Gems become read-only: still visible, but you can't use, edit or create them |
| 17 December 2026 | Gems removed from Gemini Apps; Gems and their files no longer accessible |
| March 2027 | Workspace business, enterprise and non-profit accounts |
| June 2027 | Workspace education accounts |
| Not dated yet | Personal accounts under 18 ("at a later date") |

The same note says Opal (Google's mini-app experiment) and Gems by Google Labs go away "at the same time in November". The Verge and 9to5Google both reported the November read-only step on the day; Wired covered the Skills rollout on 26 December.

## What a Skill actually is

Google defines skills as reusable custom instructions: a name, a description, and a block of instructions, optionally with files attached. Three things changed versus Gems:

- **Callable anywhere.** Type `/` (Google says `@` is coming) plus the skill name in any Gemini chat, instead of opening a separate Gems manager.
- **Automatic invocation.** Gemini can decide a skill is relevant and load it for you, e.g. an "ideas generator" skill while brainstorming.
- **Stackable.** Several skills can be combined in one chat, and one skill can reference others.

Skills are available to anyone over 18 on a personal Google account, paid or free, in the Gemini mobile app, the Mac app and `gemini.google.com`. If Keep Activity is off, skills still work, but Connected Apps don't — so no Calendar or Drive access in that state.

Not everything carried over. The FAQ lists features that **do not** work with skills yet: Create video, Create music, Canvas, Deep research and Guided learning, and says most default tools that existed in Gems are currently missing. Connected Apps do work.

## How to recreate a Gem as a Skill by hand

Google converted Gems automatically, but doing it yourself is the only way to check the result. The official steps have a wrinkle — knowledge files have to travel through a zip:

1. Open the Gem in `gemini.google.com`, click edit, and download every file under "Knowledge".
2. Make a folder named after the skill, **all lowercase with hyphens** (like `sample-skill-name`), and put the files inside.
3. Create the skill: side menu → Customize → Skills → Create → Create manually, then copy the name, description and instructions out of the old Gem.
4. For files: on the Skills page, open the skill's **More options → Download**. You get a `.zip` containing a `SKILL.md`. Move that file into your folder, then use **More options → Replace skill** and upload the folder — the folder name must match the skill name.

If you skip step 4 and just upload files individually, that works too (the upload dialog takes images, files, or Google Drive, Google Photos and Notebooks sources).

## The upload rules, which read like a spec

![Gemini Apps Help: Create & manage skills for Gemini Apps](../../../assets/images/blog/gemini-gems-to-skills-2.png)

*The current Create & manage skills page, captured 2026-12-27. It is where the SKILL.md naming and size rules live.*

| Rule | Value |
|---|---|
| Required file | `SKILL.md` in the root folder |
| Skill name | lowercase, hyphen-separated (`my-new-skill`) |
| Accepted uploads | a `SKILL.md`, a folder, or a `.zip` whose main folder contains `SKILL.md` |
| Total size | 100 MB across all files in one skill |
| Number of skills | as many as you like, but **100 active** at a time; disable one to enable another |
| Scripts | can't make requests to external websites |
| Not supported | `.ts`, `.tsx`, `.jsx`, `.cs`, `.kt`, `.php`, `.r`, `.rb`, `.scala`, `.swift`, `.sql`, legacy `.doc/.xls/.ppt`, audio, video, archives |
| Gotcha | hidden binary files such as `.DS_Store` or `.pyc` can make an upload fail |

During the automatic migration the same 100 MB rule applied: if a Gem was bigger, Google "automatically remove[s] the largest files first until it's under the limit". Files of unsupported types — GitHub files, audio, video, legacy Office formats, archives — were not carried over at all, which is why the help page tells you to compare the old Gem and the new skill side by side and re-download what is missing.

## Two details where the help centre is ahead of the news coverage

Wired's 26 December piece says you currently can't share Skills with other people and can't add files from Google Drive or Gemini Notebook. The help centre pages (captured 27 December) already document both:

- **Share skill** — creates a copy in Google Drive and shares it; access levels are Viewer (use it) and Editor (edit instructions and files, re-share). Only in the web app, and skills with a Notebook attached can't be shared yet.
- **Drive / Photos / Notebooks** — listed as upload sources when adding files to a skill.

The transition FAQ still hedges ("in the coming weeks, skills will have the features you loved in Gems"), so expect the rollout to be uneven between accounts. If the Share button is missing for you, that is a rollout gap, not a missing feature.

## If you want the same instructions through the API

A skill lives inside the Gemini app; there is no documented "call this skill" endpoint. But the artifact is plain text — the `SKILL.md` you download is the same instructions block you would paste into a `system` message, which makes it portable to any Gemini endpoint. On Poixe AI, `GET https://api.poixe.com/v1/models` listed 188 model IDs on 2026-12-27, with Gemini models reachable either OpenAI-compatibly at `https://api.poixe.com/v1/chat/completions` or natively at `https://api.poixe.com/v1beta/models/<id>:generateContent` with `x-goog-api-key`. Poixe bills at 20% off list prices, so a skill that burns 5,000 instruction tokens per call costs the same per token as any other prompt — and Gemini's implicit caching (4,096-token floor) is the thing to check before assuming instruction tokens are free every turn; we measured that [here](/blog/en/gemini-prompt-caching-poixe/).

## Sources

- Gemini Apps Help, "About the transition from Gems to skills": https://support.google.com/gemini/answer/18560919 (captured 2026-12-27)
- Gemini Apps Help, "Create & manage skills for Gemini Apps": https://support.google.com/gemini/answer/17094296 (captured 2026-12-27)
- Gemini Apps Help, "Write effective skills for Gemini Apps": https://support.google.com/gemini/answer/17102773
- Wired, "Google Gemini AI Gems Are Becoming Skills—and They're Free for Everyone to Use", 26 December 2026: https://www.wired.com/story/google-gemini-ai-gems-are-becoming-skills-and-theyre-free-for-everyone-to-use/
- 9to5Google, "Google details Gems to skills migration, including free access", 30 September 2026: https://9to5google.com/2026/09/30/gemini-skills-free/
- The Verge, "Gemini Gems are retiring today": https://www.theverge.com/ai-artificial-intelligence/1035202/gemini-gems-are-retiring-today
- Poixe AI models list and pricing: https://api.poixe.com/v1/models (queried 2026-12-27), https://poixe.com/pricing
