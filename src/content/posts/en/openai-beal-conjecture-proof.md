---
title: "AI proof of Beal's conjecture: MIT's Lean check passed, but the paper is a different proof"
pubDatetime: 2026-12-17T13:10:00Z
modDatetime: 2026-12-17T13:10:00Z
description: "OpenAI's math repository posted a 45-page proof of Beal's conjecture, a $1 million problem that implies Fermat's Last Theorem. Andrew Sutherland at MIT checked the accompanying Lean proof — all 925 modules passed — while the written argument remains unreviewed and, by OpenAI's own note, different."
tags: [ai-research, math, openai, lean, news]
draft: false
ogImage: "../../../assets/images/blog/openai-beal-conjecture-cover.png"
---

![Andrew Sutherland's verification page for OpenAI's Lean proof of Beal's conjecture](../../../assets/images/blog/openai-beal-conjecture-cover.png)

*Sutherland's status page, updated December 15, 2026 at 15:21 UTC: all checks finished, all pass.*

On December 14, 2026, OpenAI added a manuscript to its public [openai/math](https://github.com/openai/math) repository titled *Beal's conjecture and primes of order three*. Theorem 1.1 claims to prove Beal's conjecture — a problem open since 1993 with a $1 million prize attached. When the exponents are equal, the statement implies Fermat's Last Theorem, so one proof would settle both.

By the next afternoon, a mathematician at MIT had finished checking the computer-verifiable part. Everything passed. But the computer-checked proof is not the same proof as the written paper, and that distinction is most of the story.

## What Beal's conjecture says

Take three positive whole numbers A, B and C, and three exponents x, y, z all greater than 2. If

**A^x + B^y = C^z**

then A, B and C must share a common prime factor. That's it. The banker and amateur mathematician Andrew Beal formulated it in 1993 and funded the prize through the American Mathematical Society. Set x = y = z and you have Fermat's Last Theorem, proved by Andrew Wiles in 1994. Beal's version lets the three exponents differ, which makes it much less structured.

## What OpenAI posted

The repository's README is unusually candid about what this is:

> "This repository contains mathematical manuscripts and supporting proof artifacts produced by an unnamed internal OpenAI model… In our view, these manuscripts are best understood as a form of raw research data, rather than polished academic papers."

The Beal paper's own README goes further and claims more than the conjecture: it says the paper also solves the Nagell–Ljunggren equation in positive integers and the signed Catalan equation over the rationals. It links a Lean guide tying the Beal statement to Fermat's Last Theorem, plus a computational supplement for the finite searches in the paper.

![openai/math README describing the manuscripts](../../../assets/images/blog/openai-beal-conjecture-2.png)

*The README of openai/math: manuscripts produced by an unnamed internal OpenAI model, 752 of them across 380 families.*

The repo is not a single result. As of this week it lists **752 manuscripts in 380 families**, about 42% of top-level results formalised in Lean, and its 21.4k GitHub stars make it one of the more closely watched places in mathematics right now.

## The check that passed

Andrew Sutherland (MIT) published a [verification page](https://math.mit.edu/~drew/beal) pinned to commit `d8a83e95`, last updated December 15 at 15:21 UTC with the line "All checks have finished" and a state of "all pass".

| What was checked | Result |
|---|---|
| Lean modules | 925 modules, 176,218 lines on top of Mathlib |
| Machine | 192-core AWS (AMD EPYC 9R45), sandboxed with no network |
| Toolchain | Lean v4.34.1, Mathlib `d13f23b7` |
| Kernels | Lean's `leanchecker` and `lean4lean` both accepted all 925 modules |
| Axioms | Only `propext`, `Classical.choice`, `Quot.sound` |
| Statement match | Matches Google DeepMind's Formal Conjectures version |

Fermat's Last Theorem is derived from the Beal statement in one short module, so both share the same axioms and the same check. Sutherland notes on the page that he ran the checks with Claude Code. A kernel replay accepting every module matters because an unfinished formal proof would typically hide behind an extra axiom or a `sorry` placeholder; neither is present.

## The gap: the Lean proof is not the paper

OpenAI's own scope document is explicit: "The Lean proof of Beal's conjecture differs from the proof in the first paper." Sutherland's page says the same thing from the other direction — whether the formal statement says what the papers claim "is a separate question, not settled by these checks."

So the current state is:

- **Claims:** an AI-written 45-page argument that no outside mathematician has publicly reviewed and that has not been peer-reviewed.
- **Formal artifact:** a machine-checked proof of the conjecture's statement, independently rebuilt and accepted by multiple kernels.
- **Prize:** not awarded, and not close. AMS rules require a refereed publication and at least two years of wide acceptance before the committee considers it.

There is also an obvious question about who gets credit. OpenAI pre-empts it in the README: "We defer to the math community completely on matters of credit, precedence, and concurrent work."

## Why it still matters

A machine-checked proof is a different kind of claim from a preprint. If the Lean statement is the conjecture, then somewhere in those 176,218 lines is a complete, verified proof of it — even if the human-readable route is still unread. That is a strange state of affairs that mathematics has not had to reason about at this scale before: the formal proof and the explanatory proof can come apart, and the formal one can be right while the paper is wrong (or merely different).

For anyone following AI research, the practical takeaway is to read the verification page, not the headline. "AI proves a $1M problem" is a claim about a paper. "925 Lean modules pass independent kernel checks" is a claim about a file — and only the second one can be verified today.

## Sources

- [openai/math repository](https://github.com/openai/math) and [README](https://github.com/openai/math/blob/main/README.md)
- [Beal's conjecture and primes of order three — preprint README](https://github.com/openai/math/blob/main/preprints/Beals-conjecture-and-primes-of-order-three-December-14-2026/README.md)
- [Andrew Sutherland (MIT): Beal's conjecture and Fermat's Last Theorem — verification status](https://math.mit.edu/~drew/beal)
- [OpenAI scope document for family 385](https://github.com/openai/math/blob/main/lean/docs/385.md)
- [The Parameter: OpenAI's Beal conjecture proof passes an independent Lean check](https://theparameter.ai/a/openai-beal-conjecture-lean-check)
- [AMS Beal Prize rules](https://www.ams.org/programs/prizes-awards/ams-prizes/beal)
