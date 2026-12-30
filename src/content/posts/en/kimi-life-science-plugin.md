---
title: "Kimi Life Science Plugin: 20 research skills, 10+ biomedical databases, and an API route through Kimi Hosted Agents (December 2026)"
pubDatetime: 2026-12-30T14:20:00Z
modDatetime: 2026-12-30T14:20:00Z
description: "On 30 December 2026 Moonshot launched the Kimi Life Science Plugin in Kimi Work and on Kimi.ai: about 20 research skills and connectors to 10+ biomedical databases including PubMed, ChEMBL, RCSB PDB and AlphaFold DB. It is also live on Kimi Hosted Agents, so it can be attached to an agent through the Kimi API. Plus the open-weights numbers behind the announcement: Benchling's K3 fine-tune went 46.9% to 71.8% on BenchBench-Protocol, Periodic Labs took FrontierXRD from 2.7% to 55.3%, and what the KHA pricing formula does and does not publish."
tags: [kimi, moonshot, api, life-sciences, agents]
draft: false
ogImage: "../../../assets/images/blog/kimi-life-science-plugin-cover.webp"
---

![Kimi Life Science Plugin launch art](../../../assets/images/blog/kimi-life-science-plugin-cover.webp)

*Moonshot's launch artwork for the Kimi Life Science Plugin (kimi.ai/news/open-model-for-science, 30 December 2026).*

**Moonshot shipped a research product, not a model, on 30 December 2026.** The Kimi Life Science Plugin installs into Kimi Work or Kimi.ai, adds about **20 specialised research skills** and connectors to **10+ biomedical databases**, and — per the update note at the top of the launch post — is also live on **Kimi Hosted Agents (KHA)**, which means it can be attached to an agent through the Kimi API. Here is what is in it, how to call it, what the pricing page does and does not say, and the open-weights results Moonshot used to sell the whole idea.

## What is actually in the plugin

The named databases the plugin connects to:

| Database | What it is used for |
|---|---|
| PubMed | biomedical and life sciences literature search |
| Open Targets | target–disease association evidence, scoring, prioritisation |
| ClinicalTrials.gov | trial registrations, phases, status, reported results |
| ChEMBL | chemical structures, bioactivity (IC50, Ki, Kd), medicinal chemistry |
| RCSB PDB | experimentally determined 3D structures |
| AlphaFold DB | predicted protein structures with confidence scores |
| UniProt | sequences, functions, domains, PTM annotations |

The skills come in four groups: bioinformatics and scientific computing (bulk RNA-seq, single-cell and spatial transcriptomics, with access to the researcher's own servers and Slurm clusters); target assessment and structural analysis (3D visualisation through a local ChimeraX install); protein design and screening (BoltzGen, Chai-1, Boltz-2, ESM for de novo design and cross-model structural checks); and scientific visualisation and writing (multi-panel figures formatted to journal guidelines including Nature's, manuscript drafting, reproducible plotting code). Moonshot's demo task was designing protein binders for PD-1 — de novo design, candidate screening, structural cross-checks, then visualisation.

## Installing it

1. Open Kimi Work or visit Kimi.ai.
2. Go to **Plugins → Industry Solutions** and install **Kimi Life Science Plugin**.
3. Type `/` in the prompt box, select **Kimi Life Science**, describe the research task.

That is the whole documented setup. ChimeraX is not bundled — the post says it requires a separate installation.

## The API route: Kimi Hosted Agents

The line that matters for developers is the update note dated 30 December 2026: the plugin is available on Kimi Hosted Agents via the Kimi API, with documentation at `platform.kimi.ai/docs/hosted-agents/plugins`. In KHA a plugin is a bundle of MCP servers and skills that you attach to an agent; official plugins are referenced by `plugin_id` and you cannot pin their version yourself (the platform pins whatever was active when the agent version was created). To see what is published right now:

```bash
curl "https://api.moonshot.ai/v1/plugins?scope=official" \
  --header "Authorization: Bearer $KIMI_API_KEY" \
  --header "kimi-api-version: 2026-09-01-beta"
```

Responses are paginated (`items`, `next_page_token`), and plugins that need third-party credentials get them injected at runtime through a Vault rather than stored in the agent config.

