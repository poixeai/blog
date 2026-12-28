---
title: "GPT-6.2 Astra vs Claude Fable 5.2 at chess: a 2100-rated human won 3–2 and 5–0, and Fable broke the rules in every game"
pubDatetime: 2026-12-28T16:15:00Z
modDatetime: 2026-12-28T16:15:00Z
description: "A rusted 2100 FIDE player hand-wrote a UCI bridge and played ten rated-style games against GPT-6.2 Astra (xhigh) and Claude Fable 5.2 (high), Nov 18 – Dec 5, 2026. Astra lost 2–3 with one illegal move; Fable lost 0–5 and produced an illegal or non-UCI move in every single game. What the PGN shows, and what the models said when asked to analyse their own losses."
tags: [llm-benchmark, chess, gpt-6-2-astra, claude-fable-5-2, model-test]
draft: false
ogImage: "../../../assets/images/blog/astra-6-2-fable-5-2-chess-cover.jpg"
---

![Two men playing chess in the Jardin du Luxembourg, Paris](../../../assets/images/blog/astra-6-2-fable-5-2-chess-cover.jpg)

*The human side of the experiment. Photo: Jorge Royan, Jardin du Luxembourg, CC BY-SA 3.0, via Wikimedia Commons.*

A software engineer who calls himself "rusty ~2100 FIDE classical, ~2300 blitz" wanted to know whether LLMs are intelligent. He picked chess because the rules are simple and verifiable, wrote the glue code by hand — a Python UCI "engine" fed into a chess GUI, with litellm talking to the providers — and played ten 2-hour games between **18 November and 5 December 2026**. Five against **GPT-6.2 Astra** at `xhigh` reasoning, five against **Claude Fable 5.2** at `high`.

He won 3–2 against Astra and 5–0 against Fable. The games and his annotations are public as a lichess study, so the scoreboard is checkable rather than a screenshot from a launch event.

