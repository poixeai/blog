---
title: "Anonymous GitHub account drops 18.16 million lines of Lean claiming Langlands reciprocity for GLₙ and the Grand Riemann Hypothesis"
pubDatetime: 2026-12-29T14:30:00Z
modDatetime: 2026-12-29T14:30:00Z
description: "On December 29, 2026, a GitHub account with no other activity published constantterm/gln: 129,496 Lean files, 18,164,373 lines, claiming Langlands reciprocity for GLₙ over number fields and the Grand Riemann Hypothesis. MIT's Andrew Sutherland reports 4 of 8 checks passed, 2 still running, 2 gave no verdict. No paper, no named author."
tags: [math, lean, ai-research, news]
draft: false
ogImage: "../../../assets/images/blog/anonymous-lean-langlands-cover.png"
---

![The constantterm/gln repository on GitHub](../../../assets/images/blog/anonymous-lean-langlands-cover.png)

*github.com/constantterm/gln on December 29, 2026: two commits, Lean 100%, 267 stars and 31 forks when this was written.*

On December 29, 2026, a GitHub account named **constantterm**, with no other public activity, published a repository called [gln](https://github.com/constantterm/gln). It holds **129,496 Lean files and 18,164,373 lines**, two commits, an Apache-2.0 license, and a README that fits in three lines. The README is signed "anonymous" and dated `12/25/66–12/25/26`. It says proofs of "Langlands reciprocity, Ramanujan, Selberg, etc. for GL_n over number fields, algebraicity of λ = 1/4 Maass forms, grand Riemann, Riemann and automorphy for motives, Fontaine–Mazur for abelian varieties, etc." are in `Challenge.lean`.

There is no paper, no proof outline, no author name, and no statement about which model, if any, produced the code.

## What the checks say so far

Andrew V. Sutherland (MIT) has a verification page for the library at [math.mit.edu/~drew/gln](https://math.mit.edu/~drew/gln/). It was last updated 2026-12-29 06:34 UTC and lists eight independent checks:

| Check | Result | Detail |
| --- | --- | --- |
| challenge export | pass | exit 0, 28 Dec 19:19 UTC |
| con-leche --compare | pass | exit 0, 28 Dec 19:29 UTC |
| nanoda | pass | exit 0, 28 Dec 21:01 UTC |
| con-leche | pass | exit 0, 28 Dec 19:29 UTC |
| comparator | running | started 28 Dec 19:22 UTC |
| Lean paranoid | running | started 28 Dec 19:22 UTC |
| con-ron --compare | no verdict | export too large |
| con-ron | no verdict | export too large |

At 06:18 UTC the comparator's Lean kernel was using 105 GB and the paranoid kernel 131 GB, both steady, on a fresh 1.5 TB AWS instance with 1,154 GB still free. Sutherland builds the library on a separate machine with its network cut and checks the export on a fresh machine that never receives the sources.

con-ron did not reject anything: it ran out of room. The solution export is **99.7 GB and 1,714,615,667 lines**, and con-ron stops with `arena: expr constructor at capacity`. Run on prefixes of the export, it accepted the first 1,071,000,000 lines (61.3 GB), which covers 1,598,150 of 2,314,919 declarations — about 69%. Checking the rest would need the export split into smaller pieces, which has not been done.

![Sutherland's verification page for constantterm/gln](../../../assets/images/blog/anonymous-lean-langlands-2.png)

*Sutherland's page at 06:34 UTC on December 29: 4 of 8 checks passed, 2 running, 2 no verdict.*

## What the library claims

Sutherland's page lists the 29 theorems in the `Results` namespace from the author's `comparator.json`. The full challenge covers **3,858 theorems**: those 29 plus 3,829 auxiliary ones the definitions depend on. Everything the statements need on top of Mathlib is defined in `Challenge.lean` in **37,779 lines**. Only three axioms are allowed: `propext`, `Classical.choice` and `Quot.sound`.

| Theorem | Line in Challenge.lean | Claim |
| --- | --- | --- |
| `Results.grandRiemann` | 37,736 | `riemann_hypothesis_standard_and_pairs` and `riemann_hypothesis_automorphic_and_sato_tate` |
| `Results.section_conjecture_theorem` | 37,699 | a conjunction of 62 clauses |
| `Results.riemann_hypothesis_automorphic_and_sato_tate` | 37,664 | a conjunction of 16 clauses |
| `Results.functoriality_all_representations` | 37,658 | a conjunction of 12 clauses |
| `Results.ramanujan_selberg` | 37,630 | a conjunction of 6 clauses |
| `Results.p_curvature_theorem` | 37,725 | a conjunction of 12 clauses |

The `Results.grandRiemann` theorem, as the table shows, is the conjunction of two other statements in the same file. The rest of the 29 include `hasse_weil_smooth_proper`, `weight_monodromy_theorem`, `weights_zero_one_iff_abelian_varieties`, and the two directions `galois_to_automorphic` and `automorphic_to_galois`.

## What the checks do not show

Sutherland writes the limit plainly: the statements checked are the author's, and "whether they say what their names suggest is a separate question, which these checks do not answer." The 37,779 lines of definitions are where that question lives — nobody has read them end to end.

One more timing detail: Sutherland's build machine was terminated at 28 Dec 18:58 UTC and the check machine created at 18:59 UTC, while the repository became public at 06:10 UTC on 29 December. A copy of the library reached him before the public release.

The 18-million-line drop also lands at the end of a year of very large Lean libraries:

| Release | Files / lines | Claim | Status |
| --- | --- | --- | --- |
| Levent Alpöge, 20 Nov 2026 | 175,187 files / 17,374,215 lines | Riemann Hypothesis and GRH for Dirichlet L-functions | certified by the Lean FRO and Mathlib Initiative on 21 Nov |
| OpenAI math repo, 19 Dec 2026 | ~23,600 new Lean files | BSD rank conjecture, 893-page main paper | no outside check yet |
| anonymous `constantterm/gln`, 29 Dec 2026 | 129,496 files / 18,164,373 lines | Langlands reciprocity for GLₙ, grand Riemann | 4 of 8 checks passed, 2 running |

For the first row the author was named, a paper existed, and the proof was found with Anthropic's Claude. The third row has none of that. On the Lean forum, according to the [Post-Cutoff record](https://postcutoff.com/e/2026-12-29-anonymous-lean-langlands-reciprocity-gln-grand-riemann-hypothesis), Peter Scholze posted the link with the words "Things are proved now", and Kevin Buzzard noted the result covers GLₙ only.

There is already AI-written commentary on the library. Joseph Shunia posted a 35-page exposition on [Hexagon](https://hexagonmath.org/2612.11294v1) (2612.11294), tagged "Primarily AI-generated text · Human understanding: no parts"; its provenance statement says Google's Gemini Neon produced a preliminary reconstruction from the Lean sources and OpenAI's Codex traced dependencies and drafted the manuscript. A second paper (2612.11276) applies the same theorems to modularity of elliptic curves over number fields. Neither is an independent verification.

## How to look for yourself

Sutherland's page publishes the export as `Results-solution.ndjson.zst` (12.2 GB compressed) with sha256 hashes, the hashes of `Challenge.lean` and `comparator.json`, and the exact commands. It also notes that the checks were run with Claude Code. If you want to read the claim rather than rerun it, start with `Challenge.lean`, then the 29 `Results.*` statements and the definitions they sit on.

## Sources

- [Andrew Sutherland (MIT) — Verification files for Lean proofs of Langlands reciprocity for GLn and related results](https://math.mit.edu/~drew/gln/)
- [GitHub — constantterm/gln](https://github.com/constantterm/gln)
- [GitHub — constantterm/gln README](https://github.com/constantterm/gln/blob/main/README.md)
- [Lean FRO and Mathlib Initiative — joint statement on the Riemann Hypothesis verification, 21 November 2026](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/)
- [Andrew Sutherland — RH Lean proof verification files](https://math.mit.edu/~drew/grh)
- [Hexagon 2612.11294 — The anonymous proof of the Grand Riemann hypothesis](https://hexagonmath.org/2612.11294v1)
- [Hexagon 2612.11276 — Modularity of elliptic curves over number fields from the anonymous GLₙ theorems](https://hexagonmath.org/2612.11276v1)
- [Post-Cutoff — Somebody without a name claims to have reached one of the great goals of mathematics](https://postcutoff.com/e/2026-12-29-anonymous-lean-langlands-reciprocity-gln-grand-riemann-hypothesis)
- [Our earlier post: OpenAI claims a proof of the BSD rank conjecture](https://poixeai.github.io/blog/posts/en/openai-bsd-conjecture-proof/)
