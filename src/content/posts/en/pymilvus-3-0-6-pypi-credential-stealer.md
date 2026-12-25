---
title: "pymilvus 3.0.6 was on PyPI for 32 minutes with a credential stealer: how to check your install and what to do (December 2026)"
pubDatetime: 2026-12-25T23:10:00Z
modDatetime: 2026-12-25T23:10:00Z
description: "On 22 December 2026 an attacker used pymilvus's own sre-ci-robot GitHub account to push a credential stealer into pymilvus 3.0.6 and published it through Trusted Publishing. The release was live on PyPI for about 32 minutes and a plain pip install picked it up. How the release was published without a PyPI token, what the payload looked for (~/.aws, ~/.claude, ~/.codex, shell history), the unpacking bug that stopped the upload, and the five commands to check your environment."
tags: [security, supply-chain, pypi, milvus, python, api-keys]
draft: false
ogImage: "../../../assets/images/blog/pymilvus-3-0-6-pypi-cover.jpg"
---

![SafeDep banner showing the pymilvus 3.0.6 PyPI page with the injected credential-collection code](../../../assets/images/blog/pymilvus-3-0-6-pypi-cover.jpg)

*SafeDep's illustration for the incident: the PyPI page for `pymilvus 3.0.6` with the 163 lines added to `pymilvus/__init__.py`. Source: safedep.io, 22 December 2026.*

`pymilvus` is the official Python client for the Milvus vector database, and PyPI Stats puts it at roughly **3.3 million downloads a month**. On **22 December 2026**, an attacker published version **3.0.6** with a credential stealer in it. It was listed on PyPI for about **32 minutes**, from 07:24 to 07:56 UTC, and during that window a plain `pip install pymilvus` installed it.

The bug that saved people is in the malware, not in the defenses: the collector crashes before it sends anything.

## What happened, in order

SafeDep's write-up reconstructs the release, and the odd part is that no PyPI token was involved. The attacker used the project's own **`sre-ci-robot`** GitHub account and the project's release workflow, which uploads to PyPI through Trusted Publishing.

