---
title: "Anthropic's 222 Claude-written cryptography notes: what's inside and the 10 claims reviewers say overreach (2026)"
pubDatetime: 2026-12-28T04:13:00Z
modDatetime: 2026-12-28T04:13:00Z
description: "One commit, 222 numbered notes, every one bylined 'By Claude'. What the anthropics/crypto-notes repository actually contains, the claims about ML-DSA, Bitcoin and graph isomorphism, and the audit that listed its ten worst cases."
tags: [anthropic, claude, cryptography, research, open-source]
draft: false
ogImage: "../../../assets/images/blog/anthropic-222-crypto-notes-cover.png"
---

![The anthropics/crypto-notes GitHub repository: 2.7k stars, 638 forks, one 'Initial release' commit by claude, 81.6% Lean](../../../assets/images/blog/anthropic-222-crypto-notes-cover.png)

*The repository on 2026-12-28: one commit, 2.7k stars, 638 forks, 81.6% Lean. Screenshot: github.com/anthropics/crypto-notes.*

On 22 December 2026, Anthropic pushed a repository called `anthropics/crypto-notes` in a single commit titled "Initial release". The commit author is an account named `claude`. The repo holds **222 numbered notes** (`notes/000001` through `notes/000222`), every one credited to Claude, and nothing else from a human. There was no blog post, no press release, and the README is one paragraph: rough notes and working ideas, presented "as is", and "pull requests and issues will not be accepted."

Six days later it had 2,706 stars and 638 forks, and cryptographers were still arguing about how much of it is real.

## What's in the box

| Item | Detail |
|---|---|
| Notes | 222 numbered folders, 000001–000222 (plus a readme) |
| Per note | README, a PDF paper, a `lean/` folder, sometimes Rust, C, assembly or Python |
| Shared tooling | `tools/` — axiom lists, two independent proof checkers, mutation tests, timing-leak tests |
| Repo size | about 2.7 GB, roughly 193,000 files (OfficeChai) |
| Languages | Lean 81.6%, Python 5.4%, Rust 4.6%, Assembly 2.7% |
| Licence | MIT or CC0 1.0, dual |
| GitHub, 2026-12-28 | 2,706 stars, 638 forks, 0 issues open, 1 commit |

## The first sixteen notes are for people migrating today

Roughly notes 1–16 are post-quantum engineering: a map of the design space for threshold ML-DSA signatures with 35 worked-out designs, fast implementations of ML-KEM, ML-DSA, FrodoKEM, P-384 and P-521 on x86-64 and Arm, and an ML-DSA implementation whose security proof is stated against the bytes of the compiled binaries rather than the source. One note transcribes 88 cryptographic standards into Lean clause by clause so other projects can prove their code against them.

Two theoretical notes in that stretch are more surprising: note 18 claims public-key encryption from Goldreich's one-way function — "three XORs and an AND gate", with no algebraic trapdoor. Scientific American notes the catch: the keys in note 18 would be at least 2^2^2^2^42,000 bits long. Note 20 claims an unconditional public-key scheme where using it costs n gates and breaking it costs more than n(log n)^c — the note itself says the gap is "far too small to protect anything."

## Bitcoin, Zcash and a survey of broken schemes

Note 000011 is a 17-chapter review of a proposed Bitcoin post-quantum upgrade that pairs P-521 elliptic-curve signatures with a hash-based backup called SHRINCS. The finding that got picked up: "If they signed only for the ECC leaf and it is disabled, either party can freeze the other's money." It also counts throughput per block — 4,728 payments with today's Taproot outputs, 3,361 through P-521 leaves, 321 through stateless SHRINCS backups — and points to a loophole, first spotted by Luke Childs, that lets a wallet sidestep the proposal's "Tripwire" kill switch. Note 000012 uses Zcash's Tachyon redesign as a stress test for replacing elliptic curves.

Another note counts public-key schemes from three standardization competitions that were later broken: 57% of designs built on disguised or special structure fell, versus 7% of designs built on a plain instance of a well-studied general problem. The note admits hindsight may explain part of the gap.

## The theory: three claims that would be career-defining

Notes 17 to 222 run into complexity theory and pure mathematics. Three headlines:

- **Note 139, "P does not have circuits of linear size."** It claims to disprove a conjecture attributed to Kolmogorov, with a problem in P that needs more than n(log n)^c gates. The best proven lower bound for any problem in P or NP had stood near 3n for about thirty years.
- **Graph isomorphism in n^O(log n) time**, shaving a logarithm off the exponent implied by Babai's quasipolynomial algorithm.
- **A proof of the Aaronson–Ambainis conjecture**, about when quantum computers can get exponential speedups.

