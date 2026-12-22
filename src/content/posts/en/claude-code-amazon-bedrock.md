---
title: "Claude Code on Amazon Bedrock in 2026: Opus 5.6 model IDs, the aws_review retention catch, and the env vars that replace a relay"
pubDatetime: 2026-12-22T01:05:00Z
modDatetime: 2026-12-22T01:05:00Z
description: "Claude Code on Amazon Bedrock setup after the 21 December 2026 launch: CLAUDE_CODE_USE_BEDROCK=1 and AWS_REGION, Opus 5.6 model IDs (us.anthropic.claude-opus-5-6, global.anthropic.claude-opus-5-6), the aws_review data-retention block that rejects requests, IAM permissions, and when an Anthropic-compatible relay is the simpler path."
tags: [claude-code, amazon-bedrock, claude-opus-5-6, setup, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-amazon-bedrock-cover.png"
---

![AWS Artificial Intelligence Blog announcement card for Claude Opus 5.6 and Claude Sonnet 5.6 on AWS](../../../assets/images/blog/claude-code-amazon-bedrock-cover.png)

*AWS's official announcement card for Claude Opus 5.6 and Claude Sonnet 5.6 on AWS, 21 December 2026.*

If you are searching for **Claude Code on Amazon Bedrock**, the short answer: install Claude Code, set `CLAUDE_CODE_USE_BEDROCK=1` and `AWS_REGION`, provide AWS credentials (or `AWS_BEARER_TOKEN_BEDROCK`), and request model access in the Bedrock console once per account. Since **21 December 2026** the default `opus` alias points at **Claude Opus 5.6** (`us.anthropic.claude-opus-5-6` in a `us-*` region) — which is exactly where the new data-retention rule starts rejecting requests.

## What AWS shipped on 21 December

Claude Opus 5.6 and Claude Sonnet 5.6 are now on **Amazon Bedrock** and **Claude Platform on AWS**. AWS lists them through cross-Region inference (CRIS) profiles on `bedrock-runtime`:

| Model | Price (Anthropic list) | Bedrock inference profiles |
|---|---|---|
| Claude Opus 5.6 | $4 / $20 per MTok | Global, US, GovCloud (US) |
| Claude Sonnet 5.6 | $2 / $10 per MTok | Global, US, India, GovCloud (US) |

Bedrock batch inference takes **50% off** on both. Claude Code docs already treat Opus 5.6 as the built-in default Opus alias wherever the region offers it, and Sonnet 5.6 as the small/fast model on the Invoke API.

![Claude Code documentation page titled Claude Code on Amazon Bedrock](../../../assets/images/blog/claude-code-amazon-bedrock-2.png)

*The official Claude Code "Amazon Bedrock" deployment page (code.claude.com), captured 22 December 2026.*

## The three ways in (wizard vs env vars)

**Wizard:** run `claude`, choose **3rd-party platform → Amazon Bedrock**. If you are already signed in, run `/setup-bedrock` and type it in full — Claude Code hides the command from the menu until `CLAUDE_CODE_USE_BEDROCK=1` exists. The wizard asks how you authenticate (AWS profile, Bedrock API key, access key, or environment credentials), verifies which Claude models your account can call, and writes the pins into `~/.claude/settings.json`.

**Env vars (CI, scripts, team rollout):**

```bash
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1                       # optional if your profile has a region
export AWS_BEARER_TOKEN_BEDROCK=your-bedrock-key  # or use an AWS profile / access key
# Optional: custom endpoint or gateway
# export ANTHROPIC_BEDROCK_BASE_URL=https://bedrock-runtime.us-east-1.amazonaws.com
```

**Pin models.** Aliases lag the newest release and may not be enabled in your account, so pin them:

```bash
export ANTHROPIC_DEFAULT_OPUS_MODEL='us.anthropic.claude-opus-5-6'
export ANTHROPIC_DEFAULT_SONNET_MODEL='us.anthropic.claude-sonnet-5-6'
```

The prefix follows the region: `us-` → `us.`, `eu-` → `eu.`, `ap-` → `apac.`, `us-gov-` → `us-gov.`, everything else `global.`. `ANTHROPIC_BEDROCK_REGION_PREFIX` (valid values `us`, `eu`, `apac`, `jp`, `au`, `global`) changes the prefix without pinning an exact version — set it to `global` and `opus` resolves to `global.anthropic.claude-opus-5-6`.

## The aws_review retention catch (the real blocker)

Claude Opus 5.6 is a **Covered Model** at Anthropic. On Bedrock it only runs in a data-retention mode that keeps prompts and responses for up to 30 days, with AWS personnel doing safety review inside the AWS boundary. Two outcomes:

- Your account already has retention on (for example to use Claude Fable): requests go through and your data starts being retained the moment Claude Code switches to Opus 5.6.
- Retention is off and your account is not confirmed for zero data retention (ZDR): **Bedrock rejects the request**. You have to enable the `aws_review` retention mode in every Region you use — or stay on Opus 5.5, which you can do by pinning `ANTHROPIC_DEFAULT_OPUS_MODEL='us.anthropic.claude-opus-5-5'` in managed settings.

This is the part that breaks CI pipelines and shared dev accounts: the error is not about IAM or quota, it is a model-level policy block. The only bypass Anthropic documents is Enterprise Frontier Safeguards (EFS), which gives ZDR-eligible customers Opus 5.6 with zero data retention.

## IAM and prerequisites

Submit the use-case form once per AWS account in the Bedrock console **Model catalog** (Organizations can do it once with `PutUseCaseForModelAccess`). The role or Bedrock API key needs:

- `bedrock:InvokeModel`, `bedrock:InvokeModelWithResponseStream`
- `bedrock:ListInferenceProfiles`, `bedrock:GetInferenceProfile` — the last one lets Claude Code resolve an application inference profile ARN to the right request shape; without it, Claude Code retries once per new model and every switch costs an extra round-trip.

## What you lose on Bedrock

- **WebSearch tool is unavailable** on Bedrock. Claude Code's built-in web search does not work.
- `/logout` is unavailable (auth is AWS credentials).
- `/context` showed zero token counts on versions before v2.1.196; certificate errors behind a TLS-inspecting proxy were fixed in v2.1.261.
- A `400` naming a model ID usually means the model is not served on **Mantle** (separate lineup, needs `bedrock-mantle:` actions) or is spelled with the wrong profile prefix.

## Bedrock vs a relay: which is simpler

Bedrock is worth it when the company already buys AWS, needs IAM/CloudTrail/Guardrails, or wants the 50% batch discount. It is heavier when you are an individual developer in China: AWS account, use-case form, region, cross-region profile, then the retention flag. A relay that speaks the Anthropic Messages API takes one env var:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

On Poixe AI, every listed Claude model is billed at official price ×0.8 (`level_config` 2000: 0.8). As of **22 December 2026**, `GET https://api.poixe.com/v1/models` returns 186 model IDs but `claude-opus-5-6` is not among them yet; the 5.5 generation is:

| Model | Anthropic list | Poixe at 8.0 折 |
|---|---|---|
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |

## One gateway trap worth knowing

If a Bedrock gateway re-emits responses as server-sent events, Claude Code cannot decode the stream and silently falls back to non-streaming on every turn. Set `CLAUDE_CODE_DISABLE_BEDROCK_CONTENT_TYPE_DEFAULT=1` to read the body as SSE — but note Anthropic's own guidance: a gateway that converts Bedrock to SSE and also accepts Anthropic Messages API requests should be connected with `ANTHROPIC_BASE_URL`, not `CLAUDE_CODE_USE_BEDROCK`.

For a straight price comparison against Sonnet 5.6 and the breaking API changes, see our [Claude Sonnet 5.6 pricing breakdown](https://poixeai.github.io/blog/posts/en/claude-sonnet-5-6-api-pricing/).

## Sources

- [AWS Machine Learning Blog: Introducing Claude Opus 5.6 and Claude Sonnet 5.6 on AWS (21 Dec 2026)](https://aws.amazon.com/blogs/machine-learning/introducing-claude-opus-5-6-and-claude-sonnet-5-6-on-aws/)
- [Claude Code docs: Claude Code on Amazon Bedrock](https://code.claude.com/docs/en/amazon-bedrock)
- [Claude Code docs: Model configuration (model aliases)](https://code.claude.com/docs/en/model-config)
- [Claude Opus 5.6 model overview](https://platform.claude.com/docs/en/models/opus-5-6/overview)
- [Amazon Bedrock data retention](https://docs.aws.amazon.com/bedrock/latest/userguide/data-retention.html)
- [Amazon Bedrock pricing](https://aws.amazon.com/bedrock/pricing/)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (queried 22 December 2026), [Poixe pricing](https://poixe.com/pricing)
