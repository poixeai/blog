---
title: "Anthropic's Rattle, explained: a Rust-like language with proofs down to the machine code (December 2026)"
pubDatetime: 2026-12-19T06:10:00Z
modDatetime: 2026-12-19T06:10:00Z
description: "Anthropic open-sourced Rattle on December 17, 2026: a dependently-typed, Rust-like language whose contracts are proved all the way to x86 bytes. Goals include 10x faster debug builds, a verified zlib that beats libdeflate by 1.5x, and a proof assistant that rechecked 230k Mathlib theorems — plus honest limits and three parser bugs found on day two."
tags: [anthropic, rattle, formal-verification, rust, compilers]
draft: false
ogImage: "../../../assets/images/blog/rattle-cover.png"
---

![The anthropics/rattle GitHub repository page, captured 2026-12-19, showing 11.8k stars](../../../assets/images/blog/rattle-cover.png)

*The anthropics/rattle repository on GitHub, captured 2026-12-19: Apache 2.0, one commit, ~11.8k stars.*

On **December 17, 2026**, Anthropic quietly published [Rattle](https://github.com/anthropics/rattle) on GitHub under Apache 2.0: a Rust-like, dependently-typed systems language whose selling point is not speed of the compiler but **mathematical proof that the program is correct — down to the bytes executed on the CPU**. Within two days it had ~11.8k stars, and within one day a compiler developer had found three syntax bugs in its formally verified parser.

## What Rattle is

From the README, its three stated goals:

- **Correctness:** end-to-end verification of general-purpose programs, all the way down to the executable's bytes running on the target processor. Memory safety by default, scaling up to functional correctness proofs for large systems.
- **Fast compilation:** Rattle *aims for* 10x faster debug builds than Rust and under 100 ms from edit to binary in incremental mode. Note the wording — these are goals, not measured results.
- **Fast binaries:** a fully verified, self-hosted O3 backend, described as competitive with LLVM O3.

The repository ships three artifacts that interlock:

| Folder | What it is |
|---|---|
| `rattle/` | The language, self-hosting compiler, program logic and standard library |
| `antt/` | AnTT, the dependent type theory and proof assistant in which contracts and proofs are written (implemented in Rust) |
| `x86-model/` | A formal model of x86 processors (x86-TSO) and Linux processes, in both Lean and AnTT |

Functions carry `requires` / `ensures` contracts written in AnTT. The README's example is a `Vec` accessor: once the caller proves the index is in bounds, the bounds check disappears. The compiler front end (source → MIR) currently has no formal semantics and is therefore *trusted*; the verified back end carries proofs from MIR down to the x86 executable. The compiler itself is written in Rattle and bootstraps from AnTT — **four to six hours on 12 cores and 32 GB of RAM**, needing rustup and Bazel; about 45 minutes to rebootstrap after a compiler edit.

## What has actually been proved

- A verified compiler from a small expression language to x86: when Linux loads the bytes it emits, they print what the interpreter returns.
- A verified **zlib** that, in the preliminary benchmark, decompresses whole files about **1.5x faster than libdeflate** — three implementations meeting the same 500-line specification, inline AVX-512 assembly included.
- A verified ray tracer, proved from the rendering equation over real numbers down to floating point, SIMD and threads.
- **AnTT:** over **230,000 Mathlib theorems** translated and rechecked; an existing Lean proof of the Generalized Riemann Hypothesis (built on Levent Alpöge's work with Claude) translated into 1.4 GB of AnTT proof terms and checked — Anthropic notes it has not been peer-reviewed.
- **x86 model:** the Lean version is executable and boots Linux from reset to a shell on four processors, running GCC, Python, Java with its JIT, nginx, Doom, and Lean itself.
- A `skills/` folder with Agent Skills, so Claude or another model can use the toolchain directly.

## The limits Anthropic writes down itself

The README opens with *"Research preview. Not maintained and not accepting contributions"* and a warning that Rattle is not security audited. The threat model is unusually candid:

- **AnTT's kernel and elaborator are new, and no person has read the kernel line by line.** AnTT is currently unverified.
- Known holes: stale caches once let a false contract pass; custom axioms can be misread; editing files mid-build can verify old text.
- The front end is "best effort" and silently miscompiles some programs. An AI-agent audit found dozens of bugs in the front end, FFI and contracts — some still open and unlisted.
- The x86/Linux model is tested, not proved to match real hardware; assumptions are not checked at run time.
- Only x86-64 Linux without glibc; Bazel monorepo, no package registry; the shipped `rattle` binary statically links AnTT and musl and is itself unverified.

## Three bugs in a verified parser

On December 18–19, compiler developer Modestas Valauskas published [three bugs](https://modulovalue.com/blog/bugs-in-a-verified-parser/) in Rattle's syntax, each with a control program that differs by a few tokens:

- A hint attribute (`#[allow(unreachable_patterns)]`) before a `'a'` char literal is rejected in a `match`; with `1` instead it passes.
- `trait Shown: spec {}` is rejected; adding `Sized` after `spec` makes it pass.
- A target clause `for "x86-64-v3"` after an `impl Copy` return type is rejected; `ensures` in the same position passes.

His point is the important one: the parser is proved to match its specification, but the specification is a program that says something slightly different from what its authors intended. Formal verification proves the parser does what the spec says — not that the spec says what you meant.

## Why it matters

If LLMs write most of the code, human line-by-line review stops scaling. Rattle bets on the opposite contract: humans write the small set of `requires`/`ensures` contracts, agents fill in proofs, and a bad proof simply does not compile. The deterministic yes/no feedback is also a tempting reward signal for training coding models.

Today it is a research preview: the 10x and 100 ms numbers are goals, bootstrap takes hours, the kernel is unread, and the parser has bugs. But the direction — proofs as a first-class build artifact, proof assistants designed to be driven by agents — is the most concrete bet yet that the next generation of programming languages is designed for machines writing code, not humans reading it.

## Sources

- GitHub, `anthropics/rattle` — README and `rattle/docs/THREAT_MODEL.md`: https://github.com/anthropics/rattle (accessed 2026-12-19)
- Modestas Valauskas, "Three bugs in Anthropic's verified Rattle parser" (December 18–19, 2026): https://modulovalue.com/blog/bugs-in-a-verified-parser/
- GitHub API repository metadata, queried 2026-12-19
