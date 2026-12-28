---
title: "AI agents wrote most of the new Windows 11 Photos Gallery: 1,021 commits in 5 weeks, and a number that later shrank"
pubDatetime: 2026-12-28T06:40:00Z
modDatetime: 2026-12-28T06:40:00Z
description: "Microsoft's Command Line blog (22 December 2026) says the front end of the new Windows 11 Photos Gallery was written primarily by AI agents: a March hackathon, 1,021 commits in five weeks, about 30 agent skills, a 47,000-photo scroll benchmark, and humans approving every merge. Windows Latest then found the app runs in WebView2 and that Microsoft said the 1,021 commits covered the prototype. What the numbers do and do not prove."
tags: [microsoft, ai-agents, windows-11, coding-agents, claude-code]
draft: false
ogImage: "../../../assets/images/blog/windows-11-photos-gallery-agents-cover.png"
---

![Microsoft's Command Line blog post "When agents write the code: Lessons from rebuilding Microsoft Photos", 28 December 2026](../../../assets/images/blog/windows-11-photos-gallery-agents-cover.png)

*Microsoft's own write-up, published 22 December 2026 by three product and engineering managers on the Photos team.*

A default Windows app now ships code that was mostly written by AI agents, and Microsoft is happy to say so. The Gallery in the Windows 11 Photos app — rolled out as the default experience on **16 November 2026** — had its front end written "primarily by AI agents", according to a Microsoft Command Line post published **22 December 2026**. The next day, Jeff Teper, Microsoft's EVP of Apps and Agents, posted the shorter version on X: the team went "all-in", rewrote Windows Photos from scratch, **1,021 commits in 5 weeks**, and shipped it as the default on hundreds of millions of PCs.

That is a big claim with a small asterisk, and the asterisk is the interesting part.

## What Microsoft says happened

| When | What |
|---|---|
| Late 2024 – early 2025 | GitHub Copilot in VS Code used for a "toy WebGL gallery"; the team says models "fell flat on large tasks" |
| March 2026 | Internal hackathon: scrap the near-ready OneDrive web-based Gallery, build desktop-first with agents |
| End of that week | A working app with experimental features |
| 18 March 2026 | Team switches to the new codebase |
| Five weeks in | Prototype has **1,021 commits, written primarily by AI agents** |
| May 2026 | Work moves from Claude Code to GitHub Copilot, using both Anthropic and OpenAI models |
| By June 2026 | Shared system: approved backlog items go to agents, which plan, build, test, handle PR comments and CI gates |
| 20 August 2026 | A blank-thumbnail bug (SQLite reporting the thumbnail DB read-only at startup) merges the same day a review report goes out |
| 15 October 2026 | Gallery reaches Windows Insiders |
| 16 November 2026 | Gallery becomes the default Photos experience on Windows 11 |

So "from scratch" still took about eight months from the hackathon to the default rollout, and the team kept the existing data platform — only the layer people see and touch was rebuilt. Microsoft says the app shell, views and shared code are kept separate, with instructions for agents and automated checks holding the boundaries.

## What shipped, and what it is built from

The new Gallery renders photos with **WebGL** instead of giving every photo its own page element, so the page stays the same size whether the library holds a thousand photos or a hundred thousand. Microsoft says there is no UI framework in the core application, apart from a few features shared with other teams.

Windows Latest then tore down the shipping app and found the split personality: the Gallery runs inside **Edge WebView2** rather than as a native WinUI 3 app, and editing a locally saved image hands off to the native Photo Viewer. Its teardown turned up C++ file references named `VibePhotosUtilities.cpp` and `VibePhotosSqlPool.cpp`. Microsoft also told Windows Latest that the famous **1,021 commits were for the prototype** — not the eight months of work that followed.

![The new Gallery in Microsoft Photos on Windows 11, the screenshot Microsoft published with its post](../../../assets/images/blog/windows-11-photos-gallery-agents-2.jpg)

*The new Gallery, as shipped: PC, OneDrive and iCloud photos in one view. Image: Microsoft Command Line blog, 22 December 2026.*

## How they kept agents from wrecking it

This is the part teams should read. Microsoft's post is remarkably blunt about what went wrong:

- **Agents kept reintroducing bugs that had just been fixed.** The fix was not more instructions but a knowledge base: "We learned this when agents kept reintroducing bugs we had just fixed. Fixing the code once wasn't enough." The first line of their agent principles: "What the agent cannot see does not exist."
- **About 30 reusable skills.** Some let an agent launch and operate the running app, take screenshots and read telemetry, so it can check what it built instead of assuming it works because it compiled. One skill turns a screenshot, a Figma link or a description into code using the team's components and tokens; another runs six reviewers in parallel before a pull request — accessibility, localization, design tokens, layer boundaries, messages between frames, and SQL.
- **A benchmark an agent cannot fake.** Agents built a scroll test over a library of roughly **47,000 local photos** that reports frame timing next to thumbnails that never loaded. The skill that interprets results only reports a difference when repeated runs don't overlap and the gap exceeds measured noise — because, as they put it, an agent asked to make scrolling faster will find a smaller number to report even when it is noise.
- **Humans own the last step.** People decide what goes in and give final approval; agents do the work in between. Early on, quality was uneven, changes conflicted, and the team says it moved slower than during the hackathon for a few weeks before giving each engineer ownership of a system across the app.

## The numbers that move

Two numbers are worth holding next to the 1,021 figure. First, Microsoft's own Developer Agent Experience work measured GitHub Copilot (Claude Sonnet 4.6) upgrading a SharePoint Framework sample project from 1.21.1 to 1.22.2 with the five-word prompt "Upgrade the project to 1.22.2": **30 of 80 configuration checks passed**, even though every run compiled and launched. Told to use CLI for Microsoft 365, it rose to **75 of 80**; after doc fixes shipped, a September rerun reached **83 of 85**. Second, Microsoft has not published the percentage of the Photos Gallery that agents actually wrote, and commit counts measure repository activity, not code quality.

## So what

Agent-written code is now in a default Windows component, which is a real milestone. What made it shippable was not the model but the verification layer: a 47,000-photo benchmark, ~30 skills, six parallel reviewers, automated architecture checks and a human merging every change. If you run agents for a living, the transferable idea is "add the missing tool or check instead of writing more instructions" — and the paid model that wrote the code matters less than the harness around it. For teams testing those harnesses against several providers, Poixe AI lists **188 model IDs** (checked 28 December 2026) at **8 折** off list with a **$5** minimum top-up and an OpenAI-compatible base at `https://api.poixe.com/v1`.

## Sources

- [When agents write the code: Lessons from rebuilding Microsoft Photos — Microsoft Command Line, 22 December 2026](https://commandline.microsoft.com/photos-app-front-end-rebuilt-with-ai-agents/)
- [Microsoft says AI-coded software is already on hundreds of millions of Windows 11 PCs by default — Windows Latest, 27 December 2026](https://windowslatest.com/2026/12/27/microsoft-says-ai-coded-software-is-already-on-hundreds-of-millions-of-windows-11-pcs-by-default-and-ai-agents-now-help-build-onedrive-and-sharepoint)
- [Jeff Teper on X, 23 December 2026](https://x.com/jeffteper/status/2135794514556268974)
- [Worked example: SPFx end-to-end — Developer Agent Experience (DevAX)](https://microsoft.github.io/agent-experience/playbook/appendix-b-worked-example-spfx-end-to-end/)
- [Behind SPFx Dev Skills — Microsoft 365 Developer Blog, 2 September 2026](https://devblogs.microsoft.com/microsoft365dev/behind-spfx-dev-skills-testing-what-agents-know-and-fixing-what-they-miss/)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe AI docs](https://docs.poixe.com)
