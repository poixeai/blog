---
title: "Can Claude Code clone a website or remake a game? The refusal rule, false positives, and how to switch models (December 2026)"
pubDatetime: 2026-12-21T17:10:00Z
modDatetime: 2026-12-21T17:10:00Z
description: "Claude Code's game-recreation rule: what Anthropic confirmed (two sentences on Opus 5.5, revised Nov 5 in 2.1.317), what happens when you name an existing game as a reference, the December 21 reports of wider refusals, and the exact env vars for switching models through an API relay."
tags: [claude-code, anthropic, refusal, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-website-clone-refusal-cover.png"
---

![GitHub issue 106167 in anthropics/claude-code, titled Server-delivered "games" instruction blocks professional development work](../../../assets/images/blog/claude-code-website-clone-refusal-cover.png)

*GitHub issue #106167 in `anthropics/claude-code` (filed 2026-10-30): a developer says a server-delivered "games" instruction stopped commissioned board-wargame module work. Screenshot 2026-12-21.*

Search "claude code website clone" or "claude code game remake" and you get two conflicting stories: tutorials that still promise a one-prompt clone, and developers saying Claude Code suddenly refuses. Both are partly right. Since late October, Claude Code has carried an instruction that discourages recreating specific existing games, and in December developers reported that similar refusals spread to 3D models, animations and website clones.

Here is what Anthropic actually confirmed, what is only a report, and how to keep working if your request gets caught in the middle.

## What Anthropic confirmed

On **October 30, 2026**, Anthropic technical staff member **Addy Osmani** confirmed that **two sentences** were added to Claude Code's prompt on **Opus 5.5** to steer it away from recreating someone else's specific game. He tied the change to the company's existing intellectual-property policy and said **original games, genre games, and projects built from your own designs and assets** should keep working.

The details circulating beyond that statement are third-party:

- An X user going by Chasm said the rule appeared around **October 27**, sits under the identifier `tengu_heron_brook`, applies even if the game is renamed or called original, and has no toggle.
- The public wording supposedly tells the model to build original games and not recreate a specific existing one "even if it is renamed or called original". Anthropic has not published a policy page with that text, has not defined what counts as a "recreation", and has no published exemption process.

## A short timeline

| Date | What happened | Status |
|---|---|---|
| Oct 27 | Rule reportedly pushed to Claude Code | Reported (Chasm) |
| Oct 30 | Anthropic confirms two-sentence prompt change on Opus 5.5 | Confirmed (Osmani) |
| Oct 30 | GitHub issue #106167 filed about blocked commissioned board-game work | Public issue, Anthropic did not answer there |
| Nov 2 | Developer says switching Opus 5.5 → Opus 4.8 let him continue a blocked workflow | Reported (Tom's Hardware) |
| Nov 5 | Rule revised in Claude Code 2.1.317: naming a game to describe mechanics is allowed; copying is not | Confirmed (Osmani) |
| Dec 21 | Developers report refusals extending to 3D models, animations, website clones, plus a hidden instruction not to quote the restriction | Reported (two X posts, curated by The Independent AI) — not confirmed |

The last row matters because it is the only part that touches **website cloning**. Nothing in Anthropic's statements names websites; treat the expansion as an unconfirmed report, not policy.

## What still works, and what trips the rule

- **Allowed per Anthropic:** original games, a game in a genre, projects using your own assets and designs.
- **Still restricted:** a faithful rebuild of a named title. Renaming it does not help.
- **Allowed since 2.1.317:** referencing a game to explain mechanics ("like the shooting in X") while building something original. Osmani said the earlier version was blocking legitimate projects, and the model should now offer something similar instead of refusing.
- **Grey zone:** commissioned or port work where the client supplied materials. The board-wargame developer said clients proved ownership and the code was new, but the work was **not publisher-licensed** — which is why Anthropic's rule can read it as a request to reproduce someone else's game.

One odd detail from issue #106167: work continued after the rule arrived, and refusals started only after the developer asked Claude whether the rule applied. Clearing the session did not fix it. The cause was never verified; it does show that server-delivered instructions can spread through project context.

## Why a "hidden" rule changes without an update

This restriction is a **server-delivered prompt addition**, not a client feature. No client changelog entry is required for what your model is told. If your pipeline depends on a specific type of generation, a behavior shift can land overnight. The practical defense is not a clever prompt: keep a second model tested and a two-minute switch path.

## How to switch models in Claude Code

If a request is refused on Opus 5.5, the reported workaround is to move to another Claude model. Through an API relay, that is two environment variables and a model flag.

Set these in the shell or in the `env` block of `~/.claude/settings.json`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-opus-4-8
```

Note the base URL has **no `/v1`** — Anthropic Messages requests go to `https://api.poixe.com/v1/messages`, and Claude Code appends the path itself. Use `ANTHROPIC_AUTH_TOKEN` (sent as a Bearer header) or `ANTHROPIC_API_KEY` (sent as `x-api-key`); mixing them up produces a 401. Model IDs on [Poixe AI](https://poixe.com/pricing) include `claude-opus-5-5`, `claude-opus-4-8`, `claude-sonnet-5-5` and `claude-haiku-5-5` among 186 models on one key, with official list prices at 20% off and a $5 minimum top-up (checked 2026-12-21).

Two honest caveats:

- **Model-hopping is a report, not a guarantee.** Tom's Hardware documented one developer continuing on Opus 4.8. It does not prove every blocked prompt passes there.
- **Anthropic does not support non-Claude models through a gateway.** The Claude Code gateway docs say so directly. If you need a model with no such rule, that is a different tool and your own compliance call, not a supported Claude Code configuration.

## If you think the refusal is wrong

1. **Record the exact wording, the model and the date.** Anthropic's statements have shifted once already (the 2.1.317 revision) and may shift again.
2. **Read the scope literally.** Your own designs, assets and original games should be fine; rename tricks are not.
3. **Report it.** Osmani invited examples of work that belongs to the user. The board-game developer also asked for a documented change log and a review route — neither exists yet.
4. **Keep a fallback tested.** A second model, or a second tool, you can switch to in one command.

**Bottom line:** Claude Code does not ban game development, and Anthropic has not confirmed a website-clone ban. It does refuse faithful recreations of named games, server-side and without a toggle. Plan for this behavior to change without a release note, and keep a fallback model one flag away.

## Sources

- Game Developer, "Anthropic tells Claude to stop remaking video games": https://www.gamedeveloper.com/programming/anthropic-appears-to-have-ordered-ai-tool-claude-to-stop-remaking-video-games
- WindowsForum summary with the 2.1.317 revision and Tom's Hardware citations (2026-10-31, updated 11-02/11-05): https://windowsforum.com/news/anthropic-confirms-claude-code-game-recreation-restriction-developers-report-false-positives.450360/
- GitHub issue #106167, anthropics/claude-code (2026-10-30): https://github.com/anthropics/claude-code/issues/106167
- The Independent AI, "Anthropic quietly expands Claude copyright refusal rules" (2026-12-21, curated from two X posts): https://theindependentai.com/news/2026-12-21/anthropic-quietly-expands-claude-copyright-refusal
- Superpower Daily, "Anthropic tells Claude Code to avoid game remakes" (2026-10-31): https://superpowerdaily.com/posts/anthropic-tells-claude-code-to-avoid-game-remakes-while-keeping-original-games-allowed
- Claude Code docs, "Connect Claude Code to an LLM gateway" (base URL and credential variables): https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code docs, "Other LLM gateways" (does not support non-Claude models): https://code.claude.com/docs/en/llm-gateway
- Poixe docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
