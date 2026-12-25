---
title: "Claude Code memory and CPU drop 40%: what Bun 1.5's AOT compiler changed (and how to check yours)"
pubDatetime: 2026-12-25T12:12:00Z
modDatetime: 2026-12-25T12:12:00Z
description: "Bun 1.5 shipped on December 18, 2026 with `bun compile`, an ahead-of-time compiler. Claude Code moved to it in v2.1.339 and cut memory by 40%, CPU by 40%, startup by 20% and binary size by 22%. Per-platform numbers, how AOT works, the catches, and what it does not change on your API bill."
tags: [bun, claude-code, bun-compile, performance, aot]
draft: false
ogImage: "../../../assets/images/blog/claude-code-memory-bun-aot-cover.png"
---

![Bun 1.5 — Compile TypeScript to machine code](../../../assets/images/blog/claude-code-memory-bun-aot-cover.png)

*Bun 1.5's official release image, bun.sh/blog/bun-v1.5 (18 December 2026).*

Claude Code quietly got much lighter at **v2.1.339**, and the explanation arrived in the **Bun 1.5** release post on **December 18, 2026**: Claude Code stopped running on Bun's JIT and started shipping an **ahead-of-time compiled binary**.

![Bun blog section: AOT compilation cut Claude Code's memory and CPU by 40%](../../../assets/images/blog/claude-code-memory-bun-aot-2.png)

*Bun's own charts: Claude Code memory and CPU before and after v2.1.339 (p50, interactive sessions under 19 hours, change vs 2.1.337).*

## The numbers Bun published

- **40% less memory, 40% less CPU, 20% faster startup, 22% smaller binary**, measured on interactive sessions.
- Per platform: Linux 254 MiB (−41%), Windows 239 MiB (−40%), macOS 135 MiB (−59%).
- CPU averaged between API calls: Windows 3.0% of a core (−40%), Linux 2.6% (−44%), macOS 2.3% (−43%).
- Method: sessions under 19 hours old on each release's busiest day; memory is footprint on macOS and RSS elsewhere.

That is the *client*. If you have been wondering why your terminal is calmer in a long Claude Code session, this is why. `claude --version` is enough to check: **anything below 2.1.339 predates AOT**; the current npm release on 2026-12-25 is **2.1.358**. Upgrading is `npm install -g @anthropic-ai/claude-code@latest`, or whatever command your installer used.

## How `bun compile` works

Bun 1.5's headline feature is an ahead-of-time compiler for the whole language:

```bash
bun compile ./server.ts
./server
```

or through the API:

```js
await Bun.build({
  entrypoints: ["./server.ts"],
  compile: { aot: true, outfile: "./server" },
});
```

Every time a JavaScript program starts, the engine parses it, interprets it, then JIT-compiles the hot paths — and throws all that work away when the process exits. `bun compile` does it once at build time. npm packages, CommonJS, proxies and `any` still work; TypeScript types are checked and used to generate faster code.

Bun's own measurements: a compiled Express server starts in **22 ms** vs 78 ms on Bun's JIT and 112 ms on Node.js 26, with 39% less memory; compiling TypeScript 6's `tsc` runs 3.4× faster than on the JIT (5.2 s vs 17.9 s). Bun also added a built-in type checker, linter and formatter (`bun check`, `bun lint`, `bun fmt`), and `bun test` now runs Vitest test files.

## Three catches before you compile everything

1. **AOT is not always faster once warm.** Bun's own benchmark says after warm-up, AOT throughput is **11% slower** than JIT. AOT wins on cold start, memory, CPU and distribution; it is not a free RPS upgrade for a long-running server.
2. **Bun 1.5 has breaking changes.** `Bun.serve()` and `bun build` now default to production, and async assertions in `bun test` need an `await`. On Windows, libuv was replaced by I/O completion ports, so native addons that need more of libuv (zeromq 6, deasync) no longer work there.
3. **The chart is a single release comparison.** p50 only is shown by default, and the baseline is 2.1.337. macOS gets the best memory number partly because the metric is footprint there, not RSS.

## Does this change your Claude Code bill?

No. Memory and CPU are local costs; token spend is unchanged. If you run Claude Code against **Poixe AI** (`ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_AUTH_TOKEN` — no `/v1` on the Anthropic protocol), the 8.0 折 discount still applies to the official rate: `claude-sonnet-5-6` at $1.60 / $8.00 per 1M tokens and `claude-opus-5-6` at $3.20 / $16.00, with `/v1/models` listing **188 IDs** on 2026-12-25 and a $5 minimum top-up. The runtime savings are what let you keep one more session open on the same laptop — which, honestly, is the easier half of the bill to fix.

## TL;DR

- Bun 1.5 (Dec 18, 2026) adds `bun compile`, an AOT compiler; Claude Code has shipped an AOT binary since **v2.1.339** (current: 2.1.358 on 2026-12-25).
- Numbers: 40% less memory, 40% less CPU, 20% faster startup, 22% smaller binary; macOS memory −59%, Linux −41%, Windows −40%.
- Catches: 11% lower throughput after warm-up, Bun 1.5 breaking defaults, Windows libuv removal.
- API bill unchanged: Poixe's 8.0 折 still governs token cost, not your runtime.

## Sources

- [Bun 1.5](https://bun.sh/blog/bun-v1.5) (18 December 2026): `bun compile`, Claude Code AOT numbers, startup/memory/CPU tables, breaking changes
- `https://registry.npmjs.org/bun` — bun 1.5.0 published 2026-12-18T22:12:44Z; latest 1.5.0 (read 25 December 2026)
- `https://registry.npmjs.org/@anthropic-ai/claude-code` — latest 2.1.358 (read 25 December 2026)
- [Bun docs — AOT compiler](https://bun.sh/docs/compiler/aot)
- `https://api.poixe.com/v1/models` (188 IDs, read 25 December 2026) and [Poixe AI docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)
