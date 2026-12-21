---
title: "NVIDIA NOCA open source: five controls that keep computer-use agents inside their task (OSWorld 88.1%)"
pubDatetime: 2026-12-21T10:30:00Z
modDatetime: 2026-12-21T10:30:00Z
description: "NVIDIA-Labs Open Computer Agent (NOCA) is an Apache-2.0 framework that moves authority out of the model: sandbox isolation, credential separation, observation-bound actions, exact-call approvals and evidence-gated completion. How it works, the OSWorld numbers, and how to point it at any OpenAI-compatible endpoint."
tags: [nvidia, noca, computer-use, ai-agents, ai-safety]
draft: false
ogImage: "../../../assets/images/blog/noca-github-cover.png"
---

![NVIDIA/NOCA repository page on GitHub](../../../assets/images/blog/noca-github-cover.png)

*The NVIDIA/NOCA repository page, showing 4.4k stars and 434 forks (checked December 21, 2026). Source: GitHub.*

On December 18, 2026, NVIDIA Research published [Five Controls That Help Keep Computer-Use Agents Within Scope](https://research.nvidia.com/ai-security/five-controls-help-keep-computer-use-agents-within-scope), a post about a project most agent builders have not looked at yet: **NVIDIA-Labs Open Computer Agent (NOCA)**, an Apache-2.0 research framework on [GitHub](https://github.com/NVIDIA/NOCA) with a paper on [arXiv](https://arxiv.org/abs/2612.29645).

The premise fits in one sentence: the model proposes plans, actions and completion claims, and deterministic code outside the model decides what actually happens.

That is a different bet from most agent stacks, which rely on the model to know when to stop. It is also the reason the repo already has 4.4k stars.

| | |
|---|---|
| Project | NVIDIA-Labs Open Computer Agent (NOCA) |
| License | Apache 2.0 |
| Repo | github.com/NVIDIA/NOCA (v0.0.1, Dec 16, 2026) |
| Paper | arXiv 2612.29645 (preview PDF in repo) |
| What it drives | Desktop, browser and terminal on a separate target machine |
| Modes | Native, Codex, Lite |
| Models bundled | None — bring an OpenAI-compatible endpoint |

## The problem it is built around

A computer-use agent works through the same screen a person uses: desktop apps, a browser, a shell. That is what makes it useful for tools with no API. It also means the agent acts with your account's authority while reading pages, documents and emails that anyone can write.

NVIDIA frames the risk in three parts:

- **Bounded authority.** If the agent is misled or compromised, the damage should stay inside the task's scope.
- **Intended effects only.** An action should run once, as intended, and be recorded.
- **Verifiable outcomes.** "Done" should come with evidence, not a model's say-so.

A better model does not close these gaps on its own, because they live at the boundary between the model and the machine: stale screenshots, dropped connections, unproven success claims.

## Three domains, credentials kept apart

NOCA splits a deployment into a host, an OpenShell sandbox and a target machine.

- **Host** runs the CLI and the OpenShell gateway, the model router, and a relay for MCP tools and file transfers. Provider keys, tool credentials and SSH logins stay here.
- **Sandbox** runs the agent loop (Python, built on Pydantic AI) and keeps the task record. It holds only a certificate and bearer token for the target's controllers.
- **Target** runs three HTTPS controllers — computer on port 8000, browser on 8001, terminal on 8002 — and holds its own TLS keys and token verifiers.

The sandbox reaches models only through the host router and reaches the target only through authenticated controllers. A compromised sandbox does not inherit your API key.

![NOCA architecture: host, OpenShell sandbox and target](../../../assets/images/blog/noca-architecture.png)

*NOCA's three-domain architecture. Each domain holds only the credentials listed at its base. Source: NVIDIA Research.*

## The five controls

1. **Separation of authority.** Keys never enter the sandbox, relayed tool calls and approvals are signed and bound to their arguments, and a sandbox can call only its own target with network egress on a declared allowlist.
2. **Observation-bound actions.** Each desktop observation gets an identity and version; actions carry them. Before execution the controller checks focus, geometry and occlusion. If the screen changed since the observation, the action is refused and the agent looks again. This is optimistic concurrency control for a GUI.
3. **Reconciliation instead of replay.** In-flight actions are recorded before dispatch. After an interruption, an action with an unknown outcome is resolved from fresh observations — or escalated to a person — rather than retried. That stops the double form submission or double file transfer.
4. **Exact-call approvals.** An approval is tied to the exact call and its arguments, including the observation it came from. Approvals are single-use for host-relayed tools, and pending approvals are invalidated if the target changed while a task was paused.
5. **Evidence-gated completion.** A planner breaks the request into a typed plan with requirements; an assessor model marks each one. The runtime accepts success only when every satisfied requirement cites an observation recorded during the run and no action has an unresolved outcome.

The post is honest about the last one: the check verifies that a citation is *eligible*, not that it is *relevant*. Whether a screenshot actually proves a requirement is still the assessor's call.

## What it does not fix

NVIDIA lists two limits that matter more than the marketing part:

- **The agent inherits the target account's permissions.** Controllers act through a user session, so the agent has that account's full access regardless of the task. A command can run through the terminal controller or through a terminal opened by desktop input; data can leave through a browser, a shell or the clipboard. Scope has to be enforced where the effects happen.
- **Which controls apply depends on the entry point.** OpenShell, the host and the controllers enforce their part for every sandboxed path, but the native runtime is what adds approvals, reconciliation and evidence-gated completion. An agent driving the same controllers through another entry point runs without them.

There are also no security scores yet. The post describes an evaluation method that measures both task completion and what an adversary can do in the same session, then says the experiments are ongoing. The numbers below are capability results.

## The benchmark table

| Benchmark | Model | Tasks | Metric | Result |
|---|---|---|---|---|
| OSWorld 1.0 | Claude Opus 5.5 | 360 | Full success (partial credit) | 88.1% (90.8%) |
| OSWorld 2.1 | Claude Opus 5.5 | 108 | Full success (partial credit) | 44.4% (83.0%) |
| WebArena-Verified | Claude Opus 5.5 | 678 of 812 | Pass rate | 76.4% |
| MyPCBench | Claude Opus 4.8 | 184 | Perfect tasks | 63.6% |
| MyPCBench | GPT-5.6-sol | 184 | Perfect tasks | 60.3% |
| WeaveBench | Claude Opus 4.7 | 114 | Pass rate (score ≥ 0.80) | 42.1% |

Read the fine print: NOCA's task runtime with observation-bound actions and evidence-gated completion, one attempt per task, no best-of-N, graded by each benchmark's own evaluator. And switching to OSWorld 2.1 drops full success from 88.1% to 44.4% — the newer suite is much harder.

## Running it against your own model endpoint

The quickstart covers Linux (amd64/arm64) and Apple Silicon macOS. You need Docker, Cosign, and Multipass if you want a VM target. Then:

```bash
noca gateway start
noca router provider create --name poixe --type local \
  --base-url https://api.poixe.com --api-key-env POIXE_API_KEY
noca router route add --alias noca/planning --provider poixe \
  --model '<planning-model-id>' --timeout 600
noca router route add --alias noca/general --provider poixe \
  --model '<vision-model-id>' --timeout 600
noca router start
noca vm create
noca sandbox create
```

Three things trip people up here:

- **Use `--type local`, not `--type openai`, for an OpenAI-compatible gateway.** The docs say to pass the endpoint *origin*; the router appends `/v1/chat/completions` itself. Put `/v1` in `--base-url` and requests go to `/v1/v1/...`.
- **Both routes need Chat Completions and forced tool calls.** The `noca/general` model must also accept screenshots. One model can fill both aliases if it does all of that.
- **Codex mode needs `/v1/responses`.** A Chat Completions-only upstream is not enough. Native mode uses Chat Completions; planning and final assessment share one model configuration, execution can be set separately.

The router listens on port 8090, bound to 127.0.0.1, and the sandbox reaches it at `host.openshell.internal:8090/v1`. `noca router probe <sandbox>` checks the chain end to end.

For a test run, any OpenAI-compatible endpoint works — including [Poixe AI](https://poixe.com)'s, which exposes a single `/v1` base URL with multiple vision-capable models, so planning and screenshot duty can share one key. See the [docs](https://docs.poixe.com) for model IDs and setup.

NOCA is early: v0.0.1, a research framework, not a product. But the pattern it describes — authority outside the model — is the part of computer-use agents that is going to matter long after the leaderboard numbers move.

## Sources

- [NVIDIA Research — Five Controls That Help Keep Computer-Use Agents Within Scope](https://research.nvidia.com/ai-security/five-controls-help-keep-computer-use-agents-within-scope) (December 18, 2026)
- [GitHub — NVIDIA/NOCA](https://github.com/NVIDIA/NOCA) (Apache 2.0; v0.0.1; star/fork counts checked December 21, 2026)
- [arXiv — NVIDIA-Labs Open Computer Agent (NOCA) whitepaper](https://arxiv.org/abs/2612.29645)
- [NVIDIA NOCA docs — Overview](https://docs.nvidia.com/noca/docs/overview) and [Inference](https://github.com/NVIDIA/NOCA/blob/main/hosted_docs/docs/docs/inference.mdx)
- [NVIDIA NOCA — Quickstart](https://github.com/NVIDIA/NOCA/blob/main/hosted_docs/docs/quickstart/index.mdx)
