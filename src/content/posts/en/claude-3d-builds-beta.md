---
title: "Claude 3D Builds (beta): turn a prompt into a 3D-printable model — STL, 3MF and STEP export, Pro/Max/Ultra only (December 2026)"
pubDatetime: 2026-12-22T09:20:00Z
modDatetime: 2026-12-22T09:20:00Z
description: "Anthropic launched Claude 3D Builds in beta on 21 December 2026 as a new artifact type: describe an object (or attach a photo, sketch or CAD file), refine it in chat, run a stress-test estimate, then export STL, 3MF or STEP. It is Pro/Max/Ultra only, counts toward plan usage limits, has no standalone API, and requires cloud code execution."
tags: [claude, anthropic, claude-3d-builds, 3d-printing, product-launch]
draft: false
ogImage: "../../../assets/images/blog/claude-3d-builds-beta-cover.jpg"
---

![Three views of a wall-mounted LED display case in Claude 3D Builds: editor, exploded view, and stress test](../../../assets/images/blog/claude-3d-builds-beta-cover.jpg)

*Anthropic's official image for Claude 3D Builds: the same LED display case in the Editor, pulled apart into parts, and in a stress test (claude.com, 21 December 2026).*

Anthropic opened **Claude 3D Builds** in beta on December 21, 2026 — a new artifact type that turns a description, photo, sketch or CAD file into an editable 3D model you can simulate, stress-test and export for printing. It is available to **Pro, Max and Ultra** subscribers, and Anthropic frames it as a showcase for the spatial-reasoning gains in **Claude Opus 5.6 and Sonnet 5.6**, which launched the same day.

That "new artifact type" wording matters: this is not an API feature. It runs inside the Claude apps, and each design counts against your plan's usage limits.

## What it actually does

The workflow has three stages, in Anthropic's own wording: **Design it, Try it, Build it**.

| Stage | What you get |
|---|---|
| Design it | Start from text, a photo, a sketch or an uploaded CAD file. Ask for changes in chat, circle a spot with "Change," type exact sizes in Parts, draw by hand, measure, section or explode the model, and restore earlier versions |
| Try it | "Try it" runs the object in a scene with simulated physics; a **stress test** estimates where a part might bend or break under load |
| Build it | A parts list and assembly steps, a print bed view, and exports: **STL**, **3MF** (colours and print settings) or **STEP** for CAD |

Anthropic's example prompts range from a low bookshelf that fits under a window (48 × 28 inches, with a shopping list and assembly steps) to a winged unicorn with visible gears that walks when pushed. The screenshot above is a wall-mounted LED display that shows the time, weather and next train.

## How to start it

![Claude 3D Builds article on claude.com, published 21 December 2026](../../../assets/images/blog/claude-3d-builds-beta-2.png)

*The Claude 3D Builds announcement on claude.com (21 December 2026).*

1. Turn on **cloud code execution** and **file creation** (the Help Center calls the setting "Create and edit files") under **Settings → Capabilities**. Without it, Claude can't build a design.
2. Open a chat and ask Claude to use 3D Builds, or hover **Your library** / **Artifacts**, click **+** and pick **3D Builds**.
3. Say what the object is for, any dimensions it must fit, and how you plan to make it. Attach a photo or sketch if you have one — Claude may ask which printer or tools you own.

Availability notes from the Help Center: it works best on the web or in Claude Desktop, also works on iOS and Android, and on iPhone, iPad and Safari it requires **iOS or Safari 26.2 or later**. Buttons and menus are English-only, though you can chat in other languages. A first design "usually takes several minutes"; complex ones take longer.

## Export and import formats

| Format | Use it for | Caveats |
|---|---|---|
| STL | Most 3D programs (shape only) | No colour or print settings |
| 3MF | 3D printing with colours and print settings | — |
| STEP | Opening in other CAD programs | Shapes only, **no feature history**; meshes such as scans and sculpted figures can't be exported as STEP |