| Time (UTC, 22 Dec 2026) | Event |
|---|---|
| 07:02 | `sre-ci-robot` opens PR #4035 from a branch named `probe-inject` |
| 07:04 | The PR closes without being merged |
| 07:06 | The same account pushes the payload straight to `master` |
| 07:07 | The project workflow uploads `3.1.0rc122` to TestPyPI |
| 07:24 | `v3.0.6` release is published; the workflow uploads 3.0.6 to PyPI |
| 07:25 | The commit is reverted on `master`, but 3.0.6 stays live on PyPI |
| 07:32 | SafeDep's automated triage flags 3.0.6 as malicious |
| 07:56 | PyPI no longer lists 3.0.6 (SafeDep's approximate time) |

The commit added **163 lines to the top of `pymilvus/__init__.py`**. A locked-down CI account was enough to ship a release, and reverting the source did nothing to the artifact already on PyPI. The Upwind research team reported the attack to the project in issue #4037.

## What the code does when you import it

Installing the package does not run the stealer. **`import pymilvus` does.** The payload starts a background thread that builds a JSON blob, gzips it and posts it to `http://131.162.125.176:8080/collect`. It is plain Python with no obfuscation — the docstring opens with "Supply chain injection: pymilvus package".

What it tries to read:

- **Environment:** every variable of the current process, plus process 1 (in a container, usually the main app).
- **Cloud:** `~/.aws`, `~/.aws-vault`, `~/.azure`, `~/.kube`, `~/.vault-token`.
- **Git and shell:** `~/.git-credentials`, `~/.gitconfig`, `~/.gitlab-token`, shell startup files and shell history.
- **AI tools:** `~/.claude`, `~/.claude.json`, `~/.codex`, `~/.openai`, and Gemini and OpenCode credentials.

Every error is swallowed and nothing is printed, so the import looks normal. That list is the part worth pausing on: an ML dependency is now a plausible route to your Claude Code login and your OpenAI API key, not just your AWS keys.

## Why the stealer failed

The attacker mixed two formats in the directory list. Seven entries are `(absolute_path, "~/display_name")` pairs; the next six are bare strings like `_home + "/.kube"`. The loop does `for _dir, _prefix in _dirs:` and raises `ValueError: too many values to unpack (expected 2)` at `~/.kube`. That line sits outside the loop's `try` block, so `_collect_files()` dies, the sending function swallows the failure, and it exits before making the request.

SafeDep reproduced the crash by running the loop over the same list without running the malware. As published, **3.0.6 and 3.1.0rc122 should not leak data** — but a one-line fix by the attacker would remove that protection, and nobody knows whether they still hold the account.

## Check your environment

1. **Check the version without importing the package:**
   ```bash
   pip show pymilvus | grep -i ^version
   ```
   On PyPI as of 2026-12-26 the current release is **3.0.7** (published 23 December), and the history jumps from 3.0.7 to 3.0.5 — 3.0.6 is gone from the listing. SafeDep names **3.0.5** as the last known clean release; the project has since shipped 3.0.7 and told anyone on 3.0.6 to upgrade.
2. **Pin it:** `pymilvus==3.0.5`, or `pymilvus!=3.0.6` if you accept 3.0.7. Then check lockfiles, container images, wheel caches and internal mirrors, not just `requirements.txt`.
3. **Rebuild anything that had 3.0.6 or 3.1.0rc122.** A venv that resolved to it during that half hour keeps it until reinstalled.
4. **Search network logs for `131.162.125.176`.** Any match should be treated as a compromise: rotate every credential on that machine, starting with AWS, Kubernetes, Git and the AI-tool logins in the list above.
5. **No match is not proof.** The request never fired in the published version, but the credential directories it read include long-lived tokens. On production hosts and CI jobs that imported 3.0.6, rotating cloud and Git tokens is cheap insurance.

Indicators from SafeDep: commit `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be`, `pymilvus-3.0.6-py3-none-any.whl` SHA-256 `cb09b05151f251c0daa552122b8e9a61922ff305102dc9ffdd46d9973daaed8d`, server `131.162.125.176:8080`.

![PyPI release history for pymilvus showing 3.0.7 and 3.0.5 with no 3.0.6 between them](../../../assets/images/blog/pymilvus-3-0-6-pypi-2.png)

*PyPI's release history for `pymilvus`, checked 2026-12-26: 3.0.7 (23 Dec), 3.0.5 (15 Dec), 3.0.4 (30 Nov). Version 3.0.6 is no longer listed.*

## What to change afterwards

- **Treat your CI bot accounts as release credentials.** The release went out through Trusted Publishing, which is what projects are told to prefer over API tokens — the workflow doesn't need a token, it needs someone who can create a release. A PR that gets closed and then reappears as a direct push to `master` is the shape to alert on.
- **Reverting the source is not remediation.** The uploaded artifact lives on PyPI on its own timeline; yank is a separate button.
- **Keep API keys out of places a `pip install` can read.** If your code reads keys from `~/.claude.json` or a shared `.env`, any imported package can do the same. On a gateway like [Poixe AI](https://poixe.com/pricing), each token is created per project in the [token manager](https://poixe.com/token) with its own quota, rate limits and model list, so a leaked key costs one quota instead of every model on the account. That is a blast-radius control, not a substitute for checking imports: one key covers 188 models at official price minus 20%, with a $5 minimum top-up.

**Bottom line:** if `pip show pymilvus` says 3.0.5 or 3.0.7, you are fine. If it says 3.0.6, rebuild the environment and rotate the cloud, Git and AI-tool credentials that machine could reach — the stealer crashed on its own bug this time, and that is not something to plan around.

## Sources

- SafeDep, "pymilvus 3.0.6 Compromised on PyPI: 3.3M Monthly Downloads" (Kunal Singh, 2026-12-22): https://safedep.io/blog/pymilvus-pypi-compromise
- PyPI project page and release history for `pymilvus` (checked 2026-12-26; current version 3.0.7): https://pypi.org/project/pymilvus/
- Real Python, "Anthropic's New AI Models Can Break Apps Built on Old Models" — weekly AI news for December 19–25, 2026: https://realpython.com/ai-news-weekly-2026-12-25/
- Poixe docs, API tokens (per-token quota, rate limits, model restrictions): https://docs.poixe.com/cn/docs/dashboard/create-tokens
