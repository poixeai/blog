---
title: "Codex refuses to write MIDI, notation or music code now: inside the Sound rule (December 2026)"
pubDatetime: 2026-12-26T05:14:00Z
modDatetime: 2026-12-26T05:14:00Z
description: "Since OpenAI shipped Sound in ChatGPT and Codex on December 23, 2026, users report the models refuse to compose original MIDI, sheet music, tracker patterns or music code — even with the Sound plugin disabled. What the plugin file says, why turning it off doesn't help, what still works, and what OpenAI has and hasn't confirmed."
tags: [codex-cli, openai, coding-agents, sound]
draft: false
ogImage: "../../../assets/images/blog/codex-refuses-midi-music-sound-rule-cover.png"
---

![GitHub issue 70477 in openai/codex titled Models generate MIDI, music notation, or compose music at all without using the sound plugin, with codex-cli 0.179.0, Pro 100 and Astra-6.3 in the bug template](../../../assets/images/blog/codex-refuses-midi-music-sound-rule-cover.png)

*Issue #70477 in openai/codex, opened December 24, 2026; two days later it carries the labels bug, model-behavior and CLI. Screenshot: github.com/openai/codex.*

On **December 23, 2026** OpenAI shipped sound generation in ChatGPT and Codex. Two days later a Codex user opened [issue #70477](https://github.com/openai/codex/issues/70477). By December 26, the Hacker News thread on it had **519 points and 231 comments**.

The complaint is not that Sound exists. It is that the coding agent now refuses to write notes at all.

## What changed on December 23

OpenAI's [release notes](https://help.openai.com/en/articles/6825453-chatgpt-release-notes) say sound generation rolled out globally to all paid ChatGPT plans on web and desktop, with higher reasoning required in ChatGPT and no API access. The [Help Center page](https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex) repeats both details: *"This sound generation capability isn't currently available through the API."*

The [Sound System Card](https://deploymentsafety.openai.com/sound/model-data-and-training) (published December 23, 2026) adds the part that matters for music: the model was *"trained on music data that we partner with third parties to access"*, it generates new audio from text only, and every clip carries a SynthID watermark.

## The rule users found in the plugin

Users who unpacked the Sound plugin quote this line from its `generate-audio` skill:

> Never compose music yourself, including notation, MIDI or synthesis in code, even as a workaround.

Two sentences later it adds: *"Don't suggest or switch generators after a failure."* The quote is traced to version 1.0.24 of the plugin's instructions and has been circulated on the OpenAI forum and both GitHub issues. **OpenAI has not published or confirmed that text**, and there is no Help Center policy page about music composition.

## The refusal isn't tied to the plugin being on

This is where it stops looking like a config problem:

- Disabling Sound in `config.toml` turns the plugin off — and the refusal stays ([#70477](https://github.com/openai/codex/issues/70477)).
- One user ran Codex CLI with plugins, apps and user settings all disabled; GPT-6.3 Astra, GPT-6.2 Astra and GPT-6.2 Sol still refused.
- The older ticket [#68253](https://github.com/openai/codex/issues/68253) predates Sound entirely: opened **December 15, 2026**, it describes a Codex App session on macOS that stopped composing on **December 13** and told the user the restriction came from *"a system-level instruction supplied to this session"* — an instruction that does not appear in the session log. The same prompts worked in a Codex cloud session on the same account, and on a different account on the same Mac.

![GitHub issue 68253 in openai/codex showing Verbatim refusals including I can arrange a public-domain score, though I can't compose a brand-new tune and It comes from a system-level instruction supplied to this session](../../../assets/images/blog/codex-refuses-midi-music-sound-rule-2.png)

*Issue #68253, opened December 15, 2026: an account-specific refusal quoting a hidden "system-level instruction". Screenshot: github.com/openai/codex.*

So the reports point at an instruction pushed from OpenAI's side, scoped by account or surface, not at a checkbox you can flip. That is our reading of the tickets; OpenAI hasn't explained it.

## What's blocked, what still works

| Ask | Result, per user reports |
|---|---|
| Original MIDI, `.xm`/`.mod` tracker patterns, ABC notation, sheet music | Refused; model offers public-domain arrangements or a WAV transcribed back to MIDI |
| A Python or Web Audio synth composing an original melody | Refused or returned as an empty note list |
| Arranging a public-domain score | Allowed |
| Editing or remixing music you supply | Allowed |
| Transcribing audio, generating instrumental audio through Sound | Allowed |

OpenAI's own limits for Sound are narrower than any "music ban": instrumental music is supported, **standalone songs, lyrics and singing are not**, artist styles are blocked, voice cloning is blocked, and audio input (editing, noise removal, reference clips) is not supported.

Meanwhile the accounts say the ban is uneven. One Codex App user reported regaining MIDI by toggling Sound off in the desktop app; multiple CLI users saw no change. That inconsistency is why the tickets stayed open.

## Is it deliberate? Nobody at OpenAI has written it down

Public replies on X are split. Codex team member Axel Delafosse answered "Yes" when asked whether blocking MIDI was intended, and developer-experience engineer Jason Liu posted that the team is *"aware and working on it over the holidays"* — both as reported by [The Optimist](https://theoptimist.news/openai-sound-blocks-midi-chatgpt-codex), not in any changelog. Two days, two contradictory signals, zero official documentation.

## The awkward part for anyone paying for tokens

The Optimist reports a 36-prompt CLI test run on December 24 through Codex CLI 0.180.0: **0 of 36** produced working music code. The same prompts passed through the **paid OpenAI API**. Issue #68253's reporter says the same prompts work in Codex cloud sessions.

Whatever the mechanism, the restriction behaves like something injected by the ChatGPT/Codex harness rather than a capability removed from the model. That matters if music-adjacent code — a game with chiptune, a browser synth, an algorithmic composition demo — is part of your repo.

If you just need editable notes right now, the practical routes are: switch agents (users report Claude Code still writes MIDI), or call the model API directly so no harness injects the rule. On Poixe AI the Anthropic endpoint is `https://api.poixe.com` (no `/v1`), the OpenAI-compatible one is `https://api.poixe.com/v1`, and `/v1/models` returned **188 model IDs on December 26, 2026** at **8.0 折** — `claude-sonnet-5-6` is $1.60/$8.00 per million tokens, `claude-opus-5-6` $3.20/$16.00, `gpt-6.3-astra` $6.40/$32.00. If you need actual audio from an API, note that Poixe's list is text, vision and image generation only — Sound itself has no API, so the audio side is still a gap.

## Sources

- [GitHub issue #70477: Models generate MIDI, music notation, or compose music at all without using the "sound" plugin](https://github.com/openai/codex/issues/70477) — opened December 24, 2026
- [GitHub issue #68253: Codex App refuses to compose original music, citing a hidden system-level instruction](https://github.com/openai/codex/issues/68253) — opened December 15, 2026
- [OpenAI Help Center: Generating sound in ChatGPT and Codex](https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex) — availability and FAQ, read December 26, 2026
- [ChatGPT release notes, December 23, 2026](https://help.openai.com/en/articles/6825453-chatgpt-release-notes) — Sound rollout, no API access
- [Sound System Card](https://deploymentsafety.openai.com/sound/model-data-and-training) — published December 23, 2026
- [The Optimist: OpenAI's new Sound tool broke original MIDI in ChatGPT & Codex](https://theoptimist.news/openai-sound-blocks-midi-chatgpt-codex) — third-party reporting: the 36-prompt test and staff replies
- [Hacker News thread on the GitHub issue](https://news.ycombinator.com/item?id=51042083) — 519 points, 231 comments, posted December 24, 2026
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — 188 IDs; [pricing](https://poixe.com/pricing)
