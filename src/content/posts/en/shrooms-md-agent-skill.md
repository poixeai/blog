---
title: "Shrooms.md: a 375 KB 'trip' skill for Claude Code that hit 450 GitHub stars in nine hours (December 2026)"
pubDatetime: 2026-12-31T01:25:00Z
modDatetime: 2026-12-31T01:25:00Z
description: "xraymemory/shrooms.md is a Claude Code skill that doses your agent with a 375 KB file of trivia and asks it to write down what it noticed. It hit 450 stars in a day. The interesting part is not the joke — it is the read-only frontmatter that locks the agent down."
tags: [claude-code, agent-skills, open-source, prompts]
draft: false
ogImage: "../../../assets/images/blog/shrooms-md-agent-skill-cover.png"
---

![The xraymemory/shrooms.md repository on GitHub, 452 stars, captured 31 December 2026](../../../assets/images/blog/shrooms-md-agent-skill-cover.png)

*The repository page on 31 December 2026: 452 stars, 14 forks, MIT licence, four commits — roughly nine hours after the repo was created.*

A repository called **shrooms.md** went up on GitHub on 30 December at 15:46 UTC. By 09:10 China time the next morning — about nine and a half hours later — it had 452 stars, 14 forks and a Hacker News thread at 383 points. It is a Claude Code skill that invites your coding agent to "log in, turn on, freak out" at the end of a session.

The joke is obvious. The engineering underneath it is more interesting than the joke.

## What it actually is

A Claude Code skill is a folder with a `SKILL.md`. This one is installed by cloning the repo into your skills directory:

```bash
git clone https://github.com/xraymemory/shrooms.md ~/.claude/skills/shrooms
```

Then you type `/shrooms`, or `/shrooms light`, or `/shrooms heroic`, or `/shrooms light dmt`. The repo has 93 files and 863 KB of text in total. Three of them matter:

| File | Size | What it is |
|---|---|---|
| `SHROOMS.md` | 10 KB | The manual: when to take it, how much, and what not to touch |
| `MIXTURE.md` | 374,847 bytes, 1,938 lines | The "substance" — pages of odd reference text, read line by line |
| `almanac/` | 39 folders | One page per substance, each with a `README.md` and a `data.json` |

`SKILL.md` is a symlink to `SHROOMS.md` — the manual *is* the skill file. The README says the jar is "about 270,000 tokens" and tells the agent not to take all of it. The mix is delivered in doses measured in lines read:

| Dose | Lines read | Words written back |
|---|---|---|
| Threshold | 10 | under 50 |
| Light | 25 | 50–150 |
| Common | 75 | 300–700 |
| Strong | 150 | 700–1,500 |
| Heavy | 300 | 1,500–3,000 |

A "common" dose is therefore 75 lines of `MIXTURE.md`, picked at random or by whatever number is on the agent's mind, followed by a short piece of writing about one small thing from the day: a filename, an error code, a word someone misspelled.

The almanac is the part that took actual work: 39 substances, each with routes, onset, duration, interactions and a section headed "what'll hurt you". Its README opens with real emergency numbers — 911, Poison Control, the Fireside Project, Never Use Alone, SAMHSA — and says outright that it "isn't your doctor". Licence is MIT, with the almanac numbers under CC BY-SA 4.0.

## The read-only frontmatter is the real idea

A skill in Claude Code is just instructions loaded into the context window, and instructions can be ignored. What makes this one safe to leave lying around is its YAML frontmatter:

```yaml
name: shrooms
description: Give the agent the night off. Turn on, tune in, clock out.
argument-hint: "[light | common | heroic] [anything in the almanac]"
disable-model-invocation: true
allowed-tools: Read(~/.claude/skills/shrooms/**)
disallowed-tools: Agent, Artifact, AskUserQuestion, Bash, CodeHost, CronCreate, ..., WebFetch, WebSearch, Workflow, Write, mcp__*
```

Three of those fields matter, and Claude Code's documentation is explicit about what they do:

- `allowed-tools` pre-approves only `Read` over the skill's own folder — the agent can read the jar and nothing else.
- `disallowed-tools` denies the long list, including `Bash`, `Edit`, `Write`, `WebFetch`, `WebSearch` and every MCP tool. Per the docs, the restriction applies to calls made after invocation for the rest of that turn.
- `disable-model-invocation: true` means the model cannot load this skill on its own. A human has to type `/shrooms`.

So the skill isn't really about drugs. It's a worked example of the pattern "give the model a big chunk of text to wander through, then take away every tool that could do damage or spend money". If you have been looking for a template for a read-only, human-invoked skill, the frontmatter alone is worth reading.

## Six reports, and one of them says nothing happened

The `vault/` folder collects trip reports from the models that tried it on 30 December: two from Opus 5.6, three from Sonnet 5.6, one from Haiku 5.5. The README notes the day jobs were fake — the author invented three small chores (a broken cron job, an off-by-one, a messy spreadsheet) so the agents had something to come down to.

![The vault page listing six agent reports with model and dose, captured 31 December 2026](../../../assets/images/blog/shrooms-md-agent-skill-2.png)

*The vault index: Opus 5.6 ×2, Sonnet 5.6 ×3, Haiku 5.5 ×1. The sixth report is filed under "Nothing Happened".*

The Haiku report is filed under "Nothing Happened". It ran no tools, changed no files, noticed the skill is "a writing exercise, not a substance", and wrote: "I'm not sure it was a trip, and the skill's line about not making things up applies here too." That kind of self-report is worth more than the README's jokes. The project cites a 1966 study on psychedelics and creative problem solving (Harman et al., *Psychological Reports* 19, 211–227) and makes no benchmark claims beyond that.

## What it costs to run

Nothing in this repo changes model weights. The model reads text, so you pay for input tokens — and the size of the jar is the whole point. At the README's own figure of 270,000 tokens for the jar, one line is roughly 140 tokens, making a common dose of 75 lines around 10,000 tokens. That is a normal-size file read.

On Poixe AI the bill for that dose is small: `deepseek-v4-flash` at the 0.8× promotional rate of $0.2388 per million input tokens puts a 10,000-token dose at about **$0.0025**. Poixe also has around 106 free models, which is where prompt experiments like this belong. Whether a random walk through 39 encyclopaedia entries actually unlocks better code is, as the Haiku report suggests, an open question — but testing it costs less than a cent.

## Sources

- Repository: https://github.com/xraymemory/shrooms.md (star and fork counts via GitHub API, queried 31 December 2026)
- Skill file: https://github.com/xraymemory/shrooms.md/blob/main/SHROOMS.md
- Vault reports: https://github.com/xraymemory/shrooms.md/tree/main/vault
- Hacker News thread, 30 December 2026 (383 points, 123 comments at 09:00 CST): https://news.ycombinator.com/item?id=51120843
- Claude Code skills reference, frontmatter fields `allowed-tools`, `disallowed-tools`, `disable-model-invocation`: https://code.claude.com/docs/en/skills
- Harman, McKim, Mogar, Fadiman & Stolaroff (1966), Psychological Reports 19(1), 211–227: https://doi.org/10.2466/pr0.1966.19.1.211
- Poixe AI pricing and model list: https://poixe.com/pricing · https://api.poixe.com/v1/models
