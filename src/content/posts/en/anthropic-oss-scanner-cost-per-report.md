---
title: "Anthropic's OSS Scanner spent $8.7M in API usage for 21,337 open-source fixes: $79 a report, $550 a serious bug (December 2026)"
pubDatetime: 2026-12-24T06:40:00Z
modDatetime: 2026-12-24T06:40:00Z
description: "Anthropic's Frontier Red Team published the first two months of OSS Scanner data on 22 December 2026: 594 enrolled projects, 85,077 vulnerability reports, 21,337 issues patched by 15 December (25%), and an estimated $8.7 million in API usage — $79 per report or $550 per high/critical finding. Here are the numbers, where the 25% patch rate gets thin, and what a cost-optimised scan could look like."
tags: [anthropic, open-source, security, api-cost, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-cover.jpg"
---

![Anthropic's editorial illustration for the OSS Scanner report: a canyon landscape under a grid with green scan lines and dark squares](../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-cover.jpg)

*Official header art for "OSS Scanner: Early results and updates", Anthropic Frontier Red Team, 22 December 2026.*

Anthropic's Frontier Red Team published the first two-month report on **OSS Scanner** on 22 December 2026. The tool is a free, opt-in service that points Anthropic's most capable models at open-source repositories, sends batched vulnerability reports plus suggested patches to maintainers, and — this is the part that makes it interesting outside security circles — comes with an unusually honest cost breakdown.

By 15 December 2026, the scanner had sent **85,077 reports** to **594 enrolled projects**, and maintainers had patched **21,337** of them. That is a 25% patch rate, and the bill was about **$8.7 million in API usage**.

## The two-month scorecard

| Metric | Figure |
|---|---|
| Enrolled projects | 594 |
| Reports sent (to 15 Dec) | 85,077 |
| Reports patched | 21,337 (25%) |
| High or critical severity findings | 12,253 (14%) |
| High/critical findings patched | 4,378 (36%) |
| Report packets | 827 (avg 103 bugs per packet) |
| Median time to fix | 6.4 days overall, 4.7 days for high/critical |
| Estimated API cost | $8.7M, plus tens of thousands of dollars in servers |
| Average cost | $79 per report, $550 per high/critical finding |

For comparison, Anthropic's older manual Coordinated Vulnerability Disclosure (CVD) program validated 1,338 vulnerabilities between April and early October 2026, with at least 496 patched (about 37%). OSS Scanner crossed the manual program's cumulative patch count within two weeks of its first reports on 15 October.

![Anthropic OSS Scanner report Figure 1: cumulative issues reported and patched, OSS Scanner vs CVD](../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-2.png)

*Figure 1 from the report: OSS Scanner (orange) reported 85,077 issues and led to 21,337 patches by 15 December; the manual CVD program (blue) is at 5,279 reported and 1,424 patched.*

## Where the $8.7 million goes

The 827 packets averaged 103 bugs and about **$8,200 in API usage each**; 95% of packets contained between 2 and 308 bugs and cost between $190 and $22,000. Anthropic says the total was covered by its Defender Advantage Fund (so maintainers pay nothing), plus tens of thousands of dollars in server costs. A footnote notes the $8.7M also includes scans still in progress and dependency-risk notifications, which is why simply dividing $8.7M by 85,077 reports gives roughly $102 rather than Anthropic's stated $79 average.

The more useful denominator depends on your frame:

- Per report delivered: **$79** (Anthropic's figure).
- Per high- or critical-severity finding: **$550**.
- Per issue that actually got patched: about **$408** if you divide the total by 21,337 fixed issues (our arithmetic, not Anthropic's).
- Per packet: **$8,200** averaged over two months of scanning 594 projects.

Anthropic is candid that this is not optimised: every vulnerability passes through "more than a dozen stages", including validation, patch generation and validation, report rewriting, deduplication and severity standardisation. The report says those costs could come down. The pipeline also hasn't stood still: tested on the same codebases, the scanner produced 369 findings at launch, 584 with November's version (+58%) and 734 with December's (+26%), with roughly 11% variation between runs of the same version.

## The uncomfortable half: three out of four reports sit unpatched

A 25% patch rate is a headline in both directions. The reports go out without manual review, and the report itself flags several limits:

- **Opt-in self-selection.** Maintainers who ask for the reports are more likely to act on them, and Anthropic notes this may inflate the patch rate. Before launch, the manual CVD patch rate ranged from 28% to 35%; it is now 35% across the larger set.
- **Volume vs. volunteers.** Some maintainers said the first batch was too large for a small volunteer team and that reports were long. Anthropic will now pause a project's scans until most issues are addressed, and offers severity cutoffs.
- **Severity ratings are approximate.** External reviewers matched the scanner's severity in 78% of 186 confirmed findings, one level off in 38 of the 40 disagreements. Maintainers marked 3.5% of findings across about 1,600 advisories as "not a bug"; fewer than 5% of commented reports drew a complaint. The review of 100 critical/high findings in December judged 99 met the disclosure bar (the one exception was a real bug already public).
- **Patch quality is still a draft.** Of 85,077 reports, 71,199 (84%) included at least one Claude-vetted patch. Of patches merged, 17% were used unchanged, 49% lightly modified (renames, docs) and 34% overhauled or rewritten. Anthropic measures reversion within 14 days at 0.2% for unchanged Claude patches versus 2.3% for maintainer patches, and says 85% of Claude patches fixed the issue without adding a new one, versus 62% of maintainer patches — while acknowledging the selection bias (maintainers write their own patches for harder bugs). Their patches are also smaller: median 27 lines versus 45.
- **And one case where the model outperformed human triage.** Human vulnerability researchers told Anthropic a race condition in OpenBSD's `fork` looked unexploitable. Given 48 hours, Claude Mythos Preview turned it into a local privilege-escalation exploit that got root on a default install in 1 in 5 attempts. That is the argument for letting a machine spend time on tedious bugs — and also a reminder that human "won't fix" calls are not final.

## What changed in the tool, and how to run it yourself

New options: findings delivered as private GitHub Security Advisories, dependency-risk notifications, custom report and patch guidelines via `project.yaml`, minimum severity cutoffs, "no findings" notifications, and the ability to pause scans. Configuration goes through a pull request to `github.com/anthropics/oss-scanner`; the public site is `red.anthropic.com/oss-scanner`.

If you want to reproduce this kind of scan on your own bill, the cost story is mostly about model choice and pipeline depth. On Poixe (snapshot 24 December 2026: 188 models, official list price × 0.8, $5 minimum top-up), Claude pricing looks like this:

| Model | List input / cache / output | Poixe 8 折 |
|---|---|---|
| `claude-mythos-5-1` | $10 / $0.25 / $50 | $8 / $0.20 / $40 |
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |

Anthropic did not say which model the scanner uses. But as a pure arithmetic exercise, the same $8.7M of API usage at 0.8× would be about $6.96M — not a quote for the service, just a sense of how much of the $79-per-report figure is list price. For most maintainers the practical takeaway is simpler: the reports are free, 84% arrive with a patch, and triaging them still costs human hours — which is exactly what a small project may not have.

## Sources

- Anthropic Frontier Red Team, [OSS Scanner: Early results and updates](https://www.anthropic.com/research/oss-scanner-dec-2026) (published 2026-12-22; read 2026-12-24)
- Anthropic, [OSS Scanner](https://red.anthropic.com/oss-scanner) and [anthropics/oss-scanner on GitHub](https://github.com/anthropics/oss-scanner)
- WIRED, [There's Good News and Bad News in Anthropic's New Open-Source Patch Report](https://www.wired.com/story/theres-good-news-and-bad-news-in-anthropics-new-open-source-patch-report) (2026-12)
- Poixe AI, `GET https://api.poixe.com/v1/models`, `POST https://backend.poixe.com/api/tool/price_v2` and [Pricing](https://poixe.com/pricing) (checked 2026-12-24)
- Related on this blog: [Claude Code security review plugin](/blog/posts/en/claude-code-security-review-plugin/)