![The write-up's "Dramatis Personae" section listing the three players](../../../assets/images/blog/astra-6-2-fable-5-2-chess-2.png)

*The author's own cast list, from the write-up. Screenshot of alexandershov.github.io, 2026-12-28.*

## The ten games

| # | Date | White | Black | Result | How it ended | Opening |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | 2026-11-18 | Astra 6.2 xhigh | author | 1–0 | resignation (no tag) | Ruy Lopez, Anti-Marshall |
| A2 | 2026-11-18 | author | Astra 6.2 xhigh | 1–0 | mate | Evans Gambit |
| A3 | 2026-11-28 | Astra 6.2 xhigh | author | 1–0 | mate | Ruy Lopez, Anti-Marshall |
| A4 | 2026-11-28 | author | Astra 6.2 xhigh | 1–0 | mate | Evans Gambit |
| A5 | 2026-12-05 | Astra 6.2 xhigh | author | 0–1 | illegal move | Ruy Lopez, Anti-Marshall |
| F1 | 2026-11-20 | Fable 5.2 high | author | 0–1 | illegal move | Ruy Lopez, Marshall Attack |
| F2 | 2026-11-20 | author | Fable 5.2 high | 1–0 | illegal move | Evans Gambit |
| F3 | 2026-11-21 | Fable 5.2 high | author | 0–1 | mate | Marshall Attack |
| F4 | 2026-11-21 | author | Fable 5.2 high | 1–0 | mate | Two Knights, Polerio |
| F5 | 2026-11-23 | Fable 5.2 high | author | 0–1 | mate | Sicilian, Kan |

Source: the lichess study PGN (`lichess.org/api/study/b8kefT7u.pgn`), read 2026-12-28. Time control was `40/7200+1` — two hours for 40 moves, effectively no clock pressure. The prompt asked for the move in UCI only, because the output went straight into a UCI-speaking GUI.

## Astra: one illegal move in five games, but real blunders

The author rates Astra at roughly **1900 FIDE classical** — a strong club player who knows theory for 20 moves ("both models played fantastic in the early opening"), then gets uneven. Game 3 was, in his words, a game where he "had no chance" after one mistake on move 18. Game 4 swung the other way: Astra blundered mate, the human missed it, Astra blundered the same mate again, and this time it was played. Its only rules violation in five games was `69.Kf4` in game 5 — an illegal king move in a lost position.

His summary of the split is the interesting part: Astra plays better chess than it writes software. "I'm yet to see a software project done by unsupervised Astra that makes me say wow," he writes, "but it did produce an almost perfect chess game." He also checked for tool use in the transcripts and reports none.

## Fable: illegal or non-UCI output in every game

Fable 5.2 is estimated at **under 1000 FIDE**, not because it doesn't know openings — it reproduced 20 moves of Marshall theory — but because every game ended with a rules violation or a collapse:

- **Verbose first move.** Asked for UCI, it answered `e2e4` followed by a paragraph explaining that "this is the starting position, so there is no single provably best move" — which crashed the GUI until the prompt was tightened.
- **Wrong square.** Game 1 ended with `g1` instead of `f2g1`. Game 2 ended with `e8d7` after `Re8+`, when the king was on c8.
- **Self-correction in the output.** Game 3: `f4e3 Wait, that is not a legal move for White — correcting: e3f4`.
- **Ghost pieces.** Game 4, move 39: `f8f8` (moving a piece to its own square, with nothing on f8), then `a8f8` twice (a rook jumping over its own bishop) before settling on `39...Bd7`.
- His observation: "Fable struggled with following the UCI format mostly in bad positions."

## The post-game analysis is worse than the play

Both models were asked to annotate the games afterwards, with Stockfish as the reference. The write-up's verdict is blunt: they "just don't understand what's important and what's irrelevant" and say it with total confidence.

- Fable, analysing the position after `46...Re8` where it had **mate in one**: "With your connected passed pawns, White is clearly better and probably winning."
- Fable on its own loss: "`24...Re2??` was the decisive mistake" — a position where it was about to be mated in one.
- Fable recommending `18...O-O` as "safer": it loses the queen to `19.Bh7+`.
- Astra naming `69.Kf4+` "a *discovered check*" — it is an illegal move, not a check.

In other words, the moves were bad, and the explanations were worse: the model that could not see mate in one narrated its own game confidently and pointed at the wrong move.

## The glue code cost more than expected

He wrote the UCI engine in Python by hand, deliberately without an LLM coding assistant ("writing code by hand is not so bad! It's fun!"), and used **litellm** for the two provider APIs. His notes on litellm, which are worth reading before you put it in a loop:

- Every `import litellm` makes an HTTP request to fetch the hosted model cost map — visible as roughly a second of startup latency. The fix (an environment variable) exists, but with `litellm==1.109.0` disabling that map made **Fable 5.2 stop supporting `xhigh`** reasoning effort, which is why Fable ran at `high`.
- `litellm` + Astra 6.2 does not pass `xhigh` on the Chat Completions API but does on the Responses API, while the vanilla OpenAI API accepts it on both.
- Installing it pulls in ~60 transitive dependencies (boto3 among them); the lighter `litellm-core` still pulls ~50.
- Cost: Fable at `max` effort cost "several dollars on six moves", so the match ran at `high`.

## What this is really a test of

Chess is a loop with a hard validator: a move is legal or it isn't, and the board state is the only state that matters. Fable lost five games to a self-described rusty human mostly by emitting strings a UCI parser cannot execute — in a position it often understood for 20 moves. Any agent that hands a model a machine-readable action and trusts it back has the same problem, just with a less obvious validator.

If you want to reproduce the setup, both models are on Poixe AI under the IDs `gpt-6.2-astra` and `claude-fable-5-2` — one key, 8 折 against vendor list price, $5 minimum top-up:

| Per 1M tokens (official list) | GPT-6.2 Astra | Claude Fable 5.2 | Poixe at 8 折 |
| --- | --- | --- | --- |
| Input | $8.00 | $8.00 | $6.40 |
| Cached input | $0.40 | $0.20 | $0.32 / $0.16 |
| Output | $40.00 | $40.00 | $32.00 |

Prices read from Poixe's price feed on 2026-12-28. The author used the official OpenAI and Anthropic APIs directly, so this isn't a relay comparison — it is just the cheapest way to rerun his ten games.

## Sources

- Write-up: "Playing Chess with Astra and Fable" — https://alexandershov.github.io/playing-chess-with-astra-and-fable/
- Lichess study "LLMs" (10 games, annotated by the author) — https://lichess.org/study/b8kefT7u · PGN: https://lichess.org/api/study/b8kefT7u.pgn
- Photo: Jorge Royan, "Playing chess at the Jardins du Luxembourg", CC BY-SA 3.0 — https://commons.wikimedia.org/wiki/File:Paris_-_Playing_chess_at_the_Jardins_du_Luxembourg_-_2955.jpg
- Poixe AI pricing: https://poixe.com/pricing (feed: https://backend.poixe.com/api/tool/price_v2, queried 2026-12-28)