For printing, the Help Center path is **Build it → View bed → choose your printer → Download 3MF → open in your slicer → turn on supports**. You can also drag a STEP, STL, 3MF or OBJ file onto an open design to work on it, attach a DXF or SVG in chat, or import STEP files up to **400 MB** (slow when large). Other CAD formats are not supported — export a STEP from your CAD tool first.

## The limits worth knowing before you rely on it

- **Usage.** 3D Builds counts toward your plan's usage limits, and "each design uses more than a typical chat." Heavy iteration will eat a Pro plan's allowance faster than text work. (Anthropic's holiday 2x usage window for paid plans runs December 21 to January 3, which helps with the timing.)
- **Stress tests are estimates.** Anthropic's own warning: stress tests check **one part at a time** and don't account for joints, tipping or sudden impacts, and may not fully model print infill. Anything that holds weight or affects safety needs a real-world test and a qualified review.
- **Content refusals.** Claude is designed to decline weapons or weapon parts, including replicas, props and scale models, and copyrighted characters.
- **Deleted parts can linger in STEP.** Anthropic says a STEP export can keep a little data from a part you deleted; if that part is confidential, share STL or 3MF instead.
- **Sharing isn't exporting.** A view-only link or public link can't export your design, though people with 3D Builds may be able to duplicate it and export their copy.
- **Large designs can be slow or fail to open**, especially on phones.

## Is there an API or a separate price?

Not on launch day. Anthropic's changelog, product article and Help Center all describe 3D Builds as a feature of the Claude apps on **Pro, Max and Ultra plans**; no standalone endpoint, per-model price, or credit pack is published, and it does not appear in the API documentation. If you are calling Claude through the API — Anthropic direct or a gateway such as Poixe AI — you get the models (Opus 5.6 and Sonnet 5.6 are listed on Poixe, with the platform's standard 20% discount off list), not the 3D Builds artifact.

## What the skeptical take says

TechCrunch's coverage, relayed by TechOrange, notes the tool can edit, share and export models and points out that this is "strictly speaking not a brand-new capability," with its real-world quality against professional CAD software still unproven. That is a fair framing: Anthropic's own stress-test disclaimer and the single-part limitation make clear this is a consumer CAD helper for printable objects, not a replacement for a CAD workstation or a certified finite-element analysis.

Still, for a Pro subscriber who wants a headphone hook that clips onto a 25 mm desk, or a cardboard template for a bookshelf, the loop of describe → refine → export is the practical part: the design lives in the same chat where you are already working.

## FAQ

**Who can use Claude 3D Builds?** Pro, Max and Ultra subscribers, in beta, on web, desktop, iOS and Android (iOS/Safari 26.2+ on Apple devices).

**Can I call Claude 3D Builds from the API?** No — no API endpoint or pricing is published as of 22 December 2026. It is an artifact inside the Claude apps and counts against plan usage.

**What files can I export?** STL, 3MF and STEP. STEP exports shapes without feature history, and scans or sculpted meshes can't be exported as STEP.

**Is the stress test a real engineering check?** No. Anthropic calls it an early estimate, one part at a time, leaving out joints, tipping, impacts and infill details.

## Sources

- [Claude Changelog: Introducing Claude 3D Builds, now in beta](https://claude.com/changelog/design-3d-parts-in-claude) (21 December 2026)
- [Claude: Turn ideas into physical objects with Claude 3D Builds](https://claude.com/resources/articles/claude-3d-builds) (21 December 2026)
- [Claude Help Center: Get started with Claude 3D Builds](https://support.claude.com/en/articles/19151300) (updated 21 December 2026)
- [TechOrange: Claude Opus 5.6、Sonnet 5.6 登場（22 December 2026）](https://techorange.com/2026/12/22/claude-opus-sonnet-5-6-launch) — relays TechCrunch's caveats
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs, 22 December 2026) and [pricing](https://poixe.com/pricing)
- Related on this blog: [Claude Opus 5.6 API pricing](/blog/posts/en/claude-opus-5-6-api-pricing/), [Claude's 2x holiday usage](/blog/posts/en/claude-holiday-2x-usage-2026/)