**What it costs is the open question.** KHA bills three things per the pricing doc: sandbox runtime at **$0.02 per hour**, model inference at the selected model's token price, and, for plugins, **requests × the plugin's unit price**. The plugin price table on that page (last modified 8 December 2026) groups finance-oriented official plugins by per-request price, and there is **no Life Science row in it yet** — the launch post publishes no price either. So anybody telling you the plugin is free, or quoting a number, is guessing. Budget the sandbox and inference lines and ask Moonshot for the plugin rate.

## The open-weights half of the announcement

The post is really an argument for open weights, with two partner results as evidence.

**Benchling** (R&D software used by 1,300+ biotech and pharma companies), working with Applied Compute and NVIDIA, post-trained Kimi K3 for two weeks on 2,000 real wet-lab tasks. On **BenchBench-Protocol**, a nine-domain experimental biology evaluation, the score went from **46.9% to 71.8%** — 11.3 percentage points better than Claude Opus 5.5 over the same period.

**Periodic Labs** trained a materials model called Neon on top of Kimi K2.6. On **FrontierXRD** (134 real samples) the X-ray diffraction analysis success rate went from **2.7% to 55.3%**, roughly 20x, and Neon now runs inside Periodic's autonomous labs.

![Periodic Labs FrontierXRD cumulative gains chart](../../../assets/images/blog/kimi-life-science-plugin-2.webp)

*Moonshot's Figure 2, sourced from Periodic Labs: cumulative FrontierXRD accuracy across training runs for Neon, built on Kimi K2.6. The chart itself warns these are cumulative gains, not isolated effects of individual changes.*

Moonshot also open-sourced infrastructure: **MoonEP** (expert parallelism for MoE training), **Checkpoint Engine** (updates trillion-parameter weights across thousands of GPUs in about 20 seconds) and **AgentENV** (microVM sandboxes, 400 concurrent per node, ~10x memory overcommit, ~100 ms snapshot/restore, built with Tsinghua's MADSys Lab), and **Mooncake** for disaggregated serving, already merged into verl, TorchTitan, SGLang and vLLM.

## Credits if you are an academic group

The **Kimi for Science Program** offers selected applicants **up to $20,000 in Kimi API credits, about 7 billion tokens**, with more cohorts opening; the program page is dated 26 November 2026 and the contact address is `ai4science@moonshot.ai`.

## What to be sceptical about

- **The numbers are partner-reported.** Benchling and Periodic Labs ran their own post-training and their own evaluations; nobody has reproduced 71.8% or 55.3% independently.
- **Moonshot says the gap is still there.** The post states plainly that Kimi still trails frontier models on complex scientific reasoning ("even the most capable models today can overlook important details and draw incorrect conclusions").
- **Early release, no plugin economics.** No price, no usage limits, no plugin-specific API terms beyond the KHA documentation. If your lab's workflow depends on it, that is a contract question as much as a technical one.
- **Not on a relay.** Kimi K3 is available on Poixe AI at 8 折, but this plugin is not an API product you can buy through a relay: programmatic access is KHA or self-hosting the open weights.

## Sources

- Moonshot AI, [Open Models for Science: How Researchers Use Kimi](https://kimi.ai/news/open-model-for-science) (published 2026-12-30; plugin contents, install steps, Benchling and Periodic Labs results, infrastructure list, KHA update note)
- Kimi API Platform, [Plugins](https://platform.kimi.ai/docs/hosted-agents/plugins) (accessed 2026-12-30; official vs custom plugins, `scope=official` listing endpoint, `plugin_id` referencing, Vault credentials)
- Kimi API Platform, [Hosted Agents Pricing](https://platform.kimi.ai/docs/pricing/hosted-agents) (accessed 2026-12-30; page last modified 2026-12-08; $0.02/hour sandbox formula, plugin request pricing table without a Life Science row)
- Kimi, [Kimi for Science Program](https://www.kimi.ai/news/kimi-for-science-program) (accessed 2026-12-30; up to $20,000 in API credits, ~7B tokens, contact address)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) (pulled 2026-12-30; 188 IDs, `kimi-k3` present)
