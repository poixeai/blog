---
title: "Sculta: a 1.7 MB pure-Rust headless Blender replacement for AI agents (2026)"
pubDatetime: 2026-12-21T14:20:00Z
modDatetime: 2026-12-21T14:20:00Z
description: "Sculta is a GPL-3.0 Rust 3D modeling engine built for agents: a declarative Sculta-Pipe language, watertight CSG booleans, a zero-GPU 4-view renderer and an MCP server with four tools. 34.9k stars in 19 days, self-reported 3.5x fewer completion tokens than headless Blender 5.3 — and the caveats the README does not lead with."
tags: [sculta, rust, 3d, mcp, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-cover.png"
---

![GitHub repository page for wrong-nebula/sculta](../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-cover.png)

*wrong-nebula/sculta on GitHub, captured 2026-12-21: 34.9k stars, 2.7k forks, release v0.4.7.*

Ask a coding agent to model a bracket and the first thing it does is install Blender. That is a 953 MB download, and then the agent writes `bpy` Python against an API it half-remembers, one wrong vertex index at a time. **Sculta** is a direct answer to that workflow: a pure-Rust, headless 3D modeling engine whose entire executable is about the size of a large photo.

It went up on GitHub on **December 2, 2026** and has **34,884 stars** and 2,669 forks as of December 21, with 668 commits and an open issue backlog of 324. It is on its seventh release, v0.4.7 (December 14), with binaries for Linux, macOS and Windows plus a WASM build on npm as `sculta-3d`.

## What it actually is

Sculta replaces the `bpy` scripting loop with a small declarative language called **Sculta-Pipe**. It has semantic selectors (`top_rim`, `vertical`, `sides`) instead of vertex indices, strict-by-default manifold CSG booleans with transactional rollback, Catmull-Clark subdivision, bevels, shells, lofts and helicals, and a zero-GPU studio renderer that outputs a 4-view PNG in about 3 ms. It also imports and converts 20 mesh and CAD formats, including `.glb`, `.usdz`, `.stl`, `.step`, `.3mf` and `.dxf`.

![Sculta 4-view studio render with semantic selectors and geometry stats](../../../assets/images/blog/sculta-rust-3d-modeling-for-ai-agents-2.png)

*A Sculta 4-view render of the flange example — front, right, top and iso views, plus the semantic selector and topology summary the engine returns. Image: Sculta repository.*

The one small inconsistency worth flagging: the GitHub description says "a 1.2 MB" engine, while the README's own table quotes **~1.7–1.8 MB native** and ~0.8–0.99 MB WASM. Either way the pitch is not the megabyte — it is the shape of the interaction.

## A model in six lines

```bash
npx -y sculta-3d eval --strict --out flange.glb --render flange.png --draw flange.svg <<'EOF'
flange = box(4, 2, 0.4)
  | mat("brushed_steel", color=(0.55, 0.68, 0.85), metallic=0.9, roughness=0.25)
  | cut(cyl(0.5, 1))
  | cut(cyl(0.25, 1), at=[(-1.4,-0.5,0), (-1.4,0.5,0), (1.4,-0.5,0), (1.4,0.5,0)])
section(flange, 0.0)
EOF
```

That builds a 4 × 2 × 0.4 plate with a center bore and four corner holes, exports GLB, renders a PNG and draws a dimensioned SVG blueprint. No install, no Python environment, no `.blend` file.

## What the benchmarks say — with a caveat

The project ran 12 models across 9 labs on six exact-dimension tasks against stock headless Blender 5.3, and checked the results with `trimesh` + `scipy` (Chamfer distance, volumetric IoU, watertight and non-manifold checks). The README's headline numbers:

| Metric | Blender 5.3 (`bpy`) | Sculta | Claimed gain |
|---|---|---|---|
| Pass@1 / Pass@3, 67 paired trials | 55.2% / 79.1% | **67.2% / 95.5%** | +12 / +16 pp |
| Completion tokens, 12-model avg | 294,661 | **84,551** | 3.49× fewer |
| Mean volumetric IoU | 0.768 | **0.944** | +0.176 |
| Cold start + GLB export | 1,306.8 ms | **15.3 ms** | ~85× faster |
| Install size | 953 MB | **~1.7–1.8 MB** | ~530× smaller |
| Peak memory | 223 MB | **6–14 MB** | 16–36× less |
| 12-task suite median code tokens | 644 | **115** | 5.6× shorter |

Those are **self-reported numbers from the project**, verified with its own harness; I found no independent third-party reproduction. The per-model table is more interesting than the aggregate: `qwen4-max` and `claude-haiku-5.5` had the weakest `bpy` baselines and improved the most, while `glm-5.4` actually passed fewer tasks at Pass@1 with Sculta (3/6 vs 5/6) and only caught up at Pass@3. The direction — agents write shorter, more reliable programs in a domain language than in `bpy` — is plausible; the exact multiples belong to the authors until someone else reruns them.

## Using it from Claude Code, Codex or Cursor

Sculta speaks MCP, so an existing agent can call it without shell tricks. The documented configuration:

```json
{
  "mcpServers": {
    "sculta": {
      "command": "npx",
      "args": ["-y", "-p", "sculta-3d", "sculta-mcp"]
    }
  }
}
```

The MCP server exposes four tools — `eval`, `inspect`, `tx`, `export` — with a tool schema of about 900 o200k tokens. There is also a `SKILL.md`, an `llms.txt` and an agent setup runbook (`docs/agent-setup.md`) that a coding agent can read and follow on its own. Sculta itself does no inference and makes no model calls: the agent on the other side is what needs a key. If you drive that agent through a relay, the usual points apply — Poixe AI exposes an OpenAI-compatible base at `https://api.poixe.com/v1`, while the Anthropic Messages endpoint is `https://api.poixe.com` with no `/v1`, so Claude Code needs `ANTHROPIC_BASE_URL` pointed accordingly.

## What the README does not lead with

- **Licence: GPL-3.0-or-later**, not MIT. Fine for local tooling; a real constraint if you plan to embed the engine in a closed product.
- **Pull requests are disabled.** The README says contributions are accepted via GitHub issues only, and maintainers implement the changes. That keeps the codebase uniform, but it is not a normal OSS contribution path.
- **Strict mode fails loudly by design.** If a boolean result depends on moving the tool, strict evaluation rolls back, writes no output, and the CLI exits with code 3 (`SCULTA_BOOLEAN_APPROXIMATE`). Agents must learn to inspect and retry instead of treating it as a crash.
- **It was renamed once already.** Commit history shows a "full rename from Forma to Sculta"; early issues and notes still say Forma.
- **It is a modeler, not a Blender replacement for everything.** `.blend` import and `.fbx` export go through a local Blender bridge; animation, rigging and rendering stay in sibling projects rather than this binary.

## Verdict

For an agent that has to produce a mechanical part — a flange, a bracket, a printable nut — handing it a 1.7 MB binary with a 485-token language reference is a much better deal than teaching it Blender. Sculta is young (three weeks), GPL-licensed and benchmarks itself, but 34.9k stars and a working MCP surface say the pain it targets is real. If you try it, pin v0.4.7, keep strict mode on, and rerun one of your own parts through both paths before you trust the 3.4× token number.

## Sources

- Sculta repository and README (queried 2026-12-21): https://github.com/wrong-nebula/sculta
- Sculta release v0.4.7 (2026-12-14): https://github.com/wrong-nebula/sculta/releases/tag/v0.4.7
- Sculta npm package `sculta-3d` (0.4.7): https://www.npmjs.com/package/sculta-3d
- Sculta repo stats via GitHub API on 2026-12-21: 34,884 stars, 2,669 forks, 324 open issues, 668 commits
- Poixe AI docs — base URL and Anthropic Messages endpoint: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI — https://poixe.com/pricing