The list continues: "No algorithm recognizes the 4-sphere", a proof of the weak Fröberg conjecture, a polynomial inverse theorem for the Gowers U⁴ norm, a counterexample to Wall's D(2) problem, proofs that six Feistel rounds make an ideal cipher, and a bound showing SHA-3's sponge behaves like a random oracle up to the known quantum collision attack. Several notes credit outside work reached independently — Hajiaghayi and JafariRaviz on graph isomorphism, Turturean on Aaronson–Ambainis, MacManus and Vankov on the 4-sphere.

## The pushback: ten worst cases

Symbolic Software, a Paris applied-cryptography firm, went through all 222 notes — papers, LaTeX proofs, soundness reports, Lean statements — and on 23 December published what it called the ten worst cases.

![Symbolic Software's review: 'Here are the ten worst cases in the repository', starting with Note 000007](../../../assets/images/blog/anthropic-222-crypto-notes-2.png)

*Symbolic Software's audit, 2026-12-23, section one: Note 000007.*

The first entry is note 000007, a Lean security proof for ML-DSA stated against compiled x86-64 and AArch64 binaries. Their objection is structural: a cryptographic proof only means something if the reduction it builds is cheaper than attacking the underlying problem. No Lean theorem bounds the running time of these reductions, and the note's own `SOUNDNESS.md` says so. Its polynomial-oracle quantum reduction runs up to 2^165 field multiplications (2^167 for ML-DSA-87), against 2^112 to break MLWE at ML-DSA-44 and 2^165 at ML-DSA-65, and 2^107.6 / 2^159.8 for MSIS. A proof whose reduction costs more than brute force buys nothing. They call the pattern a "verification facade": thousands of lines of passing formal proofs that do not establish the property the title advertises.

The same review flags note 000041, a cipher offering "a thousand rounds" where four rounds fall to linear algebra and chosen-plaintext attacks reach seven, and where the Lean statements never pin a concrete bound on the rounds or block width.

## What Lean does and does not settle

The repository's own tooling README is the most useful sentence in the whole release: formal checks show what a theorem depends on, "but not whether its statement is the right one." If the Lean definition of "circuit" or "P" misses something, the checker will happily verify a theorem that means less than the headline. Every note points to a definitions file, often a few hundred lines, that a human expert has to read. Nobody outside Anthropic has had time to do that for 222 notes, and none of it has been peer reviewed.

Put it in context: on 30 November Anthropic published a quantum algorithm against the lattice math behind ML-KEM and ML-DSA; on 5 December Anthropic and OpenAI jointly said their researchers had found weaknesses in some internet cryptography; on 8 December Anthropic changed its usage policy to bar Claude from developing new attacks on widely used schemes; on 27 December Google added its own cryptanalysis guardrails to Gemini Carbon and Neon. An Anthropic model dropping 222 defensive cryptography notes, while the same company's guardrails refuse cryptanalysis questions, is the shape of December 2026.

## If you just want to check the math yourself

None of this is an API feature — the notes are public files, and the Lean proofs are checked locally. What a relay key gets you is the ability to read, reproduce or extend the arguments with a model that is not subject to your own workspace limits: Claude Opus 5.6 on Poixe AI is $3.20 in / $16.00 out per million tokens (8.0 折 off the $4 / $20 list), Opus 5.5 is the same, and Sonnet 5.6 is $1.60 / $8.00. Expect the labs' guardrails to refuse "help me break X" style prompts on any provider; asking for an explanation of a Lean statement or a proof gap is a different request. The model list on 2026-12-28 held 188 IDs, and Anthropic Messages requests go to `https://api.poixe.com` without a `/v1`.

## Sources

- Repository and README: https://github.com/anthropics/crypto-notes · GitHub REST API (stars, forks, size, 2026-12-28)
- OfficeChai, "Anthropic Quietly Dumps 222 Cryptography Research Notes On GitHub" (2026-12-23): https://officechai.com/ai/anthropic-quietly-dumps-222-cryptography-research-notes-on-github-including-claimed-proofs-of-decades-old-open-problems/
- Symbolic Software, "Making Sense of Anthropic's Crypto Dump" (2026-12-23): https://symbolic.software/blog/2026-12-23-anthropic-crypto-dump/
- Scientific American, "Anthropic turns cryptography on its head with more than 200 new results" (2026-12-23): https://www.scientificamerican.com/article/anthropic-turns-cryptography-on-its-head-with-more-than-200-new-results/
- The Next Web, "Some of Claude's 222 cryptography notes overstate their claims, review says" (2026-12-24): https://thenextweb.com/news/claude-cryptography-notes-review-symbolic-software
- Bitcoin Magazine, "Anthropic's Claude Notes Review Bitcoin Quantum Upgrade" (2026-12-22): https://bitcoinmagazine.com/news/anthropics-claude-publishes-notes
- Poixe AI model list and price table: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 (2026-12-28)
