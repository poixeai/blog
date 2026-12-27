---
title: "Codex CLI skills location: .agents/skills vs ~/.codex/skills — tested on codex-cli 0.180.0"
pubDatetime: 2026-12-27T10:16:00Z
modDatetime: 2026-12-27T10:16:00Z
description: "Where Codex CLI loads skills in 0.180.0: the official table (.agents/skills, /etc/codex/skills), the ~/.codex/skills folder most guides still recommend, the 0.176 change that hides skill descriptions, and the debug prompt-input command that shows what Codex really sees."
tags: [codex, coding-agents, skills, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-skills-cover.jpg"
---

![OpenAI docs: where Codex loads local skills](../../../assets/images/blog/codex-cli-skills-cover.jpg)

*The official table now starts at `.agents/skills`. Image: learn.chatgpt.com/docs/build-skills, screenshot 27 December 2026.*

A Codex skill is just a folder with a `SKILL.md` inside it. You can write one in two minutes. The hard part is that three different sets of instructions tell you three different places to put it, and one of them stopped working — while another still works without being in the table.

So I installed `codex-cli 0.180.0` and asked Codex where it actually looks, without sending a single paid request.

## The one command that shows what Codex sees

`codex debug prompt-input` renders the model-visible prompt as JSON. Run it in any folder and the skills block is right there:

```bash
codex debug prompt-input "hello"
```

The output includes a `<skills_instructions>` section. Here is what it printed on a Linux box with one test skill in `~/.codex/skills` and one in `~/.agents/skills`:

```text
### Skill roots
- `r0` = `/home/leon/.codex/skills`
- `r1` = `/home/leon/.agents/skills`
- `r2` = `/home/leon/.codex/skills/.system`
### Available skills
- imagegen: (file: r2/imagegen/SKILL.md)
- openai-docs: (file: r2/openai-docs/SKILL.md)
- skill-creator: (file: r2/skill-creator/SKILL.md)
- skill-installer: (file: r2/skill-installer/SKILL.md)
- newscope-skill: (file: r1/poixe-test-new/SKILL.md)
- oldscope-skill: (file: r0/poixe-test-old/SKILL.md)
```

Two things to notice. The bundled system skills live in `~/.codex/skills/.system` — 0.180.0 ships four of them (`imagegen`, `openai-docs`, `skill-creator`, `skill-installer`). And each entry is `name: (file: r1/.../SKILL.md)`, with a colon and nothing after it. That colon is the description slot, and on 0.180.0 it is empty by default.

## Which folders load: tested

| SKILL.md placed in | Loaded in 0.180.0 |
|---|---|
| `<repo>/.codex/skills/<name>/` | Yes |
| `<repo>/.agents/skills/<name>/` | Yes |
| `~/.codex/skills/<name>/` | Yes |
| `~/.agents/skills/<name>/` | Yes |
| `~/.agents/skills/sub/deep/SKILL.md` | Yes (recursive) |
| `~/.agents/skills/.hidden/h/SKILL.md` | No (hidden folder skipped) |
| `<repo>/.claude/skills/<name>/` | No |
| `SKILL.md` with no `description` field | No (silently skipped) |

The official table at `learn.chatgpt.com/docs/build-skills` lists `$CWD/.agents/skills`, `$CWD/../.agents/skills`, `$REPO_ROOT/.agents/skills`, `$HOME/.agents/skills`, `/etc/codex/skills` and the bundled system skills. It does **not** mention `~/.codex/skills`, which is exactly what most blog guides and older repo docs recommend. In 0.180.0, both load. If you follow a guide and it works, that is why; if you follow the docs table and it works, that is also why.

What did not load is `.claude/skills`. Claude Code's skill folders are not picked up by Codex, even when the folders are right next to each other in the same repository. If you maintain both, you keep two copies or a symlink — the docs say Codex follows symlinked skill folders.

## The 0.176 change that quietly emptied your descriptions

Up to 0.175.0, the initial skill list told the model each skill's name, location **and** description. Starting in 0.176.0 the default list carries only names and paths, to keep the first prompt short and stop unrelated descriptions from triggering a skill. `codex features list` on 0.180.0 confirms it: `omit_skill_descriptions` is `stable` and `true`.

If your skill only triggers on something that used to be in its description, you now have two options. Name the skill after the task (`write-release-notes`, not `release`), or put descriptions back:

```toml
# ~/.codex/config.toml
[features]
omit_skill_descriptions = false
```

With that set, the same line in the prompt reads:

```text
- newscope-skill: Test skill placed in ~/.agents/skills. Use when testing new scope. (file: r1/poixe-test-new/SKILL.md)
```

The docs say to restart Codex after this change. Descriptions count toward a budget too: 2% of the model's context window for all names and locations combined, 8,000 characters when the window size is unknown, and `skills.max_context_tokens` if you want to raise it (capped at 10,000 tokens).

## Disable a skill, or the bundled ones, without deleting anything

You can switch a skill off in `~/.codex/config.toml`. I tested this by pointing it at a test skill I had just added: after saving the file, the skill disappeared from the `debug prompt-input` output, and came back when the block was removed.

```toml
[[skills.config]]
path = "/home/leon/.codex/skills/poixe-test-old/SKILL.md"
enabled = false
```

Use exactly one selector per entry: an absolute `path` matches one `SKILL.md`, `name` matches every skill with that name, and the last matching entry wins. To turn off all bundled system skills inside one project, the docs give `[skills.bundled]` with `enabled = false` in that project's trusted `.codex/config.toml`.

## Installing curated skills, and where the old repo went

Two built-ins do the housekeeping: `$skill-creator` interviews you and writes the folder, and `$skill-installer` pulls a curated skill — the docs' example is `$skill-installer linear`. Skills are invoked explicitly in the CLI with `/skills` or `$name`, or implicitly when the model decides the task matches.

![GitHub: openai/skills repository](../../../assets/images/blog/codex-cli-skills-2.jpg)

*`openai/skills` at 30.8k stars — and deprecated. Image: github.com/openai/skills, screenshot 27 December 2026.*

The obvious place to shop for skills, `github.com/openai/skills`, is now marked deprecated in its own README: "For current Codex skill and plugin examples, use the OpenAI Plugins repository." The repo still shows 30.8k stars and 2.2k forks, but its last commit is about six months old, and `codex plugin add` / `codex plugin marketplace` are the current distribution route. For your own one-off workflow, a folder plus `SKILL.md` is still all it takes.

## Using skills with a relay key

Skills are local Markdown; the model provider is a separate problem. If you run Codex against Poixe, the same `~/.codex/config.toml` that holds `[[skills.config]]` also holds the provider block: `base_url = "https://api.poixe.com/v1"`, `wire_api = "responses"`, and an `env_key` pointing at your key — the full setup is in [Codex CLI + Poixe AI](/blog/posts/en/codex-cli-poixe-ai-setup/).

## Sources

- OpenAI docs, "Build skills" (learn.chatgpt.com/docs/build-skills), read 27 December 2026 — https://learn.chatgpt.com/docs/build-skills
- Codex CLI older docs, `docs/skills.md` in openai/codex (the `~/.codex/skills/**/SKILL.md` version) — https://github.com/openai/codex/blob/100a8bb4cc6e9c9376606d0aeab8aa3daeef0e6c/docs/skills.md
- `openai/skills` repository and its deprecation notice — https://github.com/openai/skills
- Local tests: `codex-cli 0.180.0` on Linux, 27 December 2026 (`codex debug prompt-input`, `codex features list`, `[[skills.config]]` toggle)
- Poixe API base URL and model list — https://api.poixe.com/v1/models · https://docs.poixe.com
