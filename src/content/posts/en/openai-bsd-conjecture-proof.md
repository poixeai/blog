---
title: "OpenAI claims a proof of the BSD rank conjecture: 893 pages, a Lean formalization, and no outside check yet"
pubDatetime: 2026-12-20T02:40:00Z
modDatetime: 2026-12-20T02:40:00Z
description: "OpenAI's math repo added four manuscripts on December 19, 2026 claiming the rank equality in the Birch and Swinnerton-Dyer conjecture, one of the seven Millennium Prize problems. The main paper runs 893 pages, Lean covers the main theorem, and no one outside OpenAI has checked it yet."
tags: [ai-research, math, openai, lean, news]
draft: false
ogImage: "../../../assets/images/blog/openai-bsd-conjecture-cover.png"
---

![First page of OpenAI's paper on the Birch and Swinnerton-Dyer rank conjecture](../../../assets/images/blog/openai-bsd-conjecture-cover.png)

*Page 1 of the family 386 main paper: abstract and Theorem 1.1. Screenshot of the PDF in openai/math.*

On December 19, 2026, OpenAI's public [openai/math](https://github.com/openai/math) repository added four manuscripts on the Birch and Swinnerton-Dyer conjecture, one of the seven $1 million Millennium Prize problems. The main paper's Theorem 1.1 states: for every elliptic curve E over ℚ, the rank of E(ℚ) equals the order of vanishing of L(E,s) at s = 1.

Sam Altman linked the paper on X the next morning. The repository now has 21.5k stars.

## What the BSD conjecture says

Take an elliptic curve over the rationals, say y² = x³ − 2x. Its rational points form a finitely generated group, and its rank r is the number of independent points. Separately, count solutions modulo each prime p to build the L-function L(E,s), and look at the order of its zero at s = 1. Birch and Swinnerton-Dyer conjectured that these two numbers are equal.

The Clay Institute's official problem statement, written by Andrew Wiles, puts it as L(C,s) = c(s−1)^r + higher order terms with c ≠ 0 and r = rank(C(Q)). A remark on the same page gives a refined version that predicts the leading coefficient c from the Tate–Shafarevich group, the regulator, periods and Tamagawa numbers.

## What OpenAI posted

| Manuscript | Pages | Claim |
| --- | --- | --- |
| On the Birch and Swinnerton-Dyer Conjecture for elliptic curves over ℚ | 893 | rank E(ℚ) = ord<sub>s=1</sub> L(E,s) for every E/ℚ |
| Finiteness of Tate–Shafarevich groups of abelian varieties over number fields | 602 | Sha is finite for abelian varieties over number fields |
| The Riemann hypothesis for elliptic curves over ℚ and their symmetric powers | 985 | RH for these curves and their symmetric powers |
| The Tate conjecture for divisors in positive characteristic | 79 | The divisor Tate conjecture in positive characteristic |

That is 2,559 pages in total. `history.md` dates the batch December 19, 2026 and files it as family 386. The merge commit `8213450` landed at 00:37 UTC on December 20; pull request #10 merged at 01:19 UTC and touched 23,659 files, with 23,600 of the 23,624 new files being Lean source.

## What the Lean proof covers

OpenAI's formalization guide for family 386 (`lean/docs/386.md`) lists what Lean checks:

- The rank equality for every elliptic curve over ℚ.
- Finiteness of Sha for abelian varieties over number fields, with a separate theorem for elliptic curves over ℚ.
- The Riemann hypothesis for elliptic curves over ℚ, proved as part of the rank argument.
- Over global function fields, the full BSD formula, including the predicted leading coefficient.
- The divisor Tate conjecture for smooth projective schemes of dimension at most two over finite fields.

Outside the formalization: the extension to higher symmetric powers, and the Tate conjecture in arbitrary dimension. The guide links six Comparator statements.

There is one limit worth quoting from the paper itself: "We do not determine c<sub>r<sub>alg</sub></sub> in general." The refined formula for the leading coefficient is not settled in general; an earlier paper from October 7 covers corank zero and one.

## What is not verified yet

- No peer review, and as of publication no outside mathematician had publicly assessed the claim.
- The pull request author wrote: "I did not run Lean or Comparator locally." They compared the theorem headers of all six Comparator statements after normalizing whitespace.
- GitHub lists zero check-runs for the merge commit; the repository's only Actions workflow is "Lock pull requests".
- The repository README says the manuscripts come from "an unnamed internal OpenAI model", at an average of three hours of ChatGPT Pro thinking compute per result across about 4,000 posed problems, with roughly 42% of top-line results formalized. It calls them "raw research data, rather than polished academic papers" and warns that "some of the unformalized results could have issues".
- There is precedent for that warning: on October 7, 2026 the repository withdrew three manuscripts after a sign error.
- For comparison, MIT's Andrew Sutherland independently checked OpenAI's Beal conjecture Lean proof (925 modules, all pass) and the family 384 ERH formalization (1,081 modules, 199,784 lines). There is no such outside page for BSD yet.

![The openai/math repository on GitHub](../../../assets/images/blog/openai-bsd-conjecture-2.png)

*openai/math after PR #10 merged, December 20, 2026: the latest commit adds the December 19 manuscripts and Lean formalizations.*

Clay still marks the problem Unsolved; a repository update is not a change in the prize status. If you want to check the claim yourself, start with `history.md` for the batch, `lean/docs/386.md` for the formalization scope, and the Comparator statements it links.

## Sources

- [Merge commit 8213450 — openai/math](https://github.com/openai/math/commit/82134501e62799757b9ca899d24403885c3dd1bf)
- [openai/math history.md — December 19, 2026, family 386](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/history.md)
- [Main paper (PDF, 893 pages)](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/preprints/The-rank-conjecture-of-Birch-and-Swinnerton-Dyer-for-elliptic-curves-over-Q-December-19-2026/paper.pdf)
- [Lean formalization scope — lean/docs/386.md](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/lean/docs/386.md)
- [openai/math README](https://github.com/openai/math/blob/main/README.md)
- [Clay Mathematics Institute — Birch and Swinnerton-Dyer Conjecture](https://claymath.org/millennium/birch-and-swinnerton-dyer-conjecture/)
- [Andrew Sutherland (MIT) — family 384 ERH verification](https://math.mit.edu/~drew/erh/)
- [Our earlier post: AI proof of Beal's conjecture](https://poixeai.github.io/blog/posts/en/openai-beal-conjecture-proof/)
